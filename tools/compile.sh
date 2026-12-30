#!/usr/bin/env bash
# Takes ANTT CACHE RT WORDS PROOFS SPECS CRATE MACHINE PROGRAM,.. LISTED,.. LAWS UNFOLDS,.. WAYS LIBRARY=SOURCES.., and compiles each program of SPECS' specs:
# `pieces` cuts its term, each piece becomes a Rattle type in RT, and WORDS says which term the piece is. Both read the same
# text, RT by the macros of MACHINE and WORDS by code's `Terms`. MACHINE is `code`, which runs on a value, or `codecol`, which
# runs on columns: it gives the program's table, or the images of a column of values where the program's pairs can't be listed.
# PROGRAM/frame is a program with one parameter, a table, and each further /frame is one more. On `code` that is a type which
# holds its tables as sets, and the function of its name makes a value of it. One of LISTED gives its table too.
# On `codecol` a last /given is a proof about these tables, such as that no two rows have one key: the contract has it as a premise,
# and no piece reads it. A /DB behind it names in SPECS what the schema declares of the tables, made from the same ones, which WAYS reads.
# A program's code stands in a module of its own, which imports only the libraries, so that no program's name is in its scope.
# CACHE holds the libraries as antt has elaborated them. With an empty SPECS, it is written instead, and nothing is compiled.
# On `codecol`, `settled` of a program with `less` runs in its place, and the contract states its pairs by their meaning, as `table` has
# none. That proof cites rel's laws, so CRATE has to depend on them, which a LAWS that isn't empty says.
# UNFOLDS are names of SPECS that a program needs opened to be computed, such as the objects that a planner compares.
# WAYS, if any, is the name in SPECS that gives the ways of a plan: on codecol its sums and look-ups by key are cut by them alone.
# Nothing here is trusted: each function's contract names the program, so a wrong one is refused when CRATE is proved.
set -euo pipefail
antt=$PWD/$1 cache=$PWD/$2 rt=$PWD/$3 words=$PWD/$4 proofs=$PWD/$5 specs=$6 crate=$7 machine=$8
IFS=, read -ra programs <<< "$9"
IFS=, read -ra tabled <<< "${10}"
laws=${11}
IFS=, read -ra unfolds <<< "${12}"
ways=${13}
shift 13
case $machine in
# A static's proof computes the word that it keeps. The proofs of columns open a word at a time.
code) kernels=⊥ known=plain opacity=abbrev general=generals ;;
# Columns have one type.
codecol) kernels=Kernel known=known opacity=unfoldable general=steps-of-plan ;;
*) echo "$machine: compiled programs run on code or codecol" >&2; exit 1 ;;
esac
work=$(mktemp -d "$PWD/work.XXXXXX")
trap 'rm -rf "$work"' EXIT

# Whether a program takes a table.
framed=
[[ ${programs[*]} != */frame* ]] || framed=1

names=" ${programs[*]%%/*} "
for name in "${tabled[@]}"; do
    [[ $names == *" $name "* ]] || { echo "$specs.$name: listed, but not among the programs of $crate" >&2; exit 1; }
    [[ $machine == code ]] || { echo "$specs.$name: on $machine a program gives its table wherever it has one" >&2; exit 1; }
done
# What the module of a program is called beside it: no program's name with this end is another one's.
tail=_pieces
clash() {
    local it
    for it in $names; do [[ $names != *" $it$tail "* ]] || return 0; done
    return 1
}
while clash; do tail+=_; done

