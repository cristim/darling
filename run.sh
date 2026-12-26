#!/bin/bash
clang -w -framework AppKit sym.m -o sym && ./sym 2>/dev/null | sed "s/^/sym\t/"; echo "RC sym $?"
