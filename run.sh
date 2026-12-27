#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0; bad=0; uname -m
clang -Wall -Wextra -Werror memorystatus-pressure.c -o t || exit 1; ./t || { echo "status $?"; bad=1; }; echo "== end"; exit $bad
