#!/usr/bin/env bash
# Builds .index/index.duckdb, the declarations and uses in AnTT's libraries, Rattle's logic and specs, and ours.
#   tools/index.sh             bring it up to date
#   tools/index.sh "SQL"       the same, then run a query
# The tables have the names and columns of lean-refactor's index, as far as AnTT has the data.
set -euo pipefail
here=$(cd "$(dirname "$0")/.." && pwd)
repo=$(cd "$here/../rattle" && pwd)
antt=$repo/rattle/build/cargo/release/antt
work=$here/.index
db=$work/index.duckdb
export ANTT_CACHE_DIR=$work/cache
export antt work
mkdir -p "$work/cache" "$work/projects"

# One row a library: its name as a module path, the folder to run antt in, and its sources.
libraries=$work/libraries.tsv
: > "$libraries.new"
add() { printf '%s\t%s\t%s\n' "$1" "$2" "$3" >> "$libraries.new"; }

# The logic's own projects. cubical is a port that we don't use, and tests have no lemmas.
mounts=
while IFS= read -r project; do
    folder=${project%/antt-project.json}
    name=$(jq -r .name "$project")
    add "$name" "$folder" "$(realpath "$folder/$(jq -r '.src // "src"' "$project")")"
    mounts+=$(jq -nc --arg n "$name" --arg f "$folder" '{($n): $f}')
done < <(find "$repo/antt/lib" "$repo/antt/port/collections" "$repo/antt/port/seplogic" "$repo/rattle/logic" \
    \( -name tests -o -name examples -o -name universes \) -prune -o -name antt-project.json -print | sort)

# A crate's specs have no project file, since the compiler mounts them. This writes one for each.
crate() { # NAME PART SOURCES CRATE_BELOW...
    local name=$1 part=$2 sources=$3 folder=$work/projects/$1.${2//./-}; shift 3
    local below= dep
    for dep in "$@"; do below+=$(jq -nc --arg n "Rattle.$dep.specs" --arg f "$work/projects/$dep.specs" '{($n): $f}'); done
    mkdir -p "$folder"
    jq -n --arg name "$name-$part" --arg src "$sources" --arg own "Rattle.$name.$part" \
        --slurpfile mounts <(printf '%s%s' "$mounts" "$below") \
        '{name: ($name | gsub("[^a-z]"; "")), src: $src, mounts: (($mounts | add) + {($own): "."}),
          "native-extensions": ["nat", "char", "string"]}' > "$folder/antt-project.json"
    add "Rattle.$name.$part" "$folder" "$sources"
}
library=$repo/rattle/library
crate core specs "$library/core/specs"
crate os specs "$library/os/specs" core
crate access specs "$library/access/specs" core os
crate heap specs "$library/heap/specs" core os access
crate global specs "$library/global/specs" core
crate alloc specs "$library/alloc/specs" core global
crate std specs "$library/std/specs" core os access heap global alloc
crate pilot specs "$here/pilot/specs" core os access heap global alloc std
crate pilot crate.proofs "$here/pilot/proofs" core os access heap global alloc std pilot
mv "$libraries.new" "$libraries"

