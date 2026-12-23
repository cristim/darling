#!/bin/bash
# top must list processes and must not print reports about missing system calls
out=$(top -l 1 2>&1); rc=$?
echo "$out" | head -30
echo "exit $rc, $(echo "$out" | grep -c 'Unimplemented syscall') reports"
[ $rc -eq 0 ] || { echo "FAIL: top failed"; exit 1; }
echo "$out" | grep '^PID' > /dev/null || { echo "FAIL: no process list"; exit 1; }
if echo "$out" | grep 'Unimplemented syscall' > /dev/null; then echo "FAIL: top printed reports"; exit 1; fi
echo "PASS: top is quiet"
