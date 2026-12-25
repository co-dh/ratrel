-- The tables of TPC-H as CSVs of integers, for `engine_run load CSV DIR`. Run in a new database that keeps the types:
--   duckdb codes.db -cmd "attach 'sf1.db' as tpch (read_only)" < load.sql
-- Money and rates are in cents and hundredths, and a date is its days since 1970-01-01. A string is its place in the sorted list
-- of the column's strings, from 0, which is the type of the column's name. So `<` on codes is `<` on strings, and
-- enum_code('BUILDING'::c_mktsegment) is the code of a constant. The rows keep dbgen's order. A column that a query searches
-- by a part of its strings is written as texts too, in a file that tabs separate, as the texts have commas.
create macro hundredths(x) as (100 * x)::bigint;
create macro days(d) as d - date '1970-01-01';
create macro whole(x) as if(x = floor(x), x::bigint, error('a quantity with a fraction'));

create type c_name as enum (select distinct c_name from tpch.customer order by 1);
create type c_address as enum (select distinct c_address from tpch.customer order by 1);
create type c_phone as enum (select distinct c_phone from tpch.customer order by 1);
create type c_mktsegment as enum (select distinct c_mktsegment from tpch.customer order by 1);
create type c_comment as enum (select distinct c_comment from tpch.customer order by 1);
copy (select
    c_custkey, enum_code(c_name::c_name) as c_name, enum_code(c_address::c_address) as c_address, c_nationkey,
    enum_code(c_phone::c_phone) as c_phone, hundredths(c_acctbal) as c_acctbal,
    enum_code(c_mktsegment::c_mktsegment) as c_mktsegment, enum_code(c_comment::c_comment) as c_comment
  from tpch.customer) to 'csv/customer.csv';

create type l_returnflag as enum (select distinct l_returnflag from tpch.lineitem order by 1);
create type l_linestatus as enum (select distinct l_linestatus from tpch.lineitem order by 1);
create type l_shipinstruct as enum (select distinct l_shipinstruct from tpch.lineitem order by 1);
create type l_shipmode as enum (select distinct l_shipmode from tpch.lineitem order by 1);
create type l_comment as enum (select distinct l_comment from tpch.lineitem order by 1);
copy (select
    l_orderkey, l_partkey, l_suppkey, l_linenumber, whole(l_quantity) as l_quantity,
    hundredths(l_extendedprice) as l_extendedprice, hundredths(l_discount) as l_discount, hundredths(l_tax) as l_tax,
    enum_code(l_returnflag::l_returnflag) as l_returnflag, enum_code(l_linestatus::l_linestatus) as l_linestatus,
    days(l_shipdate) as l_shipdate, days(l_commitdate) as l_commitdate, days(l_receiptdate) as l_receiptdate,
    enum_code(l_shipinstruct::l_shipinstruct) as l_shipinstruct, enum_code(l_shipmode::l_shipmode) as l_shipmode,
    enum_code(l_comment::l_comment) as l_comment
  from tpch.lineitem) to 'csv/lineitem.csv';

create type n_name as enum (select distinct n_name from tpch.nation order by 1);
create type n_comment as enum (select distinct n_comment from tpch.nation order by 1);
copy (select
    n_nationkey, enum_code(n_name::n_name) as n_name, n_regionkey, enum_code(n_comment::n_comment) as n_comment
  from tpch.nation) to 'csv/nation.csv';

create type o_orderstatus as enum (select distinct o_orderstatus from tpch.orders order by 1);
create type o_orderpriority as enum (select distinct o_orderpriority from tpch.orders order by 1);
create type o_clerk as enum (select distinct o_clerk from tpch.orders order by 1);
create type o_comment as enum (select distinct o_comment from tpch.orders order by 1);
copy (select
    o_comment as "o_comment_text:text", o_orderkey, o_custkey, enum_code(o_orderstatus::o_orderstatus) as o_orderstatus,
    hundredths(o_totalprice) as o_totalprice, days(o_orderdate) as o_orderdate,
    enum_code(o_orderpriority::o_orderpriority) as o_orderpriority, enum_code(o_clerk::o_clerk) as o_clerk,
    o_shippriority, enum_code(o_comment::o_comment) as o_comment
  from tpch.orders) to 'csv/orders.csv' (delimiter '\t');

create type p_name as enum (select distinct p_name from tpch.part order by 1);
create type p_mfgr as enum (select distinct p_mfgr from tpch.part order by 1);
create type p_brand as enum (select distinct p_brand from tpch.part order by 1);
create type p_type as enum (select distinct p_type from tpch.part order by 1);
create type p_container as enum (select distinct p_container from tpch.part order by 1);
create type p_comment as enum (select distinct p_comment from tpch.part order by 1);
copy (select
    p_name as "p_name_text:text", p_partkey, enum_code(p_name::p_name) as p_name, enum_code(p_mfgr::p_mfgr) as p_mfgr,
    enum_code(p_brand::p_brand) as p_brand, enum_code(p_type::p_type) as p_type, p_size,
    enum_code(p_container::p_container) as p_container, hundredths(p_retailprice) as p_retailprice,
    enum_code(p_comment::p_comment) as p_comment
  from tpch.part) to 'csv/part.csv' (delimiter '\t');

create type ps_comment as enum (select distinct ps_comment from tpch.partsupp order by 1);
copy (select
    ps_partkey, ps_suppkey, ps_availqty, hundredths(ps_supplycost) as ps_supplycost,
    enum_code(ps_comment::ps_comment) as ps_comment
  from tpch.partsupp) to 'csv/partsupp.csv';

create type r_name as enum (select distinct r_name from tpch.region order by 1);
create type r_comment as enum (select distinct r_comment from tpch.region order by 1);
copy (select
    r_regionkey, enum_code(r_name::r_name) as r_name, enum_code(r_comment::r_comment) as r_comment
  from tpch.region) to 'csv/region.csv';

create type s_name as enum (select distinct s_name from tpch.supplier order by 1);
create type s_address as enum (select distinct s_address from tpch.supplier order by 1);
create type s_phone as enum (select distinct s_phone from tpch.supplier order by 1);
create type s_comment as enum (select distinct s_comment from tpch.supplier order by 1);
copy (select
    s_comment as "s_comment_text:text", s_suppkey, enum_code(s_name::s_name) as s_name, enum_code(s_address::s_address) as s_address, s_nationkey,
    enum_code(s_phone::s_phone) as s_phone, hundredths(s_acctbal) as s_acctbal,
    enum_code(s_comment::s_comment) as s_comment
  from tpch.supplier) to 'csv/supplier.csv' (delimiter '\t');