# Splits a word of the program list into the program's name and the names of its tables: frame, frame2, frame3 …
parameters() { # PROGRAM/frame/frame…
    name=${1%%/*} frames=() premise= schema=
    local rest=${1#"$name"}
    while [[ $rest == /frame* ]]; do
        frames+=("frame$((${#frames[@]} + 1))")
        rest=${rest#/frame}
    done
    [[ $rest != /given?(/*) || ${#frames[@]} == 0 || $machine != codecol ]] || premise=1 schema=${rest#/given} schema=${schema#/} rest=
    [[ -z $rest ]] || { echo "$1: a program is NAME, NAME/frame, NAME/frame/frame …, and on codecol NAME/frame/given or NAME/frame/given/DB too" >&2; exit 1; }
    ((${#frames[@]} == 0)) || frames[0]=frame
}

# The libraries come with dependencies first, and each mounts those before it.
mounts=
project() { # NAME SOURCES OWN_MOUNT
    mkdir -p "$work/$1"
    printf '{"name": "%s", "src": "%s", "mounts": {%s%s}, "native-extensions": ["nat", "char", "string"]}\n' \
        "${1//[^a-zA-Z_]/}" "$2" "$mounts" "$3" > "$work/$1/antt-project.json"
}
for word; do
    name=${word%%=*}
    project "$name" "$PWD/${word#*=}" "\"$name\": \".\""
    mounts+="\"$name\": \"$work/$name\", "
done
mkdir "$work/listed" "$work/cache"
mounts=${mounts%, }
project listing "$work/listed" ""

# antt nf prints a name that is imported here without its module, as the macros and `Terms` read it.
imports='from RattleIntegers.Integer use negsuc, pos
from Rattle.rel.specs.Kernel.Value use u1, u8, i16, i32, i64, f32, f64, char, i8, sym, date, datetime
from Rattle.rel.specs.Values use cons, int, nil, one, pair
from Rattle.rel.specs.Words use Op
from Rattle.rel.specs.Kernel.Exact use correlation, covariance, sample
from Rattle.rel.specs.Kernel.Op use add, divide, facos, fabs, fasin, fatan, fcos, fexp, ffloor, flog, fneg, fround, fsin, fsqrt, ftan, greater, idiv, imod, lesser, mul, sub
from RattleIeee.Float use binary32, binary64
from Rattle.code.specs.Pieces use Atom, List, Multiset, NoType, NonEmpty, Pair, Set, Sum, Unit, Var, Vector'
# The kernels that only columns have.
columns='Added, AddedReal, Alone, Among, Asof, Bar, Begins, Boxed, Cases, Cells, Chained, Columns, Common, Count, Covered, Deals, Dealt, Edge, Either, Filled, Filter, Firsts, Fixed, Forked, Free, Grouped, Having, Lists, Lone, Map, Masked, Matches, Null, Paired, Pays, Peak, Place, Placed, Products, Repeats, Reverse, Rises, Rolled, Runs, Sought, Strewn, Strews, Tallied, Tallies, Tally, Tested, Total, Totals, When, Whole, Written'
constructors='App, Asc, At, Both, Call, Comp, Cons, Conv, Diff, Div, Dom, Elems, Est, Foldl, Foldr, Geq, Id, Join, Lam, Last, Lit, Loop, Loopr, Lt, Meet, Mem, Minus, Nu, Of, Outl, Outr, Over, Plus, Range, SplitAt, Tab, To'
{
    printf '%s\nfrom Rattle.code.specs.Pieces use Entry, Asked, Fits, Listing, Named, Ref, Tabled, blank, ends, mark, pieces, plain, Own, Shared, With, %s\nfrom Rattle.rel.specs.Values use Val\n' "$imports" "$constructors"
    case $machine in
    code) printf 'from Rattle.code.specs.General use generals\n' ;;
    codecol) printf 'from Rattle.%s.specs.Known use known, known-by, lists\nfrom Rattle.codecol.specs.Kept use Step, anew, apart, kept, laid, lie, ranked, step, steps-of-plan\nfrom Rattle.codecol.specs.Regroup use ready\nfrom Rattle.codecol.specs.Rowwise use stand\nfrom Rattle.rel.specs.Settled use Side, at-left, at-right, left-over, of-converse, settled\nfrom Rattle.relcol.specs.Needs use Takes, need, nothing, sides, whole as every\nfrom std.Option use Option\nfrom Rattle.%s.specs.Pieces use Kernel, way-of, %s\n' "$machine" "$machine" "$columns" ;;
    esac
    printf 'from std.Bool use false, true\nfrom std.List use List as Seq, [], ◌∷◌\nfrom std.Option use none, some\nuse Rattle.rel.specs.Typed as typed\n'
    [[ -z $specs ]] || printf 'use Rattle.%s.specs as specs\n' "$specs"
    for word in "${programs[@]}"; do
        parameters "$word"
        applied=specs.$name type= binders= tables= values= standing=
        for i in "${!frames[@]}"; do
            it=${frames[i]}
            printf '\nabbrev pub ends-%s-%s : Entry %s\nends-%s-%s = ends %s (%s)\n' "$name" "$i" "$kernels" "$name" "$i" "$i" "$applied"
            type+="($it : Val) → (ok-$it : Fits $i ($applied)) → " binders+=" $it ok-$it" tables+=" (typed.tab (mark $i) ok-$it)" applied+=" blank" standing+=" (stand $i)"
            values+="${values:+, }$it"
        done
        # The marks and what `stand` puts in their places are other tables, so the proof about each is a parameter of its own.
        [[ -z $premise ]] || {
            type+="(given : Asked (specs.$name$tables)) → (stood : Asked (specs.$name$standing)) → "
            binders+=" given stood" tables+=" given" standing+=" stood"
        }
        whole=false program="(specs.$name$tables)" entries="Seq (Entry $kernels)" left=
        # On columns `ready` of the program runs in its place: `ready-same` says that their images and pairs are the same.
        [[ $machine == code ]] || { left="left-over $program, " entries="(Option (Seq Side) × Seq Step)" program="(ready (settled (specs.$name$standing)) (settled $program))"; }
        [[ " ${tabled[*]} " != *" $name "* ]] || whole=true
        [[ $machine == code ]] || whole="(lists (typed.erase $program))"
        [[ -z $schema ]] && schema=none || schema="(some (specs.$schema$tables))"
        [[ -z $ways ]] || known="(known-by (way-of (specs.$ways $schema $program)))"
        printf '\nabbrev pub listed-%s : %s%s\nlisted-%s = %s(%s%s [%s] (pieces %s %s %s))\n' \
            "$name" "$type" "$entries" "$name" "${binders:+λ$binders. }" "$left" "$general" "${values:+ $values }" "$known" "$whole" "$program"
        [[ $machine == code ]] || for i in "${!frames[@]}"; do
            printf '\nabbrev pub takes-%s-%s : %sTakes\ntakes-%s-%s = λ%s. need (typed.erase %s) every %s\n' "$name" "$i" "$type" "$name" "$i" "$binders" "$program" "$i"
        done
    done
} > "$work/listed/Lib.antt"

# What `antt nf` prints for a name of that file.
printed() { # NAME
    "$antt" nf --process-memory 8GiB --whole "$work/listed/Lib.antt" "$1" 2> "$work/nf.log" || { cat "$work/nf.log" >&2; exit 1; }
}

[[ -z $specs ]] || find "$cache" -name '*.oantt' -exec ln -sft "$work/cache" {} +
export ANTT_CACHE_DIR=$work/cache
cd "$work/listing"
said=$("$antt" check --process-memory 8GiB "$work/listed/Lib.antt" 2>&1) || { echo "$said" >&2; exit 1; }
[[ -n $specs ]] || { find "$work/cache" -name '*.oantt' -exec mv -t "$cache" {} +; exit; }

printf '%s\nfrom Rattle.code.specs.Terms use Listing, Named, Tabled, %s\nfrom Rattle.rel.specs.Untyped use Tm\nfrom std.List use [], ◌∷◌\n' "$imports" "$constructors" > "$words"
case $machine in
code) [[ -z $framed ]] || printf 'from Rattle.code.specs.Views use Machine, view\nfrom Rattle.rel.specs.Values use Val\n' ;;
codecol) printf 'from Rattle.%s.specs.Terms use Own, Shared, With, %s\nfrom Rattle.rel.specs.Values use Val\nfrom std.Bool use false, true\nfrom std.Option use none, some\n' "$machine" "$columns" ;;
esac >> "$words"
{
    printf '//! Written by tools/compile.sh from the specs of %s.\n\n' "$specs"
    printf '#![targets("x86_64-linux")]\n#![total]\n'
    [[ $machine == code ]] || printf '#![never_panics]\n'
} > "$rt"

# What a program's module imports.
imported() {
    case $machine in
    code)
        printf 'use code::*;\nuse core::marker::PhantomData;\nuse core::sync::SetOnce;\nuse rel::Failed;\n\nghost { from Rattle.rel.specs.Typed use erase };\nghost { from std.Path use refl };\n'
        ((${#frames[@]} == 0)) || cat << 'END'
use core::sync::KeyedOnce;

ghost { use Rattle.rel.specs.Typed as typed };
END
    ;;
    codecol) cat << 'END'
use codecol::*;
use core::sync::KeyedOnce;
use relcol::col::Col;
use relcol::failed::Failed;
use relcol::grid::{Asked, Grid};
use relcol::hull::Hull;
use relcol::runs::Runs;
use relcol::tab::Tab;
use relcol::takes::Takes;

ghost { from Prim.Native.Nat use ℕ, ◌<◌ };
ghost { from RattleIntegers.Integer use pos };
ghost { from std.List use List };
ghost { from Rattle.rel.specs.Values use Val };
ghost { use Rattle.relcol.specs as cols };
ghost { use Rattle.rel.specs.Values as values };
ghost { use Rattle.rel.specs.Untyped as raw };
ghost { use Rattle.rel.specs.Typed as typed };
END
        [[ -z $settles ]] || printf 'ghost { use Rattle.rel.specs.Settled as meant };\nghost { from std.Option use Option };\n'
    ;;
    esac
    printf 'ghost { use Rattle.%s.specs as programs };\n' "$specs"
}

{
    printf 'from RattleGenerated.Prelude use ThisTarget\nmod proofs ⦃this_target : ThisTarget⦄ where\n\nfrom Rattle.core.specs.Lemmas.Auto use auto\n'
    [[ $machine == code ]] || printf 'use Rattle.%s.crate.needs as needs\nfrom RattleGenerated.Prelude use Ok\nuse Rattle.%s.specs as words\nuse Rattle.%s.specs as programs\nfrom Rattle.codecol.specs.Regroup use ready-same\nfrom std.List use [], ◌∷◌\nfrom Rattle.relcol.specs.Lemmas.Passing use passes\nfrom Rattle.codecol.specs.Rowwise use stand\nfrom Rattle.rel.specs.Untyped use Gives\nuse Rattle.rel.specs.Typed as typed\nfrom Rattle.rel.specs.Values use members\nfrom Rattle.relcol.specs use Answers, ok-injective\nuse Rattle.relcol.specs as cols\nfrom std.Option use some-injective\nfrom std.Path use ap, ap₂, refl, subst, ◌∙◌\n' "$crate" "$crate" "$specs"
    [[ -z $laws ]] || printf 'from Rattle.rel.specs.Settled use settled\nfrom Rattle.rel.specs.Untyped use run\nfrom Rattle.rel_laws.specs.Lemmas.Settled use finds-meaning, lists-meaning\n'
    printf '\npub ruleset default_tactic = (auto)\n'
} > "$proofs"

# A piece as a type of the machine. A closed one keeps its pairs for the whole process, and one that depends on the tables
# borrows the run.
piece_code() { # N ENTRY
    local run="runs!($2).run(x)" table="runs!($2).table()" life= holds= word="λ _. specs.$name-w$1" with= all= free= fields= n
    if [[ -n ${open[$1]:-} ]]; then
        life="'a" fields="pub &'a Run" word="λ p. specs.$name-w$1${held//@/p.field-0.now.on}" with=$bound
        if [[ -n ${kept[$1]:-} ]]; then
            printf '\n    #[derive(Drop)]\n    pub struct K%s;\n    impl Keyed<On> for K%s {\n        type Kind = ();\n        ghost term = { λ k. specs.%s-w%s%s };\n    }\n' \
                "$1" "$1" "$name" "$1" "${held//@/k}"
            run="ask_held(&held.k$1, &runs!($2), x)" table="list_held(&held.k$1, &runs!($2))"
        fi
    elif [[ $2 == Listing* ]]; then
        printf '\n    static KEPT_%s: SetOnce<Kept<W%s>> = SetOnce::new();\n    impl Finite for W%s {\n        type From = from!(%s);\n        type To = to!(%s);\n        ghost term = { specs.%s-w%s };\n        ghost searches = { λ _. refl };\n\n        fn pairs() -> Result<Vec<(from!(%s), to!(%s))>, Failed> { %s }\n    }' \
            "$1" "$1" "$1" "$2" "$2" "$name" "$1" "$2" "$2" "$table"
        run="ask(&KEPT_$1, x)" table="list(&KEPT_$1)"
    fi
    # A type that the source doesn't name is a parameter of the piece itself.
    all=$life free=$life holds=$life
    if [[ $2 =~ \(Over\ ([0-9]+)\ ([0-9]+)\  ]]; then
        for ((n = 0; n < BASH_REMATCH[2]; n++)); do
            all+="${all:+, }X$n: Data"
            ((n < BASH_REMATCH[1])) || free+="${free:+, }X$n: Data" holds+="${holds:+, }X$n" fields+="${fields:+, }pub PhantomData<X$n>"
        done
    fi
    life=${life:+<$life>} all=${all:+<$all>} free=${free:+<$free>} holds=${holds:+<$holds>} fields=${fields:+($fields)}
    printf '\n    #[derive(Drop)]\n    pub struct W%s%s%s;\n    impl%s Code<from!(%s)> for W%s%s {\n        type To = to!(%s);\n        ghost word = { %s };\n\n        fn run(&self, x: &from!(%s)) -> Result<Few<to!(%s)>, Failed> {%s %s }\n    }\n' \
        "$1" "$free" "$fields" "$all" "$2" "$1" "$holds" "$2" "$word" "$2" "$2" "$with" "$run"
    # The error of a listed program that has no table quotes this line.
    [[ " ${tabled[*]} " != *" $name "* ]] || with+=" /* the table of $name */"
    [[ $2 == Named* ]] || printf '    impl%s Listed for W%s%s {\n        type From = from!(%s);\n\n        fn table(&self) -> Result<Vec<(from!(%s), to!(%s))>, Failed> {%s %s }\n    }\n' \
        "$life" "$1" "$life" "$2" "$2" "$2" "$with" "$table"
}

# Whether the pairs of piece N are those that lie on rows: a search in them is its meaning, and no cell has them.
stands() { [[ -n ${lies[$1]:-} && ${sure[$1]:-} == true && ( -z ${kept[$1]:-} || $2 != Listing* ) ]]; } # N ENTRY

# A piece borrows the run: the tables, and a cell for each piece that keeps its pairs.
# The body of a method of piece N, which reports the rows that it is asked and those left. Only for tools/told.bzl.
telling() { # N VARIABLE ASKED PATTERN LEFT
    local -n body=$2
    [[ $body == *([ ])'Ok(None)' ]] || body=" told::piece!($1, \"W$1 $2\", $3, $4 => $5, {$body })"
}

piece_codecol() { # N ENTRY
    local listed on=share_chain rows="rows!($2)" run= table= reads= hull= edge= any= lefts= rights= chain= asks= pairs= grid= made= met= chains= trusting= listing= lying=self
    run="$rows.run(xs, by)" table="$rows.table(by)" reads="$rows.reads(by)" hull="$rows.hull(h, by)" edge="$rows.edge(by)" ends="$rows.ends(by)" any="$rows.any(xs, by)" lefts="$bound $rows.lefts(by)" rights="$bound $rows.rights(b, by)"
    chain="$rows.chain(g, by)" chains="$rows.chains()" pairs="$rows.pairs(by)" grid="$rows.grid(by)" asks="$rows.asks(g, by)" met="$rows.met(g, by)"
    if [[ -n ${kept[$1]:-}${keyed[$1]:-} ]]; then
        printf '\n    #[derive(Drop)]\n    pub struct K%s;\n    impl Keyed<On> for K%s {\n        type Kind = ();\n        ghost term = { λ k. specs.%s-w%s%s };\n    }\n' \
            "$1" "$1" "$name" "$1" "${held//@/k}"
    fi
    if [[ -n ${kept[$1]:-} ]]; then
        # Its pairs are asked for elsewhere too, so its ends come from the cell and aren't made a second time.
        lefts=' Ok(None)' rights=' Ok(None)' made="Whole($rows)"
        case $2 in
        Listing*)
            made=$rows chains=true chain="chain(&held.g$1, &held.k$1, &$rows, &$rows, g, by)" pairs="pairs(&held.g$1, &held.k$1, &$rows, &$rows, by)"
            run="look(&held.g$1, &held.k$1, &$rows, xs, by)" table="list(&held.g$1, &held.k$1, &$rows, by)"
            reads="reads(&held.g$1, &held.k$1, &$rows, by)" hull="hull(&held.g$1, &held.k$1, &$rows, h, by)" edge="edge(&held.g$1, &held.k$1, &$rows, by)" ends="ends(&held.g$1, &held.k$1, &$rows, by)"
            any="any(&held.g$1, &held.k$1, &$rows, xs, by)" asks="sought($pairs?, &$rows, g, by)"
            met="met(&held.g$1, &held.k$1, &$rows, &$rows, g, by)"
            ;;
        Shared*)
            run="share(&held.g$1, &held.k$1, &Whole($rows), ${entire[$1]}, ${sure[$1]}, xs, by)" table="list(&held.g$1, &held.k$1, &Whole($rows), by)"
            reads="share_reads(&held.k$1, &Whole($rows), by)" hull="share_hull(&held.g$1, &held.k$1, &Whole($rows), h, by)"
            edge="share_edge(&held.g$1, &held.k$1, &Whole($rows), by)"
            # A sum that the plan has one pass for gives its pairs, and is asked for no way on.
            [[ $2 != *'(Own Lone)'* ]] || on=share_sought
            [[ ${sure[$1]} == false ]] || chains=true chain="$on(&held.g$1, &held.k$1, &$rows, &Whole($rows), g, by)" met="share_met(&held.g$1, &held.k$1, &$rows, &Whole($rows), g, by)"
            ;;
        *) table="list(&held.g$1, &held.k$1, &Whole($rows), by)" ;;
        esac
        grid="grid(&held.g$1, &held.k$1, &$rows, &$made, by)"
    fi
    # The way that the plan names, and no other one behind it. One that keeps its pairs answers all others from these.
    local go="$rows.go(g, by)"
    [[ -z ${ways_of[$1]:-} ]] || go="by_key(&$rows, &how!(${ways_of[$1]}), g, by)"
    [[ -z ${goes[$1]:-} || -n ${kept[$1]:-} ]] || chains=true chain="Ok(Some($go?))"
    [[ -z ${lies[$1]:-} || -n ${kept[$1]:-} ]] || table="lain(&$rows, by)" grid="Ok(Some($rows.lie(by)?))"
    ! stands "$1" "$2" || pairs="Ok(Some(stand(&$rows, by)?))"
    if [[ -n ${TOLD:-} ]]; then
        local asked="Some(relcol::col::size(xs))" kept="told::of(g.keep.counted(), g.keep.len())"
        telling "$1" run "$asked" "Ok(at)" 'format!("{}", relcol::col::size(&at.1))'
        telling "$1" any "$asked" "Ok(Some(ends))" 'format!("{}", if ends.rows() == 0 { 0 } else { ends.run(ends.rows() - 1).1 })'
        for listed in chain met; do telling "$1" "$listed" "Some(g.keep.len())" "Ok(Some(g))" "$kept"; done
        for listed in table:"Ok(c)" lefts:"Ok(Some(c))" rights:"Ok(Some(c))"; do telling "$1" "${listed%%:*}" None "${listed#*:}" 'format!("{}", relcol::col::size(c))'; done
        for listed in grid pairs; do telling "$1" "$listed" None "Ok(Some(g))" "$kept"; done
        telling "$1" asks "Some(g.keep.len())" "Ok(Some(q))" 'format!("{}, asked of a table of {}", q.keys.keep.len(), q.table.keep.len())'
        telling "$1" edge None "Ok(Some(e))" 'format!("{}", relcol::col::size(&e.0))'
    fi
    if [[ -n ${capped[$1]:-} ]]; then
        trusting="$rows.trusting(xs, by)" listing="$rows.listing(by)"
        if [[ -n ${kept[$1]:-} ]]; then
            listing='Ok(None)'
            [[ $run != @(look|share)\(* ]] || trusting="Ok(Some(trusted_$run?))"
        fi
        [[ -z ${TOLD:-} ]] || telling "$1" trusting "$asked" "Ok(Some(at))" 'format!("{}", relcol::col::size(&at.1))'
        [[ -z ${TOLD:-} ]] || telling "$1" listing None "Ok(Some(c))" 'format!("{}", relcol::col::size(c))'
        printf -v trusting '\n\n        fn trusting(&self, xs: &Col, by: &By) -> Result<Option<(Runs, Col)>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }' "$bound" "$trusting"
        printf -v listing '\n\n        fn listing(&self, by: &By) -> Result<Option<Col>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }' "$bound" "$listing"
    else
        trusting=$'\n\n        fn trusting(&self, _xs: &Col, _by: &By) -> Result<Option<(Runs, Col)>, Failed>\n            total_if { ⊤ }\n            panics_only_if { ⊥ }\n        { Ok(None) }'
        listing=$'\n\n        fn listing(&self, _by: &By) -> Result<Option<Col>, Failed>\n            total_if { ⊤ }\n            panics_only_if { ⊥ }\n        { Ok(None) }'
    fi
    printf '\n    #[derive(Drop)]\n    pub struct W%s<'"'a"'>(pub &'"'a"' Run);\n    impl<'"'a"'> Rows for W%s<'"'a"'> {\n        type Kind = ();\n        ghost word = { λ p. specs.%s-w%s%s };\n\n        fn run(&self, xs: &Col, by: &By) -> Result<(Runs, Col), Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }%s\n\n        fn reads(&self, by: &By) -> Result<Reads, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn hull(&self, h: &Hull, by: &By) -> Result<Option<Hull>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn any(&self, xs: &Col, by: &By) -> Result<Option<Runs>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn core(&self) -> bool\n            total_if { 2 < this-call.lock_limit }\n        {%s %s.core() }\n\n        fn chain(&self, g: Grid, by: &By) -> Result<Option<Grid>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn met(&self, g: Grid, by: &By) -> Result<Option<Grid>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn chains(&self) -> bool\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn pairs(&self, by: &By) -> Result<Option<Grid>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn asks(&self, g: Grid, by: &By) -> Result<Option<Asked>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n    }\n' \
        "$1" "$1" "$name" "$1" "${held//@/p.field-0.now.on}" "$bound" "$run" "$trusting" "$bound" "$reads" "$bound" "$hull" "$bound" "$any" "$bound" "$rows" "$bound" "$chain" "$bound" "$met" "$bound" "$chains" "$bound" "$pairs" "$bound" "$asks"
    # The plan names this way of the piece: a program whose parts don't have it isn't one that compiles.
    [[ -z ${goes[$1]:-} ]] || printf '    impl<'"'a"'> Goes for W%s<'"'a"'> {\n        fn go(&self, g: Grid, by: &By) -> Result<Grid, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n    }\n' "$1" "$bound" "$go"
    [[ -z ${lies[$1]:-} ]] || printf '    impl<'"'a"'> Lies for W%s<'"'a"'> {\n        fn lie(&self, by: &By) -> Result<Grid, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s.lie(by) }\n    }\n' "$1" "$bound" "$rows"
    [[ -z ${laid[$1]:-} ]] || printf '    impl<'"'a"'> Lies for W%s<'"'a"'> {\n        fn lie(&self, by: &By) -> Result<Grid, Failed>\n            total_if { 2 < this-call.lock_limit }\n        { lay_out(self, by) }\n    }\n' "$1"
    # What is laid on rows has them from its own table, and its kernel doesn't lie on any.
    [[ -n ${laid[$1]:-} ]] || lying="&$rows"
    [[ -z ${ranked[$1]:-} ]] || printf '    impl<'"'a"'> Edged for W%s<'"'a"'> {\n        fn ends(&self, by: &By) -> Result<(Col, Hull), Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n    }\n' "$1" "$bound" "$ends"
    [[ -z ${keyed[$1]:-} ]] || printf '    impl<'"'a"'> Holds for W%s<'"'a"'> {\n        fn among(&self, g: Grid, by: &By) -> Result<Grid, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s among(&held.s%s, %s, &%s, g, by) }\n    }\n' "$1" "$bound" "$1" "$lying" "$rows"
    [[ $2 == Named* ]] || printf '    impl<'"'a"'> Listed for W%s<'"'a"'> {\n%s        fn table(&self, by: &By) -> Result<Col, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }%s\n\n        fn lefts(&self, by: &By) -> Result<Option<Col>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s }\n\n        fn edge(&self, by: &By) -> Result<Option<(Col, Hull)>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn rights(&self, b: &rel::Obj, by: &By) -> Result<Option<Col>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s }\n\n        fn grid(&self, by: &By) -> Result<Option<Grid>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s }\n\n        fn starts(&self, by: &By) -> Result<Option<Grid>, Failed>\n            total_if { 2 < this-call.lock_limit }\n        {%s %s.starts(by) }\n    }\n' \
        "$1" "${kept[$1]:+        const KEEPS: bool = true;$'\n\n'}" "$bound" "$table" "$listing" "$lefts" "$bound" "$edge" "$rights" "$bound" "$grid" "$bound" "$rows"
}

