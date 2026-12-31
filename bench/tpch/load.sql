-- The tables of TPC-H as files for `engine_run load`, a file for each table and one for each dictionary. load.sh runs it.
-- Money and rates are in cents and hundredths, and a date is its days since 1970-01-01. The rows of a file
-- ascend by the first column of its key, those of one value in dbgen's order: each `order by` below says it, and no schema does.
-- A String column of tpch/specs/Schema.antt is its text. A Symbol column is a number for each row: the row of its string in the
-- column's dictionary, a table of one text column with each string once, ascending. This file alone makes both promises: `distinct`
-- and `order by` make the type whose numbers the rows get and the dictionary itself. So a prefix is a range of the numbers.
-- Tabs separate the fields and nothing is quoted: the reader refuses a text with a quote, and a tab would make a field too many.
create macro hundredths(x) as (100 * x)::bigint;
create macro days(d) as d - date '1970-01-01';
create macro whole(x) as if(x = floor(x), x::bigint, error('a quantity with a fraction'));

create type c_mktsegment as enum (select distinct c_mktsegment from tpch.customer order by 1);
copy (select unnest(enum_range(null::c_mktsegment))::varchar as "text:text") to 'csv/c_mktsegment.csv' (delimiter '\t', quote '');
copy (select
    c_custkey, c_name as "c_name:text", c_address as "c_address:text", c_nationkey, c_phone as "c_phone:text",
    hundredths(c_acctbal) as c_acctbal, enum_code(c_mktsegment::c_mktsegment) as c_mktsegment,
    c_comment as "c_comment:text"
  from tpch.customer order by c_custkey, rowid) to 'csv/customer.csv' (delimiter '\t', quote '');

create type l_returnflag as enum (select distinct l_returnflag from tpch.lineitem order by 1);
copy (select unnest(enum_range(null::l_returnflag))::varchar as "text:text") to 'csv/l_returnflag.csv' (delimiter '\t', quote '');
create type l_linestatus as enum (select distinct l_linestatus from tpch.lineitem order by 1);
copy (select unnest(enum_range(null::l_linestatus))::varchar as "text:text") to 'csv/l_linestatus.csv' (delimiter '\t', quote '');
create type l_shipinstruct as enum (select distinct l_shipinstruct from tpch.lineitem order by 1);
copy (select unnest(enum_range(null::l_shipinstruct))::varchar as "text:text") to 'csv/l_shipinstruct.csv' (delimiter '\t', quote '');
create type l_shipmode as enum (select distinct l_shipmode from tpch.lineitem order by 1);
copy (select unnest(enum_range(null::l_shipmode))::varchar as "text:text") to 'csv/l_shipmode.csv' (delimiter '\t', quote '');
copy (select
    l_orderkey, l_partkey, l_suppkey, l_linenumber, whole(l_quantity) as l_quantity,
    hundredths(l_extendedprice) as l_extendedprice, hundredths(l_discount) as l_discount, hundredths(l_tax) as l_tax,
    enum_code(l_returnflag::l_returnflag) as l_returnflag, enum_code(l_linestatus::l_linestatus) as l_linestatus,
    days(l_shipdate) as l_shipdate, days(l_commitdate) as l_commitdate, days(l_receiptdate) as l_receiptdate,
    enum_code(l_shipinstruct::l_shipinstruct) as l_shipinstruct, enum_code(l_shipmode::l_shipmode) as l_shipmode,
    l_comment as "l_comment:text"
  from tpch.lineitem order by l_orderkey, rowid) to 'csv/lineitem.csv' (delimiter '\t', quote '');

create type n_name as enum (select distinct n_name from tpch.nation order by 1);
copy (select unnest(enum_range(null::n_name))::varchar as "text:text") to 'csv/n_name.csv' (delimiter '\t', quote '');
copy (select
    n_nationkey, enum_code(n_name::n_name) as n_name, n_regionkey, n_comment as "n_comment:text"
  from tpch.nation order by n_nationkey, rowid) to 'csv/nation.csv' (delimiter '\t', quote '');

