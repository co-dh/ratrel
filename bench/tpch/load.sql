-- The tables of TPC-H as `engine_run load` takes them, a view for each and one for the words of the Symbol columns. load.sh writes them by
-- csv.sql, and check.sh compares the column files with `sums`.
-- A file and its columns are called as tpch/specs/Schema.antt calls them, and here alone it stands which column of TPC-H each is.
-- Money and rates are in cents and hundredths, and a date is its days since 1970-01-01. The rows of a file
-- ascend by the first column of its key, those of one value in dbgen's order: each `order by` below says it, and no schema does.
-- A String column of tpch/specs/Schema.antt is its text. A Symbol column is a number for each row: the row of its word in the table
-- `symbols`, one list for all columns. A part of it holds the words of one column, ascending, so the numbers of a column lie close
-- together, whatever words the others have. Columns that share a word share a part: equal numbers are then equal words in all
-- columns, and `create type` refuses a word that stands in two parts. Numbers of two parts are not in the order of their words.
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
create view symbols as select unnest(enum_range(null::symbol))::varchar as "text:text";

create view customer as select
    c_custkey as id, c_name as "name:text", c_address as "address:text", c_nationkey as nationId, c_phone as "phone:text",
    hundredths(c_acctbal) as balance, enum_code(c_mktsegment::symbol) as segment,
    c_comment as "comment:text"
  from tpch.customer order by c_custkey, rowid;

create view line as select
    l_orderkey as orderId, l_partkey as partId, l_suppkey as supplierId, l_linenumber as lineId, whole(l_quantity) as quantity,
    hundredths(l_extendedprice) as price, hundredths(l_discount) as discount, hundredths(l_tax) as tax,
    enum_code(l_returnflag::symbol) as returned, enum_code(l_linestatus::symbol) as status,
    days(l_shipdate) as ship, days(l_commitdate) as commit, days(l_receiptdate) as receipt,
    enum_code(l_shipinstruct::symbol) as instruct, enum_code(l_shipmode::symbol) as mode,
    l_comment as "comment:text"
  from tpch.lineitem order by l_orderkey, rowid;

create view nation as select
    n_nationkey as id, enum_code(n_name::symbol) as name, n_regionkey as regionId, n_comment as "comment:text"
  from tpch.nation order by n_nationkey, rowid;

create view "order" as select
    o_orderkey as id, o_custkey as customerId, enum_code(o_orderstatus::symbol) as status,
    hundredths(o_totalprice) as total, days(o_orderdate) as placed,
    enum_code(o_orderpriority::symbol) as urgency, enum_code(o_clerk::symbol) as clerk,
    o_shippriority as priority, o_comment as "comment:text"
  from tpch.orders order by o_orderkey, rowid;

create view part as select
    p_partkey as id, p_name as "name:text", enum_code(p_mfgr::symbol) as maker, enum_code(p_brand::symbol) as brand,
    enum_code(p_type::symbol) as type, p_size as size, enum_code(p_container::symbol) as container,
    hundredths(p_retailprice) as price, p_comment as "comment:text"
  from tpch.part order by p_partkey, rowid;

create view offer as select
    ps_partkey as partId, ps_suppkey as supplierId, ps_availqty as available, hundredths(ps_supplycost) as cost, ps_comment as "comment:text"
  from tpch.partsupp order by ps_partkey, rowid;

create view region as select
    r_regionkey as id, enum_code(r_name::symbol) as name, r_comment as "comment:text"
  from tpch.region order by r_regionkey, rowid;

create view supplier as select
    s_suppkey as id, s_name as "name:text", s_address as "address:text", s_nationkey as nationId, s_phone as "phone:text",
    hundredths(s_acctbal) as balance, s_comment as "comment:text"
  from tpch.supplier order by s_suppkey, rowid;

-- For each column how many rows it has and its sum, for a text the number of its bytes.
create macro size(x) as if(typeof(x) = 'VARCHAR', strlen(x::varchar), try_cast(x as hugeint));
create macro summed(t) as table select trim(t, '"') as file, name, rows, total
  from (unpivot (select count(*) as rows, sum(size(columns(*))) as "\0" from query_table(t)) on * exclude (rows) into name name value total);
create view sums as
  from summed('symbols') union all
  from summed('customer') union all
  from summed('line') union all
  from summed('nation') union all
  from summed('"order"') union all
  from summed('part') union all
  from summed('offer') union all
  from summed('region') union all
  from summed('supplier');