# The tables of one run, a cell for the pairs of each piece that keeps them, and one for the set of the keys that steps ask.
run_type() {
    local cells= keys= n
    for n in "${!kept[@]}"; do
        cells+="        pub k$n: KeyedOnce<On, ${kept[n]}>,"$'\n' keys+="${keys:+ × }(k$n ≡ on)"
        [[ $machine != codecol ]] || cells+="        pub g$n: KeyedOnce<On, Drawn<K$n>>,"$'\n' keys+=" × (g$n ≡ on)"
    done
    for n in "${!keyed[@]}"; do cells+="        pub s$n: KeyedOnce<On, Set<K$n>>,"$'\n' keys+="${keys:+ × }(s$n ≡ on)"; done
    [[ -z $keys ]] || keys="        ghost keys: { $keys },"$'\n'
    printf '\n    #[derive(Drop)]\n    pub struct On(%s);\n    #[derive(Drop)]\n    pub struct Run {\n        pub on: On,\n%s%s    }\n' \
        "$fields" "$cells" "$keys"
}

# A piece's proof opens the word of that piece alone. With all of them open, a tactic would search in the whole program below it.
opened() { # GOAL PROOF [WORDS]
    printf '\npub %s {𝓁} : needs.%s-goal {𝓁}\n\nunfolding%s\n%s known = %s\n' "$1" "$1" "${3:- words.$name-w$n}" "$1" "$2"
}

