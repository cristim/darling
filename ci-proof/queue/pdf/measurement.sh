# NSMeasurementFormatter rules: before fails, after passes, the previous header and every mutant fail.
. "$(dirname "$0")/../common.sh"
head_is 7be9a3dce
export TMPDIR=$OUT
S=$OUT
mkdir -p "$S/before" "$S/mut" "$S/pass2"
T=$W/tests/measurementformatter-rules-host.sh
run() { # name src-dir pass|fail
	local r=0 got
	SRC_DIR=$2 timeout 60 bash "$T" "$ICU" >"$S/$1.log" 2>&1 || r=$?
	got=pass; [ $r = 0 ] || got=fail
	echo "== $1: exit $r (wanted $3)"; grep -m3 -E "FAIL|error|PASS|differs|^id |not declared" "$S/$1.log"
	[ $got = "$3" ] || fail "$1"
}
mutate() {
	mkdir -p "$S/mut/$1"
	sed "$2" "$W/src/NSMeasurementFormatterRules.h" >"$S/mut/$1/NSMeasurementFormatterRules.h"
	if cmp -s "$W/src/NSMeasurementFormatterRules.h" "$S/mut/$1/NSMeasurementFormatterRules.h"; then
		fail "$1: mutation did not apply"; return
	fi
	run "$1" "$S/mut/$1" fail
}
run before "$S/before" fail
run after "$W/src" pass
git -C "$W" show 90df52347:src/NSMeasurementFormatterRules.h >"$S/pass2/NSMeasurementFormatterRules.h"
run previous-head "$S/pass2" fail
mutate temperature-variants 's/category->large > 0 || category->small > 0 ? 3 : 1;/3;/'
mutate keep 's/ \&\& \*preferred == provided)/ \&\& 0)/'
mutate large 's/unitSize >= category->large/unitSize > category->large/'
mutate small 's/else if (unitSize < category->small)/else if (0)/'
mutate yard-small 's/"length", NULL, 1000, 0.1/"length", NULL, 1000, 1/'
mutate short-ton 's/"mass", NULL, 900, 0.1/"mass", NULL, 1000, 0.1/'
mutate speed 's/"speed", "road-travel"/"speed", NULL/'
mutate energy 's/"energy", "person-usage"/"energy", NULL/'
mutate fuel 's/"consumption", "vehicle-fuel"/"consumption", NULL/'
mutate tolerance 's/(1 - 1e-12)/1/'
mutate natural-one-step 's/while (step < 4/if (step < 4/'
mutate natural-nan 's/if (!(magnitude > 0))/if (magnitude == 0)/'
mutate imperial 's/{UAMEASUNIT_LENGTH_MILE, 1609.344}, /{UAMEASUNIT_LENGTH_MILE, 1609344}, /'
mutate width 's/unitStyle == 3 ?/unitStyle == 2 ?/'
mutate narrow 's/return UAMEASFMT_WIDTH_NARROW;/return UAMEASFMT_WIDTH_SHORT;/'
mutate gallon-swap 's/"gallons", UAMEASUNIT_VOLUME_GALLON}/"gallons", UAMEASUNIT_VOLUME_GALLON_IMPERIAL}/; s/"imperialGallons", UAMEASUNIT_VOLUME_GALLON_IMPERIAL}/"imperialGallons", UAMEASUNIT_VOLUME_GALLON}/'
mutate dup-unit 's/{"NSUnitSpeed", "knots", UAMEASUNIT_SPEED_KNOT}/{"NSUnitSpeed", "knots", UAMEASUNIT_SPEED_MILE_PER_HOUR}/'
mutate bad-name 's/{"NSUnitSpeed", "knots",/{"NSUnitSpeed", "knot",/'
verdict
