#!/bin/bash
clang -w -framework Foundation -framework CoreGraphics -framework CoreText coretext-emoji-fallback.m -o t 2>&1 | grep error: | sed "s/^/t\t/"; ./t > out.txt 2>&1; rc=$?; sed "s/^/t\t/" out.txt; echo "RC $rc"
