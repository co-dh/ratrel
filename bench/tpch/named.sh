#!/usr/bin/env bash
# usage: named.sh ANTT SCHEMA FROM TO
# Only for the column files that load.sh wrote before load.sql had the names of tpch/specs/Schema.antt, and to go with them: links to those in
# FROM, as TO/TABLE/COLUMN. SCHEMA is the checked Schema.antt, an .oantt file, which `ANTT print` reads: each of its columns needs a file.
# A text has three: its characters COLUMN.e, and where each text starts and ends, COLUMN.lo and COLUMN.hi.
set -euo pipefail
[ $# -eq 4 ] || { sed -n '2,5s/^# \{0,1\}//p' "$0" >&2; exit 2; }
# The fields of the records of columns; each has beside them a `key`, which is a law.
columns=$("$1" print --json "$2" | jq -er '.interface.globals[] | select(.kernel.fieldfn) | .name | split(".")
    | select((.[0] | endswith("Columns")) and .[1] != "key") | (.[0] | rtrimstr("Columns") | (.[:1] | ascii_downcase) + .[1:]) + "/" + .[1]')
from=$(realpath -e "$3")
mkdir -p "$(dirname "$4")"
mkdir "$4"
to=$(realpath "$4")

# TABLE OLD COLUMN=OLD..
table() {
    local new=$to/$1 old=$from/$2 pair part
    mkdir "$new"
    for pair in "${@:3}"; do
        for part in "" .e .lo .hi; do
            if [ -e "$old/${pair#*=}$part" ]; then ln -s "$old/${pair#*=}$part" "$new/${pair%%=*}$part"; fi
        done
    done
}

table customer customer id=c_custkey name=c_name address=c_address nationId=c_nationkey phone=c_phone balance=c_acctbal segment=c_mktsegment \
    comment=c_comment
table order orders id=o_orderkey customerId=o_custkey status=o_orderstatus total=o_totalprice placed=o_orderdate urgency=o_orderpriority \
    clerk=o_clerk priority=o_shippriority comment=o_comment
table line lineitem orderId=l_orderkey partId=l_partkey supplierId=l_suppkey lineId=l_linenumber quantity=l_quantity price=l_extendedprice \
    discount=l_discount tax=l_tax returned=l_returnflag status=l_linestatus ship=l_shipdate commit=l_commitdate receipt=l_receiptdate \
    instruct=l_shipinstruct mode=l_shipmode comment=l_comment
table part part id=p_partkey name=p_name maker=p_mfgr brand=p_brand type=p_type size=p_size container=p_container price=p_retailprice \
    comment=p_comment
table supplier supplier id=s_suppkey name=s_name address=s_address nationId=s_nationkey phone=s_phone balance=s_acctbal comment=s_comment
table offer partsupp partId=ps_partkey supplierId=ps_suppkey available=ps_availqty cost=ps_supplycost comment=ps_comment
table nation nation id=n_nationkey name=n_name regionId=n_regionkey comment=n_comment
table region region id=r_regionkey name=r_name comment=r_comment
table symbols symbols text=text

missing=0
for column in $columns symbols/text; do
    [ -e "$to/$column" ] || { [ -e "$to/$column.e" ] && [ -e "$to/$column.lo" ] && [ -e "$to/$column.hi" ]; } ||
        { echo "$to/$column: no file for this column of the schema" >&2; missing=1; }
done
exit $missing
