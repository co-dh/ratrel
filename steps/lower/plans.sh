# plans.sh JOB: checks steps/lower with Rattle's own type, computes every test, and writes the 22 plans to $O/all.rt; stops at the first fault.
# bz computes no nf, so antt does it over the project files in $L/p; there steps/plan's types are $L/types/Lib.antt, kept by hand.
L=/data/tmp/rel-compiler/scratch/lower; D=/data/tmp/rel-compiler/wt/q3spec/steps/lower/specs; M=/data/tmp/rel-compiler/wt/q3spec/steps/meaning/specs
O=$L/plans; mkdir -p $O; rm -f $O/*
antt() { ( ulimit -v 16000000; export ANTT_CACHE_DIR=$L/cache; cd $L/p/Rattle.$1.specs && timeout 560 /data/tmp/rel-compiler/scratch/op/antt $2 --process-memory 12GiB "${@:3}" ); }
dev() { ( cd /data/tmp/rel-compiler/wt/q3spec && CAP_MEM_MB=24576 CAP_JOB=$1 /home/dh/.local/bin/cap /data/tmp/rel-compiler/bin/bz run $2 > /dev/null 2>&1 ); }
stop() { echo "STOPPED: $1"; exit 1; }
dev $1 //steps/lower:steps_lower.dev || stop "bz run steps_lower.dev, /data/tmp/job/$1.log"
antt steps_lower check $D/Readings.antt > $O/check.log 2>&1 || stop "antt check, $O/check.log"
run() { antt $1 nf $2 $3 --step-limit 4000000000 > $O/$3.raw 2>$O/$3.err || { echo "$3"; cat $O/$3.err; return 1; }; }
# A verdict, with its names short. The text of a plan never goes through here.
verdict() { run $1 $2 $3 && grep -v "note:\|^antt: memory" $O/$3.raw | sed -E 's/(Rattle[A-Za-z_]*|std|native)\.([A-Za-z_0-9]+\.)*//g' > $O/$3; }
# All that nf printed must be one string, which jq reads as it stands; anything beside it is a fault.
text() { run $1 $2 $3 && jq -ers 'if length == 1 and (.[0] | type) == "string" then .[0] else error("not one text") end' $O/$3.raw > $O/$3.rt 2>>$O/$3.err || { echo "$3"; cat $O/$3.err; return 1; }; }
export -f antt run verdict text; export L D M O
names() { for q in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22; do echo $1$q; done; }
{ names f; names r; } | xargs -P 12 -I{} bash -c 'verdict steps_lower $D/Queries.antt {}' > $O/failed 2>&1 || stop "antt nf, $O/failed"
{ names t; echo file-begins; echo file-ends; } | xargs -P 12 -I{} bash -c 'text steps_lower $D/Queries.antt {}' > $O/failed 2>&1 || stop "a plan's text, $O/failed"
for t in laws laws-of-lines q18-risen q18-shuffled q18-blocks; do verdict steps_lower $D/Tests.antt $t || stop $t; grep -q equal $O/$t || stop "$t has no answer"; grep -qE "differs|fails|no-plan|no-rows" $O/$t && stop "$t, $O/$t"; done
verdict steps_meaning $M/Tests.antt wrong-tests || stop wrong-tests; [ "$(cat $O/wrong-tests)" = "[]" ] || stop "$(cat $O/wrong-tests)"
for q in 1 2 3 4 5 6 7 8 9 10 11 12 13 14 15 16 17 18 19 20 21 22; do
  [ "$(cat $O/f$q)" = "[]" ] || stop "Q$q has faults: $(cat $O/f$q)"
  [ "$(grep -oE "equal|differs|fails|no-plan|no-rows" $O/r$q | tr '\n' ' ')" = "equal equal equal equal equal equal " ] || stop "Q$q isn't its spec, $O/r$q"
done
cat $O/file-begins.rt $O/t1.rt $O/t2.rt $O/t3.rt $O/t4.rt $O/t5.rt $O/t6.rt $O/t7.rt $O/t8.rt $O/t9.rt $O/t10.rt $O/t11.rt $O/t12.rt $O/t13.rt $O/t14.rt $O/t15.rt $O/t16.rt $O/t17.rt $O/t18.rt $O/t19.rt $O/t20.rt $O/t21.rt $O/t22.rt $O/file-ends.rt > $O/all.part || stop "a text is missing"
held=$(grep -oE '^pub static p[0-9]+: Steps = ' $O/all.part | grep -oE 'p[0-9]+' | tr '\n' ' ')
want="$(names p | tr '\n' ' ')"
[ "$held" = "$want" ] || stop "$O/all.part holds the plans $held, not $want"
mv $O/all.part $O/all.rt || stop "$O/all.rt"
echo "$(echo $held | wc -w) plans, no fault, 6 of 6 runs as the specs say; $(wc -c < $O/all.rt) characters in $O/all.rt"
