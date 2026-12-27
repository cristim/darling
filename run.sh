#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0
bad=0; t=sysmon_processes.m; clang -fno-objc-arc -w $t -framework Foundation -o t || exit 1
mkdir -p own/usr/lib; clang -fno-objc-arc -w -I. -include os/object_private.h -dynamiclib src/*.m src/sysmon.c -framework Foundation -undefined dynamic_lookup -install_name "$PWD/own/usr/lib/libsysmon.dylib" -o own/usr/lib/libsysmon.dylib || exit 1
clang -fno-objc-arc -w -DDARLING -DROOT="\"$PWD/own\"" $t -framework Foundation -o t_own || exit 1
uname -m
echo "== apple"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t 2>/dev/null || { echo "status $?"; bad=1; }
echo "== own"; perl -e 'alarm 60; exec @ARGV or exit 127' ./t_own 2>/dev/null || { echo "status $?"; bad=1; }
echo "== end"; exit $bad
