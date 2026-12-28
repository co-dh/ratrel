#!/usr/bin/env bash
# usage: answers.sh TPCH_RUN DB DIR [QUERY..]
# The answers of tpch_run on the column files in DIR against DuckDB's on DB, the database that the files were made from: every value of
# every row, in order. Without a QUERY such as 20, all 22. Prints a line for each, and exits 1 unless all are the same.
# The question is DuckDB's own text of the query. Only 11 is changed: TPC-H's fraction is 0.0001 / scale factor, and DuckDB keeps 0.0001.
# Our answers hold a string's place in its column's sorted strings, so DB's strings turn the places back. What this can't see:
# whether our program could name the string itself.
set -euo pipefail
[ $# -ge 3 ] || { sed -n '2,3s/^# \{0,1\}//p' "$0" >&2; exit 2; }
run=$1 db=$2 dir=$3
shift 3
[ $# -gt 0 ] || set -- {1..22}
[ -f "$db" ] || { echo "answers.sh: no database $db" >&2; exit 2; }
work=$(mktemp -d "${TMPDIR:?names no folder for temporary files}/answers.XXXXXX")
trap 'rm -rf "$work"' EXIT
sql=$work/check.sql

cat > "$sql" << 'END'
load tpch;
set threads = 6;
set memory_limit = '6GB';
-- Our whole numbers as DuckDB's decimals.
create temp macro cents(x) as x::decimal(36, 0) * 0.01::decimal(2, 2);
create temp macro ten_thousandths(x) as x::decimal(34, 0) * 0.0001::decimal(4, 4);
create temp macro millionths(x) as x::decimal(32, 0) * 0.000001::decimal(6, 6);
create temp macro day(x) as date '1970-01-01' + x::integer;
-- A quotient is a DOUBLE in DuckDB. All else is exact.
create temp macro same(x, y) as case when typeof(y) = 'DOUBLE'
    then coalesce(abs(try_cast(x as double) - try_cast(y as double)) <= 1e-12 * abs(try_cast(y as double)), x is null and y is null)
    else x is not distinct from y end;
create temp table verdict (query integer, same boolean, said varchar);
END

# The strings of a column by their places, as a function with the column's name.
strings() { # TABLE COLUMN..
    local table=$1 c
    shift
    for c; do
        [[ " $made " != *" $c "* ]] || continue
        made+=" $c"
        echo "create temp table strings_$c as select s, row_number() over (order by s) - 1 as place from (select distinct $c as s from $table);
create temp macro $c(x) as (select s from strings_$c where place = x);" >> "$sql"
    done
}
made=

check() { # QUERY OUR_COLUMNS EXPRESSION.., one for each column of the SQL
    local q=$1 ours=$2 n=$(($# - 2)) i names= pairs= columns= differ= shown= c
    shift 2
    for c in $ours; do columns+="${columns:+, }$c: 'BIGINT'"; done
    for ((i = 1; i <= n; i++)); do
        names+=", w$i" pairs+=", ${!i} as o$i"
        differ+="${differ:+ or }not same(o$i, w$i)"
        shown+="${shown:+ || }case when same(o$i, w$i) then '' else ', column $i is ' || coalesce(o$i::varchar, 'null') || ' for ' || coalesce(w$i::varchar, 'null') end"
    done
    # The rows are numbered as they come; read_csv keeps the order of the file, and a subquery that of its `order by`.
    cat >> "$sql" << END
set variable text = (select rtrim(query, chr(10) || '; ') from tpch_queries() where query_nr = $q);
$( ((q != 11)) || echo "set variable text = (select if(contains(getvariable('text'), '0.0001000000'),
    replace(getvariable('text'), '0.0001000000', '(select 1.0 / count(*) from supplier)::decimal(38, 12)'), error('query 11 has another fraction')));")
create or replace temp table want as select row_number() over () as row, * from query(getvariable('text'));
select if(count(*) = $n + 1, null, error('query $q has ' || count(*) - 1 || ' columns, and $n are checked')) from duckdb_columns() where table_name = 'want';
create or replace temp table ours as select row_number() over () as row$pairs
    from read_csv('$work/$q', auto_detect = false, delim = '\t', header = false, columns = {$columns});
create or replace temp table unlike as select row, o.row is null as less, w.row is null as more, $shown as shown
    from ours o full join (select * from want) w(row$names) using (row) where o.row is null or w.row is null or $differ;
insert into verdict select $q, count(*) = 0, (select count(*) from ours) || ' rows' || if(count(*) = 0, '',
    ' for ' || (select count(*) from want) || ', ' || count(*) || ' unlike, the first is row ' || min(row) || arg_min(shown, row)) from unlike;
END
}

for q; do
    # Other programs that measure wait for this lock, and this one for them.
    status=0
    flock /data/tmp/bench.lock prlimit --as="${TPCH_BYTES:-14000000000}" timeout 60 "$run" "q$q" "$dir" 1 "${THREADS:-8}" > "$work/$q.out" 2> "$work/$q.err" || status=$?
    [ "$status" = 0 ] || { echo "answers.sh: $run q$q $dir: status $status: $(cat "$work/$q.err")" >&2; exit 1; }
    # Its first line is the time.
    tail -n +2 "$work/$q.out" > "$work/$q"
    case $q in
        1)
            strings lineitem l_returnflag l_linestatus
            check 1 'k flag status quantity price net gross discount rows' 'l_returnflag(flag)' 'l_linestatus(status)' quantity 'cents(price)' \
                'ten_thousandths(net)' 'millionths(gross)' 'quantity / rows' 'price / rows / 100' 'discount / rows / 100' rows ;;
        2)
            strings supplier s_name s_address s_phone s_comment
            strings nation n_name
            strings part p_mfgr
            check 2 'k balance name nation part maker address phone comment' 'cents(balance)' 's_name(name)' 'n_name(nation)' part 'p_mfgr(maker)' \
                's_address(address)' 's_phone(phone)' 's_comment(comment)' ;;
        3) check 3 'k orderkey placed priority revenue' orderkey 'ten_thousandths(revenue)' 'day(placed)' priority ;;
        4)
            strings orders o_orderpriority
            check 4 'k urgency n' 'o_orderpriority(urgency)' n ;;
        5)
            strings nation n_name
            check 5 'k nation revenue' 'n_name(nation)' 'ten_thousandths(revenue)' ;;
        6) check 6 revenue 'ten_thousandths(revenue)' ;;
        7)
            strings nation n_name
            check 7 'k seller buyer year revenue' 'n_name(seller)' 'n_name(buyer)' year 'ten_thousandths(revenue)' ;;
        8) check 8 'k year part total' year 'part / total' ;;
        9)
            strings nation n_name
            check 9 'k nation year profit' 'n_name(nation)' year 'ten_thousandths(profit)' ;;
        10)
            strings customer c_name c_address c_phone c_comment
            strings nation n_name
            check 10 'k custkey name balance nation address phone comment revenue' custkey 'c_name(name)' 'ten_thousandths(revenue)' \
                'cents(balance)' 'n_name(nation)' 'c_address(address)' 'c_phone(phone)' 'c_comment(comment)' ;;
        11) check 11 'k part worth' part 'cents(worth)' ;;
        12)
            strings lineitem l_shipmode
            check 12 'k mode high low' 'l_shipmode(mode)' high low ;;
        13) check 13 'k orders customers' orders customers ;;
        14) check 14 'promo total' '100 * (promo / total)' ;;
        15)
            strings supplier s_name s_address s_phone
            check 15 'k supplier name address phone revenue' supplier 's_name(name)' 's_address(address)' 's_phone(phone)' 'ten_thousandths(revenue)' ;;
        16)
            strings part p_brand p_type
            check 16 'k brand type size n' 'p_brand(brand)' 'p_type(type)' size n ;;
        17) check 17 total 'total / 100 / 7' ;;
        18)
            strings customer c_name
            check 18 'k name custkey orderkey placed total quantity' 'c_name(name)' custkey orderkey 'day(placed)' 'cents(total)' quantity ;;
        19) check 19 revenue 'ten_thousandths(revenue)' ;;
        20)
            strings supplier s_name s_address
            check 20 'k name address' 's_name(name)' 's_address(address)' ;;
        21)
            strings supplier s_name
            check 21 'k name n' 's_name(name)' n ;;
        22) check 22 'k country n balance' 'country::varchar' n 'cents(balance)' ;;
        *) echo "answers.sh: no query $q" >&2; exit 2 ;;
    esac
done
cat >> "$sql" << 'END'
.print @
select 'q' || query || if(same, ' same, ', ' DIFFERS, ') || said from verdict order by query;
select count(*) filter (same) || ' of ' || count(*) || ' the same' from verdict;
END
flock /data/tmp/bench.lock duckdb -no-agent -bail -readonly -noheader -list "$db" < "$sql" > "$work/told" 2> "$work/err" ||
    { cat "$work/err" >&2; echo "answers.sh: DuckDB refuses the check, see above" >&2; exit 1; }
sed '1,/^@$/d' "$work/told"
# Counted from what was asked for, so that a query without a verdict fails.
[ "$(grep -c '^q[0-9]* same, ' "$work/told")" = $# ]
