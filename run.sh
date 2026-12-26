#!/bin/bash
cd "$(dirname "$0")" || exit 1
clang -fno-objc-arc -Wall communicationsfilter.m -framework Foundation -o t || exit 1
perl -e 'alarm 60; exec @ARGV' ./t; a=$?
defaults write -g AppleLocale de_DE; echo "== home country de"; perl -e 'alarm 60; exec @ARGV' ./t; b=$?
defaults write -g AppleLocale es_419; echo "== region 419"; perl -e 'alarm 60; exec @ARGV' ./t; c=$?
[ $a$b$c = 000 ]
