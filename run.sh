#!/bin/bash
clang -w -fobjc-arc -framework AppKit -framework CoreText emoji.m -o emoji 2>&1 | grep error: | sed "s/^/emoji\t/"; ./emoji 2>/dev/null | sed "s/^/emoji\t/"; echo "RC emoji $?"