create type o_orderstatus as enum (select distinct o_orderstatus from tpch.orders order by 1);
copy (select unnest(enum_range(null::o_orderstatus))::varchar as "text:text") to 'csv/o_orderstatus.csv' (delimiter '\t', quote '');
create type o_orderpriority as enum (select distinct o_orderpriority from tpch.orders order by 1);
copy (select unnest(enum_range(null::o_orderpriority))::varchar as "text:text") to 'csv/o_orderpriority.csv' (delimiter '\t', quote '');
create type o_clerk as enum (select distinct o_clerk from tpch.orders order by 1);
copy (select unnest(enum_range(null::o_clerk))::varchar as "text:text") to 'csv/o_clerk.csv' (delimiter '\t', quote '');
copy (select
    o_orderkey, o_custkey, enum_code(o_orderstatus::o_orderstatus) as o_orderstatus,
    hundredths(o_totalprice) as o_totalprice, days(o_orderdate) as o_orderdate,
    enum_code(o_orderpriority::o_orderpriority) as o_orderpriority, enum_code(o_clerk::o_clerk) as o_clerk,
    o_shippriority, o_comment as "o_comment:text"
  from tpch.orders order by o_orderkey, rowid) to 'csv/orders.csv' (delimiter '\t', quote '');

create type p_mfgr as enum (select distinct p_mfgr from tpch.part order by 1);
copy (select unnest(enum_range(null::p_mfgr))::varchar as "text:text") to 'csv/p_mfgr.csv' (delimiter '\t', quote '');
create type p_brand as enum (select distinct p_brand from tpch.part order by 1);
copy (select unnest(enum_range(null::p_brand))::varchar as "text:text") to 'csv/p_brand.csv' (delimiter '\t', quote '');
create type p_type as enum (select distinct p_type from tpch.part order by 1);
copy (select unnest(enum_range(null::p_type))::varchar as "text:text") to 'csv/p_type.csv' (delimiter '\t', quote '');
create type p_container as enum (select distinct p_container from tpch.part order by 1);
copy (select unnest(enum_range(null::p_container))::varchar as "text:text") to 'csv/p_container.csv' (delimiter '\t', quote '');
copy (select
    p_partkey, p_name as "p_name:text", enum_code(p_mfgr::p_mfgr) as p_mfgr, enum_code(p_brand::p_brand) as p_brand,
    enum_code(p_type::p_type) as p_type, p_size, enum_code(p_container::p_container) as p_container,
    hundredths(p_retailprice) as p_retailprice, p_comment as "p_comment:text"
  from tpch.part order by p_partkey, rowid) to 'csv/part.csv' (delimiter '\t', quote '');

copy (select
    ps_partkey, ps_suppkey, ps_availqty, hundredths(ps_supplycost) as ps_supplycost, ps_comment as "ps_comment:text"
  from tpch.partsupp order by ps_partkey, rowid) to 'csv/partsupp.csv' (delimiter '\t', quote '');

create type r_name as enum (select distinct r_name from tpch.region order by 1);
copy (select unnest(enum_range(null::r_name))::varchar as "text:text") to 'csv/r_name.csv' (delimiter '\t', quote '');
copy (select
    r_regionkey, enum_code(r_name::r_name) as r_name, r_comment as "r_comment:text"
  from tpch.region order by r_regionkey, rowid) to 'csv/region.csv' (delimiter '\t', quote '');

copy (select
    s_suppkey, s_name as "s_name:text", s_address as "s_address:text", s_nationkey, s_phone as "s_phone:text",
    hundredths(s_acctbal) as s_acctbal, s_comment as "s_comment:text"
  from tpch.supplier order by s_suppkey, rowid) to 'csv/supplier.csv' (delimiter '\t', quote '');
