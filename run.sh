#!/bin/bash
cd foundation; rc=0; t=tests/measurementformatter-rules-host.sh; F=src/NSMeasurementFormatterRules.h
bash $t ../icu/icu/icu4c/source && echo "ok after" || { echo "FAILED after"; rc=1; }
cp $F /tmp/new.h
mutate() { sed -i "$2" $F; if cmp -s $F /tmp/new.h; then echo "FAILED $1 changed nothing"; rc=1; elif out=$(bash $t ../icu/icu/icu4c/source 2>&1); then echo "FAILED $1 survived"; rc=1; else echo "ok $1 caught: $(grep -m1 -E 'FAIL|error' <<<"$out")"; fi; cp /tmp/new.h $F; }
mutate cm-to-km 's/{1000, "kilometers"}/{900, "kilometers"}/'
mutate no-yard 's/ {274.32, "yards"},//'
mutate no-quart 's/ {8 \* NSMF_CUP, "quarts"},//'
mutate no-nan 's/if (isnan(baseValue))/if (0)/'
mutate keep-given 's/{{0, NULL}, {1, "bytes"}/{{0, "bytes"}, {1, "bytes"}/'
mutate typo-unit 's/"kilovolts"/"kiloVolts"/'
mutate no-class-check 's/strcmp(scale->className, className) != 0/0/'
mutate stop-tolerance 's/ \* (1 - 1e-12)//'
exit $rc
