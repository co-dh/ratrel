#!/usr/bin/env bash
# Prints the table that says where each declaration of rel has its counterpart in our specs, for doc/core-of-rel.md and
# doc/laws-of-tm.md.
#   tools/port-table.sh PROJECT REL_MODULE ANSWERS > TABLE
#   tools/port-table.sh ~/x/rel-specs Rel.Core doc/core-of-rel.tsv > doc/core-of-rel.md
# PROJECT is a folder whose antt-project.json has rel/specs as its sources.
# rel's side is every declaration that its index has below REL_MODULE. Our side is what antt admits in PROJECT, and the
# fields of the records in the modules of the same path. Equal last names match: first in the record or module that rel's
# name has before it, then in the module of the same path, then in one below it, then anywhere.
# ANSWERS gives the rest, a line each, with tabs between: rel's names (or modules, for all in them), ours, a clause.
#   PowerAllegory.eq_lam	Core.Allegory.Basic.PowerObjects.eq_lam		the same law under another name or in an unexpected place
#   Rel.mu_le	=	Decided Y	the match by name, whose statement differs so
#   RelObj.map_x	-	why	no counterpart, for this reason
# It fails on a declaration without an answer and on an answer without a declaration.
set -euo pipefail
[ $# = 3 ] || { sed -n '2,18s/^# \{0,1\}//p' "$0" >&2; exit 2; }
here=$(cd "$(dirname "$0")/.." && pwd)
project=$(cd "$1" && pwd) answers=$(realpath "$3")
export REL=$2
export antt=${ANTT:-$here/../rattle/rattle/build/cargo/release/antt}
index=${REL_INDEX:-$here/../rel/.lake/build/refactor-index.duckdb}
work=$(mktemp -d "${TMPDIR:?names no folder for temporary files}/port-table.XXXXXX")
export work
trap 'rm -rf "$work"' EXIT
# The server that keeps the index holds a lock on it, so this reads a copy.
cp "$index" "$work/rel.duckdb"

cd "$project"
sources=$(jq -r '.src // "src"' antt-project.json)
status=0
"$antt" report --declared --process-memory 8GiB "$sources" > "$work/report.json" 2> "$work/report.log" || status=$?
[ "$status" = 0 ] || { cat "$work/report.log" >&2; echo "antt refuses $project: status $status" >&2; exit 1; }
below=${REL#Rel.}
mkdir "$work/tokens"
find -L "$sources/${below//.//}" "$sources/${below//.//}.antt" -name '*.antt' -printf '%p\n' > "$work/files"
# shellcheck disable=SC2016
xargs -d '\n' -n 1 -P "${JOBS:-8}" sh -c '"$antt" tokens --process-memory 8GiB "$1" > "$work/tokens/$(echo "$1" | tr / +)" \
    2> "$work/log.$$" || { cat "$work/log.$$" >&2; echo "antt tokens refuses $1" >&2; exit 255; }' tokens < "$work/files"
# A token whose definition is its own place is a declaration, and a field is in the last record above it.
jq -r --arg src "$sources" '
    (input_filename | split("/")[-1] | gsub("\\+"; "/") | ltrimstr($src + "/") | rtrimstr(".antt") | gsub("/"; ".")) as $module
    | foreach (.tokens[] | select(.definitions[0] as $d | $d.in == "file" and .line == $d.line and .column == $d.column) | .token) as $t
        (null; if $t.kind == "record" then $t.text end; select($t.kind == "field") | "\($module).\(.)\t\($t.text)")' \
    "$work"/tokens/* > "$work/fields.tsv"
jq -r '.declared | to_entries[] | (.key | sub("^[^.]*\\."; "")) as $m | .value[] | "\($m)\t\(.)"' "$work/report.json" > "$work/declared.tsv"

ANSWERS=$answers duckdb -no-agent -bail -noheader -list "$work/port.duckdb" << SQL > "$work/table" || { cat "$work/table" >&2; exit 1; }
set variable rel = getenv('REL');
attach '${work}/rel.duckdb' as rel (read_only);
-- Lean itself makes the constructors, and the definitions and lifted proofs that have no place in a file.
create table asked as
    select i.user_name as name, case when starts_with(i.user_name, getvariable('rel') || '.')
            then substr(i.user_name, length(getvariable('rel')) + 2) else i.user_name end as short,
        i.module, r.l1, r.c1, i.kind = 'ctor' as constructor, r.name is null as generated
    from rel.decl_info i left join rel.decl_range r on r.name = i.name and r.module = i.module
    where i.internal = 0 and (i.module = getvariable('rel') or starts_with(i.module, getvariable('rel') || '.'));
create table due as select * exclude (constructor, generated) from asked where not constructor and not generated;
create table ours as
    select distinct module, name from read_csv(['${work}/declared.tsv', '${work}/fields.tsv'],
        auto_detect = false,
        delim = '\t', header = false, quote = '', escape = '', columns = {module: 'VARCHAR', name: 'VARCHAR'});
create table answer as
    select unnest(string_split(names, ' ')) as key, ours, coalesce(clause, '') as clause
    from read_csv(getenv('ANSWERS'), auto_detect = false, delim = '\t', header = false, quote = '', escape = '', comment = '#',
        null_padding = true, columns = {names: 'VARCHAR', ours: 'VARCHAR', clause: 'VARCHAR'});
create table found as
    with near as (
        select d.name, o.module || '.' || o.name as ours, case
            when regexp_extract(o.module, '[^.]+\$') = regexp_extract(d.name, '([^.]+)[.][^.]+\$', 1) then 1
            when o.module = substr(d.module, 5) then 2
            when starts_with(o.module, substr(d.module, 5) || '.') then 3 else 4 end as rank
        from due d join ours o on o.name = regexp_extract(d.name, '[^.]+\$')
        where o.module = substr(getvariable('rel'), 5) or starts_with(o.module, substr(getvariable('rel'), 5) || '.'))
    select name, list(ours order by ours) as ours from near
    where rank = (select min(n.rank) from near n where n.name = near.name) group by name;
create table said as
    select d.name, a.key, a.ours, a.clause from due d join answer a on a.key in (d.name, d.short, d.module)
    qualify row_number() over (partition by d.name order by a.key = d.module) = 1;
create table line as
    select d.*, case when s.ours = '-' then [] when s.ours <> '=' then string_split(s.ours, ' ') else coalesce(f.ours, []) end as ours,
        coalesce(s.ours, '=') as said, coalesce(s.clause, '') as clause
    from due d left join said s using (name) left join found f using (name);
create table wrong as
    select module || ': ' || short || case when len(ours) = 0 then ' has no counterpart by name' else ' has several: ' || array_to_string(ours, ' ') end
        || ', and no answer' as problem from line where said = '=' and len(ours) <> 1
    union all select short || ' has no counterpart and no reason' from line where said = '-' and clause = ''
    union all select key || ' is answered, but rel has no such declaration' from answer
        where key not in (select unnest([name, short, module]) from due)
    union all select key || ' is answered twice' from answer group by key having count(*) > 1
    union all select short || ': antt admits no ' || o from (select short, unnest(ours) as o from line where said not in ('=', '-'))
        where o not in (select module || '.' || name from ours union all select module from ours);
select 'refused: ' || problem from wrong order by all;
select error((select count(*) from wrong) || ' problems') from range(1) where exists (from wrong);
create table cell as
    select module, l1, c1, short as a, case when len(ours) = 0 then '-' else array_to_string(ours, ', ') end as b,
        case when clause = '' then 'same' else clause end as c from line;
create table wide as select module, max(length(a))::int as a, max(length(b))::int as b, max(length(c))::int as c from cell group by module;
.print # Where each declaration of rel is in our specs
.print
.print Written by tools/port-table.sh from rel's index, antt's answer and the file of answers beside this one. Don't edit it.
.print 'In the third column, "same" is a statement equal up to notation. A clause says how ours differs, or why there is none.'
select text from (
    select module, 0 as part, 0 as l1, 0 as c1, chr(10) || '## ' || module || chr(10) || chr(10) || '| ' || rpad('rel', a, ' ') || ' | '
        || rpad('ours', b, ' ') || ' | ' || rpad('statement', c, ' ') || ' |' || chr(10) || '|' || repeat('-', a + 2) || '|'
        || repeat('-', b + 2) || '|' || repeat('-', c + 2) || '|' as text from wide
    union all
    select module, 1, l1, c1, '| ' || rpad(cell.a, wide.a, ' ') || ' | ' || rpad(cell.b, wide.b, ' ') || ' | ' || rpad(cell.c, wide.c, ' ') || ' |'
    from cell join wide using (module)) order by module, part, l1, c1, text;
select chr(10) || '## Counts' || chr(10) || chr(10) || '| ' || rpad('what', 60, ' ') || ' | count |' || chr(10) || '|' || repeat('-', 62) || '|------:|';
select '| ' || rpad(what, 60, ' ') || ' | ' || lpad(n::varchar, 5, ' ') || ' |' from (values
    (1, 'same', (select count(*) from line where clause = '')),
    (2, 'the statement differs', (select count(*) from line where clause <> '' and len(ours) > 0)),
    (3, 'no counterpart', (select count(*) from line where len(ours) = 0)),
    (4, 'constructors, which Lean makes', (select count(*) from asked where constructor)),
    (5, 'other declarations that Lean makes, with no place in a file', (select count(*) from asked where generated and not constructor)),
    (6, 'all that the index has', (select count(*) from asked))) v(i, what, n) order by i;
SQL
cat "$work/table"
