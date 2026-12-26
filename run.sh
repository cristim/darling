#!/bin/bash
cd "$(dirname "$0")" || exit 1
clang -Wall corephonenumbers.m -framework Foundation -o t || exit 1
perl -e 'alarm 60; exec @ARGV' ./t
