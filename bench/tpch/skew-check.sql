-- Checks for schema skew against schema tpch; each check query returns 0 rows when all is well.

-- Check 1: table names, column names, positions and data types must match tpch so load.sql works unchanged.
select 'schema_mismatch' as check_name,
       coalesce(t.table_name, s.table_name) as table_name,
       coalesce(t.ordinal_position, s.ordinal_position) as pos,
       t.column_name as tpch_col, s.column_name as skew_col,
       t.data_type as tpch_type, s.data_type as skew_type
from (select table_name, ordinal_position, column_name, data_type from information_schema.columns where table_schema = 'tpch') t
full outer join (select table_name, ordinal_position, column_name, data_type from information_schema.columns where table_schema = 'skew') s
  using (table_name, ordinal_position)
where t.column_name is distinct from s.column_name
   or t.data_type is distinct from s.data_type;

-- Check 2: row counts of every table must match tpch.
with counts as (
    select 'region' as tbl, (select count(*) from tpch.region) as n_tpch, (select count(*) from skew.region) as n_skew
    union all select 'nation', (select count(*) from tpch.nation), (select count(*) from skew.nation)
    union all select 'supplier', (select count(*) from tpch.supplier), (select count(*) from skew.supplier)
    union all select 'customer', (select count(*) from tpch.customer), (select count(*) from skew.customer)
    union all select 'part', (select count(*) from tpch.part), (select count(*) from skew.part)
    union all select 'partsupp', (select count(*) from tpch.partsupp), (select count(*) from skew.partsupp)
    union all select 'orders', (select count(*) from tpch.orders), (select count(*) from skew.orders)
    union all select 'lineitem', (select count(*) from tpch.lineitem), (select count(*) from skew.lineitem)
)
select 'row_count_changed' as check_name, * from counts where n_tpch <> n_skew;

-- Check 3: every foreign key in skew must exist, including (l_partkey, l_suppkey) in partsupp.
select 'missing_fk' as check_name, fk, bad_rows from (
    select 'nation.n_regionkey' as fk, count(*) as bad_rows from skew.nation n left join skew.region r on n.n_regionkey = r.r_regionkey where r.r_regionkey is null
    union all select 'supplier.s_nationkey', count(*) from skew.supplier s left join skew.nation n on s.s_nationkey = n.n_nationkey where n.n_nationkey is null
    union all select 'customer.c_nationkey', count(*) from skew.customer c left join skew.nation n on c.c_nationkey = n.n_nationkey where n.n_nationkey is null
    union all select 'partsupp.ps_partkey', count(*) from skew.partsupp ps left join skew.part p on ps.ps_partkey = p.p_partkey where p.p_partkey is null
    union all select 'partsupp.ps_suppkey', count(*) from skew.partsupp ps left join skew.supplier s on ps.ps_suppkey = s.s_suppkey where s.s_suppkey is null
    union all select 'orders.o_custkey', count(*) from skew.orders o left join skew.customer c on o.o_custkey = c.c_custkey where c.c_custkey is null
    union all select 'lineitem.l_orderkey', count(*) from skew.lineitem l left join skew.orders o on l.l_orderkey = o.o_orderkey where o.o_orderkey is null
    union all select 'lineitem.l_partkey', count(*) from skew.lineitem l left join skew.part p on l.l_partkey = p.p_partkey where p.p_partkey is null
    union all select 'lineitem.l_suppkey', count(*) from skew.lineitem l left join skew.supplier s on l.l_suppkey = s.s_suppkey where s.s_suppkey is null
    union all select 'lineitem.(l_partkey,l_suppkey)', count(*) from skew.lineitem l left join skew.partsupp ps on l.l_partkey = ps.ps_partkey and l.l_suppkey = ps.ps_suppkey where ps.ps_partkey is null
) where bad_rows > 0;

