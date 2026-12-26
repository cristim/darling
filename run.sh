#!/bin/bash
cd "$(dirname "$0")" || exit 1
clang -w nsnotificationcenter-post-without-sender.m -framework Foundation -o ns && clang -w cfnotification-post-without-object.c -framework CoreFoundation -o cf || exit 1
perl -e 'alarm 60; exec @ARGV' ./ns; a=$?; perl -e 'alarm 60; exec @ARGV' ./cf; b=$?
[ $a$b = 00 ]
