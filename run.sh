#!/bin/bash
cd "$(dirname "$0")" || exit 1
clang -Wall telephonyutilities_functions.m -framework Foundation -o functions || exit 1
perl -e 'alarm 60; exec @ARGV' ./functions; a=$?
clang -fobjc-arc -w notify.m -framework Foundation -o notify && perl -e 'alarm 60; exec @ARGV' ./notify
defaults write -g AppleLocale de_DE; echo "with a German home country:"; perl -e 'alarm 60; exec @ARGV' ./functions; b=$?
exit $((a | b))