-- Check 4: every primary key in skew must stay unique.
select 'dup_pk' as check_name, tbl, dup_groups from (
    select 'region' as tbl, count(*) as dup_groups from (select 1 from skew.region group by r_regionkey having count(*) > 1)
    union all select 'nation', count(*) from (select 1 from skew.nation group by n_nationkey having count(*) > 1)
    union all select 'supplier', count(*) from (select 1 from skew.supplier group by s_suppkey having count(*) > 1)
    union all select 'customer', count(*) from (select 1 from skew.customer group by c_custkey having count(*) > 1)
    union all select 'part', count(*) from (select 1 from skew.part group by p_partkey having count(*) > 1)
    union all select 'partsupp', count(*) from (select 1 from skew.partsupp group by ps_partkey, ps_suppkey having count(*) > 1)
    union all select 'orders', count(*) from (select 1 from skew.orders group by o_orderkey having count(*) > 1)
    union all select 'lineitem', count(*) from (select 1 from skew.lineitem group by l_orderkey, l_linenumber having count(*) > 1)
) where dup_groups > 0;

-- Check 5: lineitem must be stored in non-decreasing l_shipdate order and orders by o_orderdate.
select 'storage_order' as check_name, tbl, inversions from (
    select 'lineitem.l_shipdate' as tbl, count(*) as inversions
    from (select l_shipdate, lag(l_shipdate) over (order by rowid) as prev from skew.lineitem)
    where l_shipdate < prev
    union all
    select 'orders.o_orderdate', count(*)
    from (select o_orderdate, lag(o_orderdate) over (order by rowid) as prev from skew.orders)
    where o_orderdate < prev
) where inversions > 0;

-- Check 6: tighter receipt/commit dates and dominant market segment/part type shares.
with li as (
    select
        count(*) filter (where l_receiptdate <= l_shipdate) as bad_receipt,
        100.0 * count(*) filter (where l_receiptdate - l_shipdate between 1 and 3) / count(*) as near_pct,
        count(*) filter (where l_receiptdate - l_shipdate >= 30) as very_late,
        count(*) filter (where abs(l_commitdate - l_shipdate) > 5) as bad_commit
    from skew.lineitem
),
seg as (
    select max(100.0 * cnt / total) as top_pct
    from (select count(*) as cnt, sum(count(*)) over () as total from skew.customer group by c_mktsegment)
),
pt as (
    select max(100.0 * cnt / total) as top_pct
    from (select count(*) as cnt, sum(count(*)) over () as total from skew.part group by p_type)
)
select 'skew_shape' as check_name, issue, detail from (
    select 'bad_receipt_le_ship' as issue, bad_receipt::varchar as detail from li where bad_receipt > 0
    union all select 'near_receipt_pct_low', round(near_pct, 2)::varchar from li where near_pct < 85.0
    union all select 'missing_very_late_receipts', very_late::varchar from li where very_late = 0
    union all select 'commit_far_from_ship', bad_commit::varchar from li where bad_commit > 0
    union all select 'top_mktsegment_pct', round(top_pct, 2)::varchar from seg where top_pct not between 78.0 and 82.0
    union all select 'top_part_type_pct', round(top_pct, 2)::varchar from pt where top_pct not between 48.0 and 52.0
);

-- Report: share of rows held by the ten largest values of each skewed foreign key.
with ranked as (
    select 'lineitem.l_partkey' as table_col, count(*) as cnt,
           row_number() over (order by count(*) desc, l_partkey) as rk,
           sum(count(*)) over () as total_rows
    from skew.lineitem group by l_partkey
    union all
    select 'lineitem.l_suppkey', count(*),
           row_number() over (order by count(*) desc, l_suppkey),
           sum(count(*)) over ()
    from skew.lineitem group by l_suppkey
    union all
    select 'orders.o_custkey', count(*),
           row_number() over (order by count(*) desc, o_custkey),
           sum(count(*)) over ()
    from skew.orders group by o_custkey
)
select table_col,
       round(100.0 * max(case when rk = 1 then cnt else 0 end) / max(total_rows), 2) as top1_pct,
       sum(case when rk <= 10 then cnt else 0 end) as top10_rows,
       max(total_rows) as total_rows,
       round(100.0 * sum(case when rk <= 10 then cnt else 0 end) / max(total_rows), 2) as top10_pct
from ranked
group by table_col
order by table_col;
