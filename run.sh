#!/bin/bash
clang -w -framework Foundation -framework CoreText fallback.m -o t 2>&1 | grep error: ; ./t 2>&1 | fold -w 900 | sed "s/^/t\t/"; echo "RC ${PIPESTATUS[0]}"