# The kernels of ENTRY that make a claim of their parts, in `claims`, in the order in which `rows!` calls them. One is called once its last
# part is made: where the `With`s that begin with it end. So a kernel within a part of another one comes first.
claims_in() { # ENTRY
    local rest=$1 token='^ *(\(|\)|"([^"\\]|\\.)*"|[^ ()"]+)' depth=0 made= heads=() places=() kernels=()
    [[ $1 != "${claimed:-}" ]] || return 0
    claimed=$1 claims=()
    while [[ $rest =~ $token ]]; do
        rest=${rest:${#BASH_REMATCH[0]}}
        case ${BASH_REMATCH[1]} in
        '(')
            depth=$((depth + 1)) heads[depth]= places[depth]=0 kernels[depth]=
            ;;
        ')')
            made=${kernels[depth]} depth=$((depth - 1))
            places[depth]=$((${places[depth]:-0} + 1))
            if [[ ${heads[depth]:-} == With && ${places[depth]} == 1 ]]; then
                kernels[depth]=$made
            elif [[ $made == @(Begins|Boxed|Cases|Chained|Columns|Common|Covered|Either|Filled|Firsts|Forked|Having|Masked|Matches|Products|Rolled|Tested|Total|Totals) ]]; then
                claims+=("$made")
            fi
            ;;
        *)
            # The first word of `(Own (Forked …))` stands in parentheses of its own.
            if [[ -z ${heads[depth]:-} ]]; then
                heads[depth]=${BASH_REMATCH[1]}
                [[ ${heads[depth - 1]:-} != Own || -n ${kernels[depth - 1]} ]] || kernels[depth - 1]=${BASH_REMATCH[1]}
            else
                [[ ${heads[depth]} != Own || -n ${kernels[depth]} ]] || kernels[depth]=${BASH_REMATCH[1]}
                places[depth]=$((places[depth] + 1))
            fi
            ;;
        esac
    done
    [[ -z ${rest// /} && $depth == 0 ]] || { echo "$specs.$name: the parentheses of a piece don't close: $1" >&2; exit 1; }
}

# What a fused kernel asks of its parts: that they are those of the program, of `Common` and `Chained` also that a table
# answers for the first, and of `Forked` that its keys are what a pass finds. A second call of `of` has a number.
opened_parts() { # AT ENTRY [TIMES [MACRO]]
    local of=of made=1 time kernel macro=${4:-rows!} nth= tests=1
    claims_in "$2"
    for ((time = 0; time < ${3:-1}; time++)); do
        for kernel in "${claims[@]}"; do
            case $kernel in
            # It asks only for a table.
            Columns) opened "$1-$macro$of-requires" tt "$words_are" ;;
            Chained | Common)
                opened "$1-$macro$of-requires-clause-same" grind_qf "$words_are"
                opened "$1-$macro$of-requires-clause-tabled" tt "$words_are"
                ;;
            Forked)
                opened "$1-$macro$of-requires-clause-same" "first_of (grind_qf only, grind_qf)" "$words_are"
                opened "$1-$macro$of-requires-clause-keyed" grind_qf "$words_are"
                ;;
            Tested)
                opened "$1-${macro}tested$nth-requires-clause-same" "(_, grind_qf, _, known.${macro}from_array$nth.ensures.value, omega, _, refl, search only (passes))" "$words_are"
                opened "$1-${macro}tested$nth-requires-clause-tabled" tt "$words_are"
                tests=$((tests + 1)) nth=-$tests
                continue
                ;;
            Having) opened "$1-$macro$of-requires" "(_, known.${macro}from_array.ensures.value, _, (_, refl, search only (passes), grind_qf), grind_qf)" "$words_are" ;;
            *) opened "$1-$macro$of-requires" grind_qf "$words_are" ;;
            esac
            made=$((made + 1)) of=of-$made
        done
    done
}

# That a lookup in the piece's pairs answers every row, where the run is told so.
meant_by() { # N
    if [[ ${sure[$1]} == true ]]; then echo 'λ _. tt'; else echo grind_qf; fi
}

