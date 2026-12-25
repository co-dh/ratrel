#!/usr/bin/env bash
# Prints the table that says where each declaration of rel has its counterpart in our specs, for doc/core-of-rel.md and
# doc/laws-of-tm.md, and for doc/programs-of-rel.md, which asks for several modules at once.
#   tools/port-table.sh 'PROJECT...' 'REL_MODULE...' ANSWERS > TABLE
#   tools/port-table.sh "$X/rel $X/rel_typed $X/rel_laws" Rel.Core doc/core-of-rel.tsv > doc/core-of-rel.md
# A PROJECT is a folder whose antt-project.json has the specs of one crate as its sources: give rel, rel_typed and rel_laws.
# rel's side is every declaration that its index has below a REL_MODULE, and every #guard there. Our side is what antt
# admits in the PROJECTs, and the fields of the records in the modules of the same path. Equal last names match: first in the
# record or module that rel's name has before it, then in the module of the same path, then in one below it, then among
# the names that the module of the same path passes on (`pub from`), then anywhere. Our X-U is rel's X.U.
# ANSWERS gives the rest, a line each, with tabs between: rel's names (or modules, for all in them), ours, a clause.
#   PowerAllegory.eq_lam	Core.Allegory.Basic.PowerObjects.eq_lam		the same law under another name or in an unexpected place
#   Rel.mu_le	=	Decided Y	the match by name, whose statement differs so
#   RelObj.map_x	-	why	no counterpart, for this reason
#   Bench.Quicksort:sort'	...		of the declarations with this name, the one in this module
#   Rel.Run	!	why	this module and all below it are left out: one line in the table, with the count
#   Bench.Tick#2 Bench.Tick#	tick_demo/src/main.rt	guards		the second guard of the module, all the others: a file of ours or a theorem
# It fails on a declaration without an answer and on an answer without a declaration.
set -euo pipefail
[ $# = 3 ] || { sed -n '2,19s/^# \{0,1\}//p' "$0" >&2; exit 2; }
here=$(cd "$(dirname "$0")/.." && pwd)
answers=$(realpath "$3")
read -ra projects <<< "$1"
rel_source=$(cd "${REL_SOURCE:-$here/../rel}" && pwd)
export rel_source
export REL=$2
export antt=${ANTT:-$here/../rattle/rattle/build/cargo/release/antt}
index=${REL_INDEX:-$here/../rel/.lake/build/refactor-index.duckdb}
work=$(mktemp -d "${TMPDIR:?names no folder for temporary files}/port-table.XXXXXX")
export work
trap 'rm -rf "$work"' EXIT
# The server that keeps the index holds a lock on it, so this reads a copy.
cp "$index" "$work/rel.duckdb"

mkdir "$work/tokens"
: > "$work/declared.tsv"
for project in "${projects[@]}"; do
    cd "$project"
    src=$(jq -r '.src // "src"' antt-project.json)
    export src
    status=0
    "$antt" report --declared --process-memory 8GiB "$src" > "$work/report.json" 2> "$work/report.log" || status=$?
    [ "$status" = 0 ] || { cat "$work/report.log" >&2; echo "antt refuses $project: status $status" >&2; exit 1; }
    # A name of a module inside a file, `Laws.junc_comp`, belongs to that module.
    jq -r '.declared | to_entries[] | (.key | sub("^[^.]*\\."; "")) as $m | .value[] | "\($m).\(.)" | sub("[.](?<name>[^.]+)$"; "\t\(.name)")' "$work/report.json" >> "$work/declared.tsv"
    : > "$work/files"
    # A crate has some of the modules; one that none has is refused below, as its declarations have no counterpart.
    for module in $REL; do
        below=${module#Rel.}
        for place in "$src/${below//.//}" "$src/${below//.//}.antt"; do
            [ ! -e "$place" ] || find -L "$place" -name '*.antt' -printf '%p\n' >> "$work/files"
        done
    done
    tokens=$(mktemp -d "$work/tokens/XXXXXX")
    export tokens
    # shellcheck disable=SC2016
    xargs -r -d '\n' -n 1 -P "${JOBS:-8}" sh -c '"$antt" tokens --process-memory 8GiB "$1" > "$tokens/$(echo "${1#"$src"/}" | tr / +)" \
        2> "$work/log.$$" || { cat "$work/log.$$" >&2; echo "antt tokens refuses $1" >&2; exit 255; }' tokens < "$work/files"
done
(cd "$here" && find . -path './bazel-*' -prune -o -name '*.rt' -printf '%P\n') > "$work/programs"
# A token whose definition is its own place is a declaration, and a field is in the last record above it.
jq -r '
    (input_filename | split("/")[-1] | gsub("\\+"; "/") | rtrimstr(".antt") | gsub("/"; ".")) as $module
    | foreach (.tokens[] | select(.definitions[0] as $d | $d.in == "file" and .line == $d.line and .column == $d.column) | .token) as $t
        (null; if $t.kind == "record" then $t.text end; select($t.kind == "field") | "\($module).\(.)\t\($t.text)")' \
    "$work"/tokens/*/* > "$work/fields.tsv"
# The names that `pub from … use` gives a module are its own as well; before an `as` stands a name that it doesn't give.
jq -r '
    (input_filename | split("/")[-1] | gsub("\\+"; "/") | rtrimstr(".antt") | gsub("/"; ".")) as $module
    | [.tokens[] | {column, kind: .token.kind, text: .token.text}] as $all
    | foreach range($all | length) as $i ("";
        $all[$i] as $t
        | if $t.kind == "keyword" then
            if $t.text == "pub" then "pub" elif . == "pub" and $t.text == "from" then "from" elif . == "from" and $t.text == "use" then "use"
            elif . == "use" and $t.text == "as" then . else "" end
          elif $t.column == 1 then "" else . end;
        select(. == "use" and $all[$i].kind != "keyword" and $all[$i + 1].text != "as") | "\($module)\t\($all[$i].text)")' \
    "$work"/tokens/*/* > "$work/given.tsv"

ANSWERS=$answers duckdb -no-agent -bail -noheader -list "$work/port.duckdb" << SQL > "$work/table" || { cat "$work/table" >&2; exit 1; }
create table top as select unnest(string_split(getenv('REL'), ' ')) as top;
create macro is_in(m, top) as m = top or starts_with(m, top || '.');
attach '${work}/rel.duckdb' as rel (read_only);
create table ours as
    select module, name, bool_and(filename like '%/given.tsv') as given
    from read_csv(['${work}/declared.tsv', '${work}/fields.tsv', '${work}/given.tsv'], auto_detect = false, filename = true,
        delim = '\t', header = false, quote = '', escape = '', columns = {module: 'VARCHAR', name: 'VARCHAR'}) group by all;
create table program as
    select path from read_csv('${work}/programs', auto_detect = false, delim = '\t', header = false, quote = '', columns = {path: 'VARCHAR'});
create table answer as
    select unnest(string_split(names, ' ')) as key, ours, coalesce(clause, '') as clause
    from read_csv(getenv('ANSWERS'), auto_detect = false, delim = '\t', header = false, quote = '', escape = '', null_padding = true,
        columns = {names: 'VARCHAR', ours: 'VARCHAR', clause: 'VARCHAR'})
    where not starts_with(names, '#');
create table module as
    select m.id, m.name as module, m.source, a.key as left_out, a.clause as why
    from rel.module m left join answer a on a.ours = '!' and is_in(m.name, a.key)
    where exists (from top where is_in(m.name, top))
    qualify row_number() over (partition by m.name order by length(a.key) desc) = 1;
-- Lean itself makes the constructors, and the definitions and lifted proofs that have no place in a file.
create table asked as
    select i.user_name as name, coalesce((select substr(i.user_name, max(length(top)) + 2) from top where starts_with(i.user_name, top || '.')),
            i.user_name) as short,
        i.module, m.left_out, r.l1, r.c1, i.kind = 'ctor' as constructor, r.name is null as generated
    from rel.decl_info i join module m using (module) left join rel.decl_range r on r.name = i.name and r.module = i.module
    where i.internal = 0;
create table due as select module, name, short, l1, c1 from asked where not constructor and not generated and left_out is null;
create table found as
    with near as (
        select d.module, d.name, o.module || '.' || o.name as ours, case
            when o.given then if('Rel.' || o.module = d.module or o.module = d.module, 4, 6)
            when regexp_extract(o.module, '[^.]+\$') = regexp_extract(d.name, '([^.]+)[.][^.]+\$', 1) then 1
            when 'Rel.' || o.module = d.module or o.module = d.module then 2
            when starts_with('Rel.' || o.module, d.module || '.') or starts_with(o.module, d.module || '.') then 3 else 5 end as rank
        from due d join ours o on o.name in (regexp_extract(d.name, '[^.]+\$'), replace(regexp_extract(d.name, '[^.]+[.][^.]+\$'), '.', '-'))
        where exists (from top where is_in('Rel.' || o.module, top) or is_in(o.module, top)))
    select module, name, list(ours order by ours) as ours from near
    where rank = (select min(n.rank) from near n where n.name = near.name and n.module = near.module) group by all;
create table said as
    select d.module, d.name, a.key, a.ours, a.clause
    from due d join answer a on a.key in (d.module || ':' || d.short, d.module || ':' || d.name, d.name, d.short, d.module) and a.ours <> '!'
    qualify row_number() over (partition by d.module, d.name order by a.key = d.module, not contains(a.key, ':')) = 1;
create table line as
    select d.*, case when s.ours = '-' then [] when s.ours <> '=' then string_split(s.ours, ' ') else coalesce(f.ours, []) end as ours,
        coalesce(s.ours, '=') as said, coalesce(s.clause, '') as clause
    from due d left join said s using (module, name) left join found f using (module, name);
set variable sources = (select list(getenv('rel_source') || '/' || source) from module where left_out is null);
create table guard as
    with place as (
        select m.module, m.source, n.b0, n.b1, row_number() over (partition by m.module order by n.b0) as i
        from rel.syntax_node n join rel.syntax_kind k on k.id = n.kind join module m on m.id = n.module
        where k.name in ('Lean.Parser.Command.guardCmd', 'Lean.guardMsgsCmd') and m.left_out is null)
    select p.module, p.i, decode(f.content[p.b0 + 1 : p.b1]) as text,
        length(decode(f.content[1 : p.b0])) - length(replace(decode(f.content[1 : p.b0]), chr(10), '')) + 1 as l1
    from place p join read_blob(getvariable('sources')) f on f.filename = getenv('rel_source') || '/' || p.source;
create table guarded as
    select g.*, a.ours, coalesce(a.clause, '') as clause from guard g left join answer a on a.key in (g.module || '#' || g.i, g.module || '#')
    qualify row_number() over (partition by g.module, g.i order by length(a.key) desc) = 1;
create table wrong as
    select module || ': ' || short || case when len(ours) = 0 then ' has no counterpart by name' else ' has several: ' || array_to_string(ours, ' ') end
        || ', and no answer' as problem from line where said = '=' and len(ours) <> 1
    union all select short || ' has no counterpart and no reason' from line where said = '-' and clause = ''
    union all select key || ' is left out for no reason' from answer where ours = '!' and clause = ''
    union all select key || ' is answered, but rel has no such declaration, module or guard' from answer
        where key not in (select unnest([name, short, module, module || ':' || short, module || ':' || name]) from due)
            and key not in (select unnest([module || '#', module || '#' || i]) from guard)
            and not (ours = '!' and key in (select left_out from module where left_out is not null))
    union all select key || ' is answered twice' from answer group by key having count(*) > 1
    union all select short || ': antt admits no ' || o from (select short, unnest(ours) as o from line where said not in ('=', '-'))
        where o not in (select module || '.' || name from ours union all select module from ours)
    union all select module || '#' || i || ' has no answer: ' || text from guarded where ours is null
    union all select module || '#' || i || ' has no counterpart and no reason' from guarded where ours = '-' and clause = ''
    union all select module || '#' || i || ': neither a program of ours nor admitted by antt: ' || o
        from (select module, i, unnest(string_split(ours, ' ')) as o from guarded where ours <> '-')
        where o not in (select path from program union all select module || '.' || name from ours)
    union all select module || '#' || i || ': the index is not that of the sources' from guard where not contains(text, '#guard');
select 'refused: ' || problem from wrong order by all;
select error((select count(*) from wrong) || ' problems') from range(1) where exists (from wrong);
create table cell as
    select module, 1 as part, l1, c1, short as a, case when len(ours) = 0 then '-' else array_to_string(ours, ', ') end as b,
        case when clause = '' then 'same' else clause end as c from line
    union all
    select module, 2, l1, i, replace(case when length(t) > 120 then t[:119] || '…' else t end, '|', '\|'),
        replace(ours, ' ', ', '), clause
    from (select *, trim(regexp_replace(substr(text, instr(text, '#guard')), '\s+', ' ', 'g')) as t from guarded);
create table wide as
    select module, part, greatest(max(length(a)), 5)::int as a, greatest(max(length(b)), 4)::int as b, greatest(max(length(c)), 9)::int as c
    from cell group by module, part;
.print # Where each declaration of rel is in our specs
.print
.print Written by tools/port-table.sh from rel's index, antt's answer and the file of answers beside this one. Don't edit it.
.print 'In the third column, "same" is a statement equal up to notation. A clause says how ours differs, or why there is none.'
.print A theorem with open parameters is a law and no program, so no code is made for it.
select text from (
    select module, 0 as part, 0 as l1, 0 as c1, chr(10) || '## ' || module as text from (select distinct module from cell)
    union all
    select module, part, 0, 0, chr(10) || '| ' || rpad(if(part = 1, 'rel', 'guard'), a, ' ') || ' | '
        || rpad('ours', b, ' ') || ' | ' || rpad(if(part = 1, 'statement', 'how'), c, ' ') || ' |' || chr(10) || '|' || repeat('-', a + 2) || '|'
        || repeat('-', b + 2) || '|' || repeat('-', c + 2) || '|' from wide
    union all
    select module, part, l1, c1, '| ' || rpad(cell.a, wide.a, ' ') || ' | ' || rpad(cell.b, wide.b, ' ') || ' | ' || rpad(cell.c, wide.c, ' ') || ' |'
    from cell join wide using (module, part)) order by module, part, l1, c1, text;
create table omitted as
    select left_out as a, count(a.name)::varchar as b, any_value(m.why) as c
    from module m left join (from asked where not constructor and not generated) a using (module, left_out)
    where left_out is not null group by left_out;
select text from (
    select '' as a, chr(10) || '## Left out as a whole' || chr(10) || chr(10) || '| ' || rpad('module', max(length(a))::int, ' ') || ' | count | '
        || rpad('why', max(length(c))::int, ' ') || ' |' || chr(10) || '|' || repeat('-', max(length(a))::int + 2) || '|------:|'
        || repeat('-', max(length(c))::int + 2) || '|' as text from omitted having count(*) > 0
    union all
    select a, '| ' || rpad(a, (select max(length(a)) from omitted)::int, ' ') || ' | ' || lpad(b, 5, ' ') || ' | '
        || rpad(c, (select max(length(c)) from omitted)::int, ' ') || ' |' from omitted) order by a;
select chr(10) || '## Counts' || chr(10) || chr(10) || '| ' || rpad('what', 60, ' ') || ' | count |' || chr(10) || '|' || repeat('-', 62) || '|------:|';
select '| ' || rpad(what, 60, ' ') || ' | ' || lpad(n::varchar, 5, ' ') || ' |' from (values
    (1, 'same', (select count(*) from line where clause = '')),
    (2, 'the statement differs', (select count(*) from line where clause <> '' and len(ours) > 0)),
    (3, 'no counterpart', (select count(*) from line where len(ours) = 0)),
    (4, 'left out as a whole', (select count(*) from asked where not constructor and not generated and left_out is not null)),
    (5, 'constructors, which Lean makes', (select count(*) from asked where constructor)),
    (6, 'other declarations that Lean makes, with no place in a file', (select count(*) from asked where generated and not constructor)),
    (7, 'all that the index has', (select count(*) from asked)),
    (8, 'guards that we check', (select count(*) from guarded where ours <> '-')),
    (9, 'guards without a counterpart', (select count(*) from guarded where ours = '-'))) v(i, what, n)
where i not in (4, 8, 9) or n > 0 order by i;
SQL
cat "$work/table"
