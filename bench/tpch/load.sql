-- The tables of TPC-H as files for `engine_run load`, a file for each table and one for the words of the Symbol columns. load.sh runs it.
-- Money and rates are in cents and hundredths, and a date is its days since 1970-01-01. The rows of a file
-- ascend by the first column of its key, those of one value in dbgen's order: each `order by` below says it, and no schema does.
-- A String column of tpch/specs/Schema.antt is its text. A Symbol column is a number for each row: the row of its word in the table
-- `symbols`, one list for all columns. A part of it holds the words of one column, ascending, so the numbers of a column lie close
-- together, whatever words the others have. Columns that share a word share a part: equal numbers are then equal words in all
-- columns, and `create type` refuses a word that stands in two parts. Numbers of two parts are not in the order of their words.
-- Tabs separate the fields and nothing is quoted: the reader refuses a text with a quote, and a tab would make a field too many.
create macro hundredths(x) as (100 * x)::bigint;
create macro days(d) as d - date '1970-01-01';
create macro whole(x) as if(x = floor(x), x::bigint, error('a quantity with a fraction'));

create type symbol as enum (
  select word from (
    select 'c_mktsegment' as part, c_mktsegment as word from tpch.customer
    union select 'l_returnflag', l_returnflag from tpch.lineitem
    union select 'status', l_linestatus from tpch.lineitem
    union select 'status', o_orderstatus from tpch.orders
    union select 'l_shipinstruct', l_shipinstruct from tpch.lineitem
    union select 'l_shipmode', l_shipmode from tpch.lineitem
    union select 'n_name', n_name from tpch.nation
    union select 'o_orderpriority', o_orderpriority from tpch.orders
    union select 'o_clerk', o_clerk from tpch.orders
    union select 'p_mfgr', p_mfgr from tpch.part
    union select 'p_brand', p_brand from tpch.part
    union select 'p_type', p_type from tpch.part
    union select 'p_container', p_container from tpch.part
    union select 'r_name', r_name from tpch.region)
  order by part, word);
copy (select unnest(enum_range(null::symbol))::varchar as "text:text") to 'csv/symbols.csv' (delimiter '\t', quote '');

copy (select
    c_custkey, c_name as "c_name:text", c_address as "c_address:text", c_nationkey, c_phone as "c_phone:text",
    hundredths(c_acctbal) as c_acctbal, enum_code(c_mktsegment::symbol) as c_mktsegment,
    c_comment as "c_comment:text"
  from tpch.customer order by c_custkey, rowid) to 'csv/customer.csv' (delimiter '\t', quote '');

copy (select
    l_orderkey, l_partkey, l_suppkey, l_linenumber, whole(l_quantity) as l_quantity,
    hundredths(l_extendedprice) as l_extendedprice, hundredths(l_discount) as l_discount, hundredths(l_tax) as l_tax,
    enum_code(l_returnflag::symbol) as l_returnflag, enum_code(l_linestatus::symbol) as l_linestatus,
    days(l_shipdate) as l_shipdate, days(l_commitdate) as l_commitdate, days(l_receiptdate) as l_receiptdate,
    enum_code(l_shipinstruct::symbol) as l_shipinstruct, enum_code(l_shipmode::symbol) as l_shipmode,
    l_comment as "l_comment:text"
  from tpch.lineitem order by l_orderkey, rowid) to 'csv/lineitem.csv' (delimiter '\t', quote '');

copy (select
    n_nationkey, enum_code(n_name::symbol) as n_name, n_regionkey, n_comment as "n_comment:text"
  from tpch.nation order by n_nationkey, rowid) to 'csv/nation.csv' (delimiter '\t', quote '');

copy (select
    o_orderkey, o_custkey, enum_code(o_orderstatus::symbol) as o_orderstatus,
    hundredths(o_totalprice) as o_totalprice, days(o_orderdate) as o_orderdate,
    enum_code(o_orderpriority::symbol) as o_orderpriority, enum_code(o_clerk::symbol) as o_clerk,
    o_shippriority, o_comment as "o_comment:text"
  from tpch.orders order by o_orderkey, rowid) to 'csv/orders.csv' (delimiter '\t', quote '');

copy (select
    p_partkey, p_name as "p_name:text", enum_code(p_mfgr::symbol) as p_mfgr, enum_code(p_brand::symbol) as p_brand,
    enum_code(p_type::symbol) as p_type, p_size, enum_code(p_container::symbol) as p_container,
    hundredths(p_retailprice) as p_retailprice, p_comment as "p_comment:text"
  from tpch.part order by p_partkey, rowid) to 'csv/part.csv' (delimiter '\t', quote '');

copy (select
    ps_partkey, ps_suppkey, ps_availqty, hundredths(ps_supplycost) as ps_supplycost, ps_comment as "ps_comment:text"
  from tpch.partsupp order by ps_partkey, rowid) to 'csv/partsupp.csv' (delimiter '\t', quote '');

copy (select
    r_regionkey, enum_code(r_name::symbol) as r_name, r_comment as "r_comment:text"
  from tpch.region order by r_regionkey, rowid) to 'csv/region.csv' (delimiter '\t', quote '');

copy (select
    s_suppkey, s_name as "s_name:text", s_address as "s_address:text", s_nationkey, s_phone as "s_phone:text",
    hundredths(s_acctbal) as s_acctbal, s_comment as "s_comment:text"
  from tpch.supplier order by s_suppkey, rowid) to 'csv/supplier.csv' (delimiter '\t', quote '');