# What the ends that a file stores decide, for a piece that such an end can decide at all.
opened_trusting() { # N ENTRY ROWS LISTED RUN
    local clause close='in first_of (assumption, grind_qf)'
    [[ -n ${capped[$1]:-} ]] || return 0
    if [[ -n ${kept[$1]:-} && $5 != run ]]; then
        for clause in same one; do opened "$3-trusting-trusted_$5-requires-clause-$clause" grind_qf; done
        if [[ $5 == share ]]; then
            opened "$3-trusting-trusted_share-requires-clause-tabled" tt "$words_are"
            opened "$3-trusting-trusted_share-requires-clause-meant" "$(meant_by "$1")" "$words_are"
        fi
        opened "$3-trusting-returns" "record {
  shape = λ at is. subst (λ at. cols.Shaped (cols.size known.args.xs.now) at.0 at.1) (some-injective _ _ (ok-injective _ _ is)) (known.trusted_$5.ensures.shape known.in_ok-trusted_$5.field-0 known.in_ok-trusted_$5.is);
  value = λ at is trusted. let said = known.trusted_$5.ensures.value known.in_ok-trusted_$5.field-0 known.in_ok-trusted_$5.is trusted $close; }"
    else
        opened "$3-trusting-returns" "record { shape = known.trusting.ensures.shape; value = λ at is trusted. let said = known.trusting.ensures.value at is trusted $close; }"
    fi
    opened_parts "$3-trusting" "$2"
    [[ -z ${kept[$1]:-} && $2 != Named* ]] || return 0
    opened "$4-listing-returns" "record { fine = known.listing.ensures.fine; value = λ c is trusted. let said = known.listing.ensures.value c is trusted $close; }"
    opened_parts "$4-listing" "$2"
}

