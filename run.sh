#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
clang -fobjc-arc -w kinds.m -framework Foundation -framework AppKit -o kinds || exit 1
for l in MapsSupport VirtualGarage GeoAnalytics SAObjects PeopleSuggester CoreRoutine; do echo "== $l"; perl -e 'alarm shift; exec @ARGV' 40 ./kinds $l "" < /dev/null 2>&1 | cut -c1-300; echo "status ${PIPESTATUS[0]}"; done
exit 0
