#!/bin/bash
cd "$(dirname "$0")/probe" || exit 1
r=0; clang -w abm.c -o abm || r=1; clang -fno-objc-arc -w match.m -framework Foundation -o match || r=1
root=$(diskutil info -plist / | plutil -extract DeviceIdentifier raw -); cont=$(diskutil info -plist / | plutil -extract APFSContainerReference raw - 2>/dev/null)
echo "== abm (identifiers of length ${#root} and ${#cont})"
for f in abm_get_isc_device_path abm_get_recovery_device_path; do for a in "" / "$root" "$cont" "/dev/$root" "/dev/$cont" nodisk; do for s in "" size; do perl -e 'alarm 10; exec @ARGV' ./abm $f "$a" $s 2>/dev/null; e=$?; [ $e = 0 ] || echo "$f first length ${#a} $s: status $e"; done; done; done
echo "== match"; for i in 0 1 2 3 4 5 6 7 8 9; do perl -e 'alarm 10; exec @ARGV' ./match $i 2>/dev/null; e=$?; [ $e = 0 ] || echo "match $i status $e"; done; echo "== end"; exit $r