# The call's fact is the goal by computation alone. Where the piece makes an object or a constant, that call's equation is left to a
# tactic.
opened_codecol() { # N ENTRY
    local clause term whole= close=grind_qf at="$name$tail-impl-Rows-for-W$1-a" listed="$name$tail-impl-Listed-for-W$1-a" run=run table=table hull=hull edge=edge chain=chain met=met asks=asks grids=1 chains=1
    if [[ -n ${keyed[$1]:-} ]]; then
        for clause in same own; do opened "$name$tail-impl-Holds-for-W$1-a-among-among-requires-clause-$clause" grind_qf; done
        opened "$name$tail-impl-Holds-for-W$1-a-among-returns" "λ k is. let said = known.among.ensures.value k is in first_of (assumption, grind_qf)"
        opened_parts "$name$tail-impl-Holds-for-W$1-a-among" "$2"
    fi
    # The cell's word is this piece's, of the tables that the run holds.
    if [[ -n ${kept[$1]:-} ]]; then
        table=list
        for clause in same one; do opened "$listed-table-$table-requires-clause-$clause" grind_qf; done
        opened "$listed-grid-grid-requires-clause-same" grind_qf
        opened "$listed-grid-grid-requires-clause-own" grind_qf
        opened "$listed-grid-grid-requires-clause-one" grind_qf
        # Where the inner one may stop, so may this one, by the two clauses alone; a table of all folds brings the facts of each fold beside
        # them, so the tactic gets all the steps it can have.
        [[ $2 != *"(Own Boxed)"* ]] || opened "$listed-grid-grid-allowed" "grind_qf only steps 12800000"
        case $2 in
        Listing*)
            run=look hull=hull edge=edge asks=sought
            for clause in same own one; do
                for it in chain-chain met-met pairs-pairs asks-pairs; do opened "$at-$it-requires-clause-$clause" grind_qf; done
            done
            opened "$at-asks-sought-requires" "λ h is x. let said = known.pairs.ensures.value h (known.in_ok-pairs.is ∙ ap Ok is) x in first_of (assumption, grind_qf)"
            ;;
        Shared*)
            run=share hull=share_hull edge=share_edge
            if [[ ${sure[$1]} == true ]]; then
                chain=share_chain met=share_met
                [[ $2 != *'(Own Lone)'* ]] || chain=share_sought
                for it in chain-$chain met-$met; do
                    for clause in same own one; do opened "$at-$it-requires-clause-$clause" grind_qf; done
                    opened "$at-$it-requires-clause-meant" tt "$words_are"
                done
            fi
            ;;
        esac
        if [[ $run != run ]]; then
            for clause in same one; do opened "$at-run-$run-requires-clause-$clause" grind_qf; done
            if [[ $run == share ]]; then
                opened "$at-run-share-requires-clause-tabled" tt "$words_are"
                opened "$at-run-share-requires-clause-meant" "$(meant_by "$1")" "$words_are"
            fi
            [[ $run == share ]] || for clause in same one; do opened "$at-reads-reads-requires-clause-$clause" grind_qf; done
            for clause in same one; do opened "$at-hull-$hull-requires-clause-$clause" grind_qf; done
            opened "$at-hull-$hull-requires-clause-tabled" tt "$words_are"
            [[ $run != look ]] || for clause in same one; do opened "$at-any-any-requires-clause-$clause" grind_qf; done
            for clause in same one; do opened "$listed-edge-$edge-requires-clause-$clause" grind_qf; done
        fi
    fi
    local pairs="known.pairs.ensures.value h is x"
    if stands "$1" "$2"; then
        pairs="known.stand.ensures.value known.in_ok-stand.field-0 known.in_ok-stand.is x"
        opened "$at-pairs-stand-requires-clause-meant" tt "$words_are"
    fi
    if [[ -n ${ways_of[$1]:-} ]]; then
        opened "$name$tail-impl-Goes-for-W$1-a-go-by_key-requires-clause-meant" tt "$words_are"
        [[ -n ${kept[$1]:-} ]] || opened "$at-chain-by_key-requires-clause-meant" tt "$words_are"
    fi
    # That its parts are those of the program as it is written, which lies in the pieces before it.
    if [[ $2 =~ \(Own\ \(?(Begins|Boxed|Cases|Chained|Columns|Common|Covered|Either|Filled|Firsts|Forked|Lone|Masked|Matches|Products|Rolled|Tested|Total|Totals)[\ \)] ]]; then
        opened "$at-run-returns" grind_qf
        opened_trusting "$1" "$2" "$at" "$listed" "$run"
        # The claim is taken at the row asked: over all rows the tactic stopped at its limit for a `Masked`.
        opened "$at-hull-returns" "λ g is x told. let (y, at, held) = known.$hull.ensures.value g is x told in (y, grind_qf, held)"
        for it in any core chain met pairs asks; do opened "$at-$it-returns" grind_qf; done
        # A cell's grid is asked of the piece and of what fills the cell, so its parts stand there twice.
        [[ -z ${kept[$1]:-} ]] || grids=2
        [[ $2 != Listing* && $chain == chain ]] || chains=$grids
        for it in run reads hull any core; do opened_parts "$at-$it" "$2"; done
        [[ -z ${goes[$1]:-} ]] || { opened "$name$tail-impl-Goes-for-W$1-a-go-returns" grind_qf; opened_parts "$name$tail-impl-Goes-for-W$1-a-go" "$2"; }
        [[ -z ${lies[$1]:-} ]] || { opened "$name$tail-impl-Lies-for-W$1-a-lie-returns" grind_qf; opened_parts "$name$tail-impl-Lies-for-W$1-a-lie" "$2"; }
        [[ -z ${laid[$1]:-} ]] || opened "$name$tail-impl-Lies-for-W$1-a-lie-returns" grind_qf
        opened_parts "$at-met" "$2" $([[ $chain != share_* ]] || echo "$grids")
        # Such a drop is a goal only where the parts hold a value: a `Lit`'s, a text or a `Forked`'s type. It asks none of the facts at hand,
        # and with those of a shared `Forked` or `Boxed` the tactic breaks off at its limit.
        if [[ -n ${kept[$1]:-} && ( $2 == *'(Own (Forked'* || $2 == *'(Own Boxed)'* && $2 =~ \((Lit|Own\ \(Begins)\  ) ]]; then
            local takes=("$at-run" "$at-hull" "$listed-table" "$listed-edge" "$listed-grid")
            [[ $2 != Shared* ]] || takes+=("$at-reads")
            [[ $chain != share_* ]] || takes+=("$at-chain" "$at-met")
            [[ $run != share || -z ${capped[$1]:-} ]] || takes+=("$at-trusting")
            for it in "${takes[@]}"; do opened "$it-drop-value-ends" "grind_qf only"; done
        fi
        opened_parts "$at-chain" "$2" "$chains"
        opened_parts "$at-pairs" "$2" $([[ $2 != Listing* ]] || echo "$grids")
        # Only a table with a cell seeks in the pairs that the cell has.
        opened_parts "$at-asks" "$2" $([[ $asks != sought ]] || echo $((grids + 1)))
        [[ $asks == sought || $chain != chain || ( -n ${goes[$1]:-} && -z ${kept[$1]:-} ) ]] || opened_parts "$at-chains" "$2"
        [[ $2 != Named* ]] || return 0
        for it in table lefts edge rights grid starts; do
            [[ $it != @(lefts|rights) || -z ${kept[$1]:-} ]] || continue
            opened "$listed-$it-returns" grind_qf
            opened_parts "$listed-$it" "$2" $([[ $it != grid ]] || echo "$grids")
        done
        return 0
    fi
    opened_trusting "$1" "$2" "$at" "$listed" "$run"
    # A table of texts as the program has it. The code makes it letter by letter, each by an equation: joined once, they are one that
    # the tactic uses with the call's fact alone, where all facts at hand took too many steps for a text of 17 letters.
    if [[ $2 == *'(Tab '*'(cons (pair (cons '* ]]; then
        lettered=1 term="(cons (pair (cons ${2#*'(cons (pair (cons '}"
        whole="let whole : known.rows!of.result ≡ ${term%)} = grind_qf in " close='grind_qf only (said, whole)'
    fi
    opened "$at-run-returns" "λ at is. ${whole}let said = known.$run.ensures.value at is in first_of (assumption, $close)"
    # Literal texts, in a table or in a `like`, are known by an equation, which no tactic uses under a quantifier: the claim is taken
    # at the row asked.
    if [[ ${text[*]} == *@('(pair (cons '|'Op.like [')* ]]; then
        opened "$at-hull-returns" "λ g is x told. ${whole}let (y, at, held) = known.$hull.ensures.value g is x told in (y, first_of (assumption, ${close/said/at}), held)"
        opened "$at-any-returns" "λ ends is. ${whole}let said = known.any.ensures.value ends is in (said.0, said.1, λ i below. let each = said.2 i below in first_of (assumption, ${close/said/each}))"
    else
        opened "$at-hull-returns" "λ g is. let said = known.$hull.ensures.value g is in first_of (assumption, grind_qf)"
        opened "$at-any-returns" "λ ends is. let said = known.any.ensures.value ends is in first_of (assumption, grind_qf)"
    fi
    local goer=${ways_of[$1]:+by_key}
    goer=${goer:-go}
    [[ -z ${goes[$1]:-} ]] || opened "$name$tail-impl-Goes-for-W$1-a-go-returns" "λ h is. ${whole}let said = known.$goer.ensures.value h is in first_of (assumption, $close)"
    opened "$at-core-returns" "λ is. ${whole}let said = known.core.ensures.value is in first_of (assumption, $close)"
    if [[ -n ${goes[$1]:-} && -z ${kept[$1]:-} ]]; then
        opened "$at-chain-returns" "λ h is. ${whole}let said = known.$goer.ensures.value known.in_ok-$goer.field-0 known.in_ok-$goer.is in $close"
    else
        opened "$at-chain-returns" "λ h is. ${whole}let said = known.$chain.ensures.value h is in first_of (assumption, $close)"
    fi
    opened "$at-met-returns" "λ k is. ${whole}let said = known.$met.ensures.value k is in first_of (assumption, $close)"
    opened "$at-pairs-returns" "λ h is x. ${whole}let said = $pairs in first_of (assumption, ${close/whole/whole, is})"
    opened "$at-asks-returns" "λ q is. ${whole}let said = known.$asks.ensures.value q is in first_of (assumption, $close)"
    [[ $2 != Named* ]] || return 0
    [[ -z ${lies[$1]:-} ]] || opened "$name$tail-impl-Lies-for-W$1-a-lie-returns" "λ h is. ${whole}let said = known.lie.ensures.value h is in first_of (assumption, $close)"
    [[ -z ${laid[$1]:-} ]] || opened "$name$tail-impl-Lies-for-W$1-a-lie-returns" "λ h is. known.lay_out.ensures.value h is"
    if [[ -n ${ranked[$1]:-} ]]; then
        [[ $2 != Listing* ]] || for clause in same one; do opened "$name$tail-impl-Edged-for-W$1-a-ends-ends-requires-clause-$clause" grind_qf; done
        opened "$name$tail-impl-Edged-for-W$1-a-ends-returns" "λ at is. ${whole}let said = known.ends.ensures.value at is in first_of (assumption, $close)"
    fi
    if [[ -n ${lies[$1]:-} && -z ${kept[$1]:-} ]]; then
        table=lain
        opened "$listed-grid-returns" "λ h is. ${whole}let said = known.lie.ensures.value known.in_ok-lie.field-0 known.in_ok-lie.is in ${close/whole/whole, is}"
    else
        opened "$listed-grid-returns" "λ h is. ${whole}let said = known.grid.ensures.value h is in first_of (assumption, $close)"
    fi
    opened "$listed-starts-returns" "λ h is. ${whole}let said = known.starts.ensures.value h is in first_of (assumption, $close)"
    opened "$listed-table-returns" "λ c is. ${whole}let said = known.$table.ensures.value c is in first_of (assumption, $close)"
    [[ -n ${kept[$1]:-} ]] || opened "$listed-lefts-returns" "λ x is. ${whole}let said = known.lefts.ensures.value x is in first_of (assumption, $close)"
    [[ -n ${kept[$1]:-} ]] || opened "$listed-rights-returns" "λ x is. ${whole}let said = known.rights.ensures.value x is in first_of (assumption, $close)"
    opened "$listed-edge-returns" "λ at is. ${whole}let said = known.$edge.ensures.value at is in first_of (assumption, $close)"
}

# A piece that is named once stands where it is named, since each piece is a type with a proof for each method. One that keeps its
# pairs needs its own type, and a fused kernel a proof of its own, about parts that are named. A table that is written out is known by
# an equation and not by unfolding, so it stays apart too, as does a look-up, whose way is told of the piece. Rattle's search for the
# impls of a nested type takes several times longer from some level of nesting on, so a piece nests at most `deep` levels; the proofs
# give up on one with too many constructors, so it has at most `most`.
inline() {
    local named=() n it entry body depth at most=20 deep=5 fused='\(((Asof|Begins|Chained|Common|Covered|Either|Filled|Firsts|Forked|Having|Products|Rolled|Tested|Total|Totals) |Own (Boxed|Cases|Columns|Lone|Masked|Matches|Total)\))'
    for n in "${!text[@]}"; do
        entry=${text[n]}
        while [[ $entry =~ @([0-9]+) ]]; do entry=${entry/"${BASH_REMATCH[0]}"/} named[BASH_REMATCH[1]]=$((${named[BASH_REMATCH[1]]:-0} + 1)); done
    done
    for n in "${!text[@]}"; do
        entry=${text[n]}
        [[ ! $entry =~ $fused ]] || continue
        while [[ $entry =~ \(@([0-9]+)\) ]]; do
            it=${BASH_REMATCH[1]} entry=${entry/"${BASH_REMATCH[0]}"/}
            ((named[it] == 1)) && [[ -z ${kept[it]:-}${keyed[it]:-}${laid[it]:-}${ways_of[it]:-} && ! ${text[it]} =~ $fused && ${text[it]} != *'(cons '* ]] || continue
            # What an entry says comes last, after its kind, its number and its two objects.
            body=${text[it]} depth=0
            for ((at = ${#body} - 1; at >= 0; at--)); do
                case ${body:at:1} in ')') depth=$((depth + 1)) ;; '(') depth=$((depth - 1)) ;; esac
                ((depth > 0)) || [[ ${body:at-1:1} != ' ' ]] || break
            done
            body=${text[n]/"(@$it)"/"${body:at}"} at=${body//[^()]/}
            ((${#at} <= 2 * most)) || continue
            for ((depth = 0; ${#at} > 0; depth++)); do at=${at//()/}; done
            ((depth <= deep)) || continue
            text[n]=$body
            unset "text[$it]"
        done
    done
}

new_cells() {
    local n
    for n in "${!kept[@]}"; do
        printf 'k%s: KeyedOnce::new(&on), ' "$n"
        [[ $machine != codecol ]] || printf 'g%s: KeyedOnce::new(&on), ' "$n"
    done
    for n in "${!keyed[@]}"; do printf 's%s: KeyedOnce::new(&on), ' "$n"; done
}

# The program itself: its word is the term that the specs give. With tables that is what the function promises which takes them.
program_code() { # N ENTRY
    local piece=W$1 fields=';' word="λ _. erase programs.$name"
    if ((${#frames[@]})); then
        [[ -z ${open[$1]:-} ]] || piece+="(&self.held)"
        fields=$' {\n        held: Run,\n    }' word="λ p. specs.$name-w$1${open[$1]:+${held//@/p.held.on}}"
    fi
    printf '\n    #[derive(Drop)]\n    pub struct Program%s\n    impl Code<from!(%s)> for Program {\n        type To = to!(%s);\n        ghost word = { %s };\n\n        fn run(&self, x: &from!(%s)) -> Result<Few<to!(%s)>, Failed> { %s.run(x) }\n    }\n' \
        "$fields" "$2" "$2" "$word" "$2" "$2" "$piece"
    [[ " ${tabled[*]} " != *" $name "* ]] || printf '    impl Listed for Program {\n        type From = from!(%s);\n\n        fn table(&self) -> Result<Vec<(from!(%s), to!(%s))>, Failed> { %s.table() }\n    }\n' \
        "$2" "$2" "$2" "$piece"
    ((${#frames[@]} == 0)) || printf '    /// `%s` of these tables.\n    pub fn program(%s) -> Program\n        ensures { %sspecs.%s-w%s%s ≡ erase %s }\n    {\n        let on = On(%s);\n        Program { held: Run { %son } }\n    }\n' \
        "$name" "${taken%, }" "${within# → } → " "$name" "$1" "${open[$1]:+${held//@/result.held.on}}" "$typed" "$again" "$(new_cells)"
    printf '}\n#[allow(non_camel_case_types)]\npub use %s::Program as %s;\n' "$name$tail" "$name"
    ((${#frames[@]} == 0)) || printf '#[allow(non_snake_case)]\npub use %s::program as %s;\n' "$name$tail" "$name"
}

# The columns that the program takes of table I, by `need` of the program's word, where a table is its number.
takes_codecol() { # N I
    local takes marks= i a b made call proof n=0
    local -A is=()
    takes=$(printed "takes-$name-$2") takes="(${takes##*. })"
    takes=${takes//nothing/Takes::Nothing} takes=${takes//every/Takes::Whole} takes=${takes//whole/Takes::Whole}
    # From the inside out, as they are run. Only a finished part has no blank in it, and `is` has the proof of each.
    while [[ $takes =~ \(sides\ ([^\ \(\)]+)\ ([^\ \(\)]+)\) ]]; do
        a=${BASH_REMATCH[1]} b=${BASH_REMATCH[2]} n=$((n + 1)) made="Takes::of$n[$a,$b]" call=known.of
        ((n == 1)) || call+=-$n
        is[$made]="($call.ensures.value ∙ ap₂ cols.sides ${is[$a]:-refl} ${is[$b]:-refl})"
        takes=${takes/"${BASH_REMATCH[0]}"/"$made"}
    done
    proof=${is[$takes]:-refl}
    for ((; n > 0; n--)); do takes=${takes/"::of$n["/::of[}; done
    takes=${takes//[/(} takes=${takes//]/)} takes=${takes//,/, }
    for i in "${!frames[@]}"; do marks+=" (values.int (pos $i))"; done
    printf '\n    /// What `%s` takes of the rows of its table %s.\n    pub fn takes_%s() -> Takes\n        ensures { result ≡ cols.need (specs.%s-w%s%s) cols.whole %s }\n    { %s }\n' "$name" "$(($2 + 1))" "${frames[$2]}" "$name" "$1" "$marks" "$2" "$takes"
    printf '\npub %s-takes_%s-returns {𝓁} : needs.%s-takes_%s-returns-goal {𝓁}\n\nunfolding%s\n%s-takes_%s-returns known = %s\n' \
        "$name$tail" "${frames[$2]}" "$name$tail" "${frames[$2]}" "$words_are" "$name$tail" "${frames[$2]}" "$proof" >> "$proofs"
}

program_codecol() { # N ENTRY
    local i
    for i in "${!frames[@]}"; do takes_codecol "$1" "$i"; done
    local rows="W$1(&held)" asked=run given_out=out trusted= call="run(&W$1(&held), by)"
    local made= it made_parts
    for it in "${frames[@]}"; do made+="${made:+ && }$it.has(&takes_$it())"; done
    [[ -z $made ]] || made="if !($made) { return Err(Failed::Missing { operator: \"$name\", case: \"a table that was opened without a column that it takes\" }); } "
    made+="let on = On($again); let held = Run { $(new_cells)on };"
    if [[ -n $joined ]]; then
        asked='asof!asof' trusted=' trusted' within=" → cols.Trusted by.now.files$within" call="${bound/self.0/"&held"} asof!($2, by)"
        opened "$name$tail-program-asof!asof-requires" "(tt, tt, tt)" "$words_are"
        opened_parts "$name$tail-program" "$2" 1 'asof!'
        # Each part that is made here is known by an equation alone, as the tables are.
        made_parts=
        for ((it = ${#claims[@]}; it > 0; it--)); do made_parts+="known.asof!of$( ((it == 1)) || echo "-$it").ensures.value, "; done
        copies=$made_parts$copies
    fi >> "$proofs"
    if [[ -n ${capped[$1]:-} ]]; then
        trusted=' trusted' within=" → cols.Trusted by.now.files$within" call=trusted_$call asked=trusted_run
    fi
    local promise="raw.Gives (raw.table (typed.erase $typed)) (values.members out)"
    [[ -z $settles ]] || promise="meant.Lists $typed (values.members out)"
    if [[ $2 == Tabled* ]]; then
        printf '\n    /// The table of `%s`.\n    pub fn program(%sby: &By) -> Result<Tab, Failed>\n        ensures { (out : Val) → result ≡ Ok out%s → %s }\n        total_if { 2 < this-call.lock_limit }\n    { %s %s }\n' \
        "$name" "$taken" "$within" "$promise" "$made" "$call"
    else
        asked=batch given_out=at promise="cols.Answers (raw.run (typed.erase $typed)) xs.now at.0 at.1"
        [[ -z $settles ]] || promise="((f : Val → Option (List Val)) × (meant.Finds $typed f) × (cols.Answers f xs.now at.0 at.1))"
        [[ -z ${capped[$1]:-} ]] || asked=trusted
        printf '\n    /// The images of every row under `%s`, whose pairs have no end.\n    pub fn program(%sxs: &Col, by: &By) -> Result<(Runs, Col), Failed>\n        requires { cols.Fine xs.now }\n        ensures { (at : List ℕ × cols.Col) → result ≡ Ok at%s → %s }\n        total_if { 2 < this-call.lock_limit }\n    { %s %s(&%s, xs, by) }\n' \
            "$name" "$taken" "$within" "$promise" "$made" "$asked" "$rows"
    fi
    printf '}\n#[allow(non_snake_case)]\npub use %s::program as %s;\n' "$name$tail" "$name"
    for i in "${frames[@]}"; do printf '#[allow(non_snake_case)]\npub use %s::takes_%s as %s_%s;\n' "$name$tail" "$i" "$name" "$i"; done
    # The pieces' word is by computation alone the term that `ready` makes of the program. A tactic would search in both.
    # `ready` compares numbers where it asks whether a fold is `length`.
    local term=$typed same='subst (λ o. Gives o (members out))' side=1 standing= none= held=
    for it in "${!frames[@]}"; do standing+=" (stand $it)" none+=" (stand $it) refl"; done
    # `stand` means the table without rows, and what a program asks of its tables is so of empty ones: PROGRAM-empty says it.
    [[ -z $premise ]] || standing+=" (programs.$name-empty$none)"
    for it in "${frames[@]}"; do term=${term//"$it.now"/"known.args.$it.now"} held+="${held:+, }known.args.$it.now"; done
    [[ $2 == Tabled* ]] || same='subst (λ f. Answers f known.args.xs.now at.0 at.1)' side=0
    local stood="programs.$name$standing" runs=$term ends=
    # What `settled` runs is the program's meaning.
    if [[ -n $settles ]]; then
        stood="settled ($stood)" runs="(settled $term)"
        if [[ $2 == Tabled* ]]; then same="lists-meaning $term (members out) ($same" ends=")"; else same="(run (typed.erase $runs), finds-meaning $term, $same" ends=")"; fi
    fi
    printf '\npub %s-program-returns {𝓁} : needs.%s-program-returns-goal {𝓁}\n\nunfolding native.Decide.ℕ_discrete%s\n%s-program-returns known = λ %s is%s%s. %s (ready-same %s (%s) %s refl refl).%s (%sknown.%s.ensures.value %s is%s)%s\n' \
        "$name$tail" "$name$tail" "$words_are" "$name$tail" "$given_out" "$trusted" "${frames[*]/#/ ok-}${premise:+ given}" "$same" "[${held:+ $held }]" "$stood" "$runs" "$side" "${copies:+rw ($copies) at }" "$asked" "$given_out" "$trusted" "$ends" >> "$proofs"
}

for word in "${programs[@]}"; do
    parameters "$word"
    # The tables as parameters of a word, of a type and of the program's function.
    given= fields= held= bound=" let held = self.0;" taken= within= typed="programs.$name" again= sort= copies=
    for i in "${!frames[@]}"; do
        it=${frames[i]}
        # `held` has @ where a word names the tables.
        case $machine in
        codecol) of=Tab value="@.field-$i" now=$it.now copy="rel::Table::again($it)" ;;
        code)
            entry=$(printed "ends-$name-$i") entry=${entry#*Named } entry="Named ${entry%% ∷*}"
            of="Set<(from!($entry), to!($entry))>" objects=${entry#Named $i } objects=${objects% Id}
            value="(specs.$name-$it @.field-$i)" now="(specs.$name-$it $it.now)" copy="$it.copy()"
            printf '\nabbrev pub %s-%s : Machine (Set (Pair %s)) → Val\n%s-%s = view (Set (Pair %s))\n' "$name" "$it" "$objects" "$name" "$it" "$objects" >> "$words"
            ;;
        esac
        given+=" $it" fields+="pub $of, " held+=" $value" bound+=" let $it = &held.on.$i;" taken+="$it: &$of, "
        within+=" → (ok-$it : _)" typed+=" (typed.tab $now ok-$it)" again+="$copy, " sort+="Val → "
        copies+="${copies:+, }known.again"
        ((i == 0)) || copies+=-$((i + 1))
        copies+=.ensures.value
    done
    [[ -z $premise ]] || within+=" → (given : _)" typed+=" given"
    ((${#frames[@]} == 0)) || typed="($typed)"
    listed=$(printed "listed-$name")
    # One entry on each line, the whole program first.
    case $machine in
    code) for kind in Named Tabled Listing Shared; do listed=${listed//"$kind "/$'\n'"$kind "}; done ;;
    codecol) listed=${listed//step /$'\n'} ;;
    esac
    mapfile -t entries <<< "$listed"
    # Before the pieces stands what `left-over` says of the program.
    settles= lacks=
    if [[ $machine == codecol && ${entries[0]} != *none* ]]; then
        settles=1
        [[ ${entries[0]} != *at-left* ]] || lacks='nothing bounds the left side of `less`'
        [[ ${entries[0]} != *at-right* ]] || lacks='nothing bounds the right side of `less`'
        [[ -z $lacks ]] || lacks+=': compare it with a number that is known, or meet it (⊓) with a relation that a table gives'
        [[ ${entries[0]} != *of-converse* ]] || lacks='nothing lists the sources of a relation whose converse is asked for: meet it (⊓) with a relation that a table gives'
        [[ -n $lacks || -n $laws ]] || lacks="its contract needs rel's laws: give the rel_code of $crate \`laws = True\`"
    fi
    [[ $listed != *Pieces.Less* || -n $lacks ]] || lacks='`less` has pairs only inside a context, and this machine runs on one value after another: compile it with machine = "codecol"'
    [[ -z $lacks ]] || { echo "$specs.$name: $lacks" >&2; exit 1; }
    unset 'entries[0]'
    entries=("${entries[@]}")
    ((${#entries[@]})) || { echo "$specs.$name: antt nf printed no pieces: $listed" >&2; exit 1; }
    root= text=() kept=() sure=() entire=() capped=() goes=() lies=() keyed=() laid=() ranked=() ways_of=()
    words_are=${unfolds[*]/#/ programs.}
    for entry in "${entries[@]}"; do
        # On columns the plan says before each piece how it answers.
        does=
        if [[ $machine == codecol ]]; then
            [[ ! $entry =~ \ \((Named|Tabled|Listing|Shared)\  ]] || does=${entry%%"${BASH_REMATCH[0]}"*} entry=${entry#"$does ("}
            [[ $does =~ ^\((anew\ (true|false)|kept\ (true|false)\ (true|false))\)\ (true|false)\ (true|false)\ (apart|lie|laid|ranked)\ (true|false)\ (none|\(some\ (.*)\))$ ]] || { echo "$specs.$name: no piece of a plan: $does $entry" >&2; exit 1; }
            form=${BASH_REMATCH[1]%% *} holds=${BASH_REMATCH[2]}${BASH_REMATCH[3]} whole=${BASH_REMATCH[4]} caps=${BASH_REMATCH[5]} on=${BASH_REMATCH[6]} under=${BASH_REMATCH[7]} held_as_set=${BASH_REMATCH[8]} way=${BASH_REMATCH[10]}
        fi
        # Rust and AnTT both read `[ 1, 2 ]`, so a list inside an entry is written so. The ` ∷` that is left ends the entry.
        while [[ $entry =~ \(([^\(\)]*)\ ∷\ \[\]\) ]]; do entry=${entry/"${BASH_REMATCH[0]}"/"[ ${BASH_REMATCH[1]// ∷ /, } ]"}; done
        entry=${entry%% ∷*}
        [[ $machine == code ]] || entry=${entry%)}
        n=${entry#* } n=${n%% *}
        [[ $machine == code || $caps == false ]] || capped[n]=1
        [[ $machine == code || $on == false ]] || goes[n]=1
        [[ $machine == code || $under != lie ]] || lies[n]=1
        [[ $machine == code || $under != laid ]] || laid[n]=1
        [[ $machine == code || $under != ranked ]] || ranked[n]=1
        [[ $machine == code || $held_as_set == false ]] || keyed[n]=1
        [[ $machine == code || -z $way ]] || ways_of[n]=$way
        [[ $machine == code ]] || sure[n]=$holds
        [[ $machine == code || $form == anew ]] || kept[n]="Kept<K$n>" entire[n]=$whole
        while [[ $entry =~ 'Ref '([0-9]+) ]]; do entry=${entry/"${BASH_REMATCH[0]}"/@${BASH_REMATCH[1]}}; done
        text[n]=$entry root=${root:-$n}
    done
    # A piece is open where a table reaches it. On columns every piece takes the run.
    open=()
    for n in "${!text[@]}"; do
        entry=${text[n]}
        [[ $machine == code && ! $entry =~ \ frame[0-9]*\) ]] || open[n]=1
        while [[ $entry =~ @([0-9]+) ]]; do
            entry=${entry/"${BASH_REMATCH[0]}"/}
            [[ -z ${open[BASH_REMATCH[1]]:-} ]] || open[n]=1
        done
    done
    # A run on values asks a piece for each value that it meets, so an open one that lists its pairs keeps them.
    if [[ $machine == code ]]; then
        kept=()
        for n in "${!open[@]}"; do
            entry=${text[n]//@/K}
            [[ $entry != Listing* || $entry == *'(Tab '* ]] || kept[n]="Held<from!($entry), to!($entry), K$n>"
        done
    fi
    [[ $machine == code ]] || inline
    {
        printf '\n#[allow(non_snake_case)]\npub mod %s {\n' "$name$tail"
        imported | sed 's/^./    &/'
    } >> "$rt"
    ((${#open[@]} + ${#frames[@]} == 0)) || run_type >> "$rt"
    joined=
    for n in "${!text[@]}"; do
        [[ ${text[n]:-} == *'(Own (Asof '* ]] || continue
        # The cut names the word's piece once more for the whole program.
        [[ ${text[root]} != *" (@$n)" ]] || { unset "text[$root]"; root=$n; }
        # Its kernel has no other way to stand behind it, and what the answer rests on stands in the contract of the program.
        ((n == root)) || { echo "$specs.$name: an as-of join has to be a program of its own: take its table as a frame" >&2; exit 1; }
        [[ ${text[n]} != *'(Own (Asof NoType))'* ]] || { echo "$specs.$name: the word asof holds a term that isn't an as-of join: write it with FrameJoinCalc.latest" >&2; exit 1; }
        joined=1
    done
    for n in "${!text[@]}"; do
        # `@3` is piece 3. Where that is open, its word takes the program's tables, and its value the run.
        word=${text[n]} entry=${text[n]}
        for it in "${!open[@]}"; do word=${word//"(@$it)"/"(@$it$given)"} entry=${entry//"(@$it)"/"(Ref W$it held)"}; done
        printf '\n%s pub %s-w%s : %sTm\n%s-w%s%s = %s\n' "$opacity" "$name" "$n" "${open[n]:+$sort}" "$name" "$n" "${open[n]:+$given}" "${word//@/$name-w}" >> "$words"
        entry=${entry//@/W} entry=${entry//Var /Var X}
        [[ $joined$n == 1$root ]] || "piece_$machine" "$n" "$entry" >> "$rt"
        words_are+=" words.$name-w$n"
        [[ $machine == code || $joined$n == 1$root ]] || "opened_$machine" "$n" "$entry" >> "$proofs"
    done
    "program_$machine" "$root" "$entry" >> "$rt"
done

# Only a crate with a table of texts writes out letters.
[[ -z ${lettered:-} ]] || sed -i 's/^from Rattle.rel.specs.Values use members$/from Rattle.rel.specs.Values use cons, int, members, nil, one, pair\nfrom RattleGenerated.Prelude use pos\nfrom std.Path use ◌≡◌/' "$proofs"