# One file of rows for each source file. A row names its target by place, so a change in a repository redoes all of it.
extract() { # MODULE FOLDER FILE OUTPUT
    cd "$2"
    # 1 and 2 still give an answer, whose diagnostics say what antt refused.
    local status=0
    "$antt" tokens "$3" > "$4.json" 2> "$4.log" || status=$?
    [ "$status" -le 2 ] || { echo "$3: antt tokens ended with $status, see $4.log" >&2; return 1; }
    MODULE=$1 FILE=$3 duckdb -no-agent -bail > "$4.log" 2>&1 <<SQL || { echo "$3: see $4.log" >&2; return 1; }
create table answer as from read_json('$4.json', maximum_object_size = 1000000000, columns = {
    tokens: 'STRUCT(line INT, "column" INT, token STRUCT(kind VARCHAR, "text" VARCHAR), definitions STRUCT(file VARCHAR, line INT, "column" INT)[], hover STRUCT(declared VARCHAR))[]',
    diagnostics: 'STRUCT(severity VARCHAR, "start" STRUCT(line INT), message VARCHAR)[]'});
copy (
    select getenv('MODULE') module, getenv('FILE') source, t.line, t."column" col, t.token.kind kind, t.token."text" word,
        d.file target, d.line target_line, d."column" target_col, t.hover.declared stmt
    from (select unnest(tokens) t from answer), unnest(t.definitions) u(d)
    where t.token.kind not in ('variable', 'binder', 'level', 'dimension', 'cofibration')
    union all by name
    select getenv('MODULE') module, getenv('FILE') source, e."start".line line, 'error' kind, e.message word
    from (select unnest(diagnostics) e from answer) where e.severity = 'error'
) to '$4.new' (format parquet);
SQL
    mv "$4.new" "$4"
    rm "$4.json" "$4.log"
}
export -f extract
jobs=$work/jobs
: > "$jobs"
# Taken before any source is read, so that an edit made during the run counts as newer.
touch "$work/started"
changed=0
for group in "$repo" "$here"; do
    rows=$work/rows/$(basename "$group")
    mkdir -p "$rows"
    list=$rows/files
    while IFS=$'\t' read -r name folder sources; do
        case $sources in "$group"/*) ;; *) continue ;; esac
        # A mount below another library's sources belongs to its own library alone.
        find -L "$sources" -name '*.antt' -printf '%P\n' | sort | while IFS= read -r file; do
            module=${file%.antt}; module=${module%Lib}; module=${module%/}
            printf '%s\t%s\t%s\t%s\n' "$name${module:+.${module//\//.}}" "$folder" "$sources/$file" "$rows/$name.${file//\//.}.parquet"
        done
    done < "$libraries" > "$list.new"
    declare -f extract > "$rows/extract.new"
    if ! cmp -s "$list.new" "$list" || ! cmp -s "$rows/extract.new" "$rows/extract" || [ ! -e "$rows/done" ] || [ "$antt" -nt "$rows/done" ] \
        || [ -n "$(cut -f3 "$list.new" | xargs -d '\n' sh -c 'find -L "$@" -newer "$0"' "$rows/done")" ]; then
        changed=1
        rm -f "$rows"/*.parquet "$rows/done"
        cat "$list.new" >> "$jobs"
    fi
    mv "$list.new" "$list"
    mv "$rows/extract.new" "$rows/extract"
done
if [ "$changed" = 1 ]; then
    rm -f "$db"
    tr '\n\t' '\0\0' < "$jobs" | nice -n 19 xargs -0 -n 4 -P "${JOBS:-12}" bash -c 'extract "$@"' extract \
        || { echo "some files gave no rows, so there is no index: the lines above name them" >&2; exit 1; }
    touch -r "$work/started" "$work/rows/$(basename "$repo")/done" "$work/rows/$(basename "$here")/done"
fi
if [ ! -e "$db" ] || [ "$0" -nt "$db" ]; then
    # antt spells a place by the path it took there, through links and "..". The index has it relative to this folder.
    duckdb -no-agent -noheader -list -c "select distinct p from (select unnest([source, target]) p from read_parquet('$work/rows/*/*.parquet')) where p like '/%'" > "$work/paths"
    xargs -d '\n' realpath --relative-to="$here" < "$work/paths" | paste "$work/paths" - > "$work/paths.tsv"
    rm -f "$db.new"
    duckdb -no-agent -bail "$db.new" <<SQL
create temp table place as from read_csv('$work/paths.tsv', delim = '\t', header = false, columns = {spelled: 'VARCHAR', file: 'VARCHAR'});
create temp table row as
    select r.* replace (s.file as source, coalesce(p.file, r.target) as target)
    from read_parquet('$work/rows/*/*.parquet', union_by_name = true) r join place s on s.spelled = r.source
        left join place p on p.spelled = r.target;
create table module as select distinct module as name, source from row;
create table decl_info as
    select module || '.' || word as name, word as user_name, module, kind, any_value(stmt) as stmt, line as l1, col as c1
    from row where target = source and target_line = line and target_col = col and kind not in ('module', 'error')
    group by all;
-- A use is in the last declaration of a definition or type that starts above it.
create temp table owner as select * from decl_info where kind in ('definition', 'data-type', 'record', 'ruleset');
create table use_site as
    select coalesce(d.name, r.target || ':' || r.word) as name, d.module as decl_module, r.module as use_module,
        r.line as l1, r.col as c1, o.name as parent
    from row r left join decl_info d on d.module = (select any_value(m.name) from module m where m.source = r.target)
            and d.l1 = r.target_line and d.c1 = r.target_col
        asof left join owner o on o.module = r.module and o.l1 <= r.line
    where r.kind not in ('module', 'error') and not (r.target = r.source and r.target_line = r.line and r.target_col = r.col);
create table import_edge as
    select distinct r.module as src, m.name as dst from row r join module m on m.source = r.target
    where r.kind = 'module' and m.name <> r.module;
create table refused as select module, line, word as message from row where kind = 'error';
SQL
    mv "$db.new" "$db"
fi
if [ $# -gt 0 ]; then duckdb -no-agent -readonly "$db" "$1"; fi
