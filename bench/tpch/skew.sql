-- Skewed copy of schema tpch in schema skew, keeping tables, columns, types and row counts unchanged.
drop schema if exists skew cascade;
create schema skew;

-- Top 53 bits of a 64-bit hash give an exact uniform double in [0, 1) without random().
create temp macro u01(h) as ((h >> 11)::double / 9007199254740992.0);
-- Inverse CDF maps a uniform value to a rank in 1..n with a power law of exponent about 1.
create temp macro zipf(h, n) as least(n::bigint, floor(pow(n + 1.0, u01(h)))::bigint);
-- Pull commitdate close to shipdate (-2..+4 days) using integer days for DuckDB DATE arithmetic.
create temp macro skew_commitdate(ship, h) as ship + ((h % 7)::integer - 2);
-- Most lines arrive 1 to 3 days after shipdate; 5% arrive 30 to 90 days late.
create temp macro skew_receiptdate(ship, h) as
    ship + case when u01(h) < 0.95 then (1 + (h % 3))::integer else (30 + (h % 61))::integer end;

-- Dimension tables that keep dbgen values as-is.
create table skew.region as from tpch.region;
create table skew.nation as from tpch.nation;
create table skew.supplier as from tpch.supplier;
create table skew.partsupp as from tpch.partsupp;

-- Change d: give the first market segment 80% of customers and spread the rest over the other segments.
create table skew.customer as
with segs as (
    select c_mktsegment, row_number() over (order by c_mktsegment) as rn
    from (select distinct c_mktsegment from tpch.customer)
),
n_seg as (select count(*) as n from segs)
select c.* replace (s.c_mktsegment as c_mktsegment)
from tpch.customer c
cross join n_seg
join segs s
  on s.rn = case
      when hash(c.c_custkey, 'seg') % 10 < 8 then 1::bigint
      else 2::bigint + (hash(c.c_custkey, 'seg2') % (n_seg.n - 1))::bigint
  end
order by c.c_custkey;

-- Change d: give the first part type 50% of parts and spread the rest over the other types.
create table skew.part as
with types as (
    select p_type, row_number() over (order by p_type) as rn
    from (select distinct p_type from tpch.part)
),
n_type as (select count(*) as n from types)
select p.* replace (t.p_type as p_type)
from tpch.part p
cross join n_type
join types t
  on t.rn = case
      when hash(p.p_partkey, 'type') % 2 = 0 then 1::bigint
      else 2::bigint + (hash(p.p_partkey, 'type2') % (n_type.n - 1))::bigint
  end
order by p.p_partkey;

-- Changes a and b: skew o_custkey by a power law over valid customers and store orders by o_orderdate.
create table skew.orders as
with custs as (
    select c_custkey, row_number() over (order by c_custkey) as rn
    from tpch.customer
),
n_cust as (select count(*) as n from custs)
select o.* replace (c.c_custkey as o_custkey)
from tpch.orders o
cross join n_cust
join custs c
  on c.rn = zipf(hash(o.o_orderkey, 'cust'), n_cust.n)
order by o.o_orderdate, o.o_orderkey;

-- Changes a, b and c: skew (l_partkey, l_suppkey) over valid partsupp pairs, tighten dates, store by l_shipdate.
-- Ranking partsupp by hashed slot first puts every part once at the front so both keys follow a power law.
create table skew.lineitem as
with ps_ranked as (
    select ps_partkey, ps_suppkey,
           row_number() over (order by slot, ps_partkey, ps_suppkey) as rn
    from (
        select ps_partkey, ps_suppkey,
               row_number() over (partition by ps_partkey order by hash(ps_partkey, ps_suppkey), ps_suppkey) as slot
        from tpch.partsupp
    )
),
n_ps as (select count(*) as n from ps_ranked)
select l.* replace (
    p.ps_partkey as l_partkey,
    p.ps_suppkey as l_suppkey,
    skew_commitdate(l.l_shipdate, hash(l.l_orderkey, l.l_linenumber, 'commit')) as l_commitdate,
    skew_receiptdate(l.l_shipdate, hash(l.l_orderkey, l.l_linenumber, 'receipt')) as l_receiptdate
)
from tpch.lineitem l
cross join n_ps
join ps_ranked p
  on p.rn = zipf(hash(l.l_orderkey, l.l_linenumber, 'ps'), n_ps.n)
order by l.l_shipdate, l.l_orderkey, l.l_linenumber;
