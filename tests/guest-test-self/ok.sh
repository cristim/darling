#!/bin/sh
echo "arguments: $*"; ps -ax | grep -c "[h]ang\|[s]leep 1"
[ "$1" = one ] && [ "$2" = two ]
