#!/bin/bash
swiftc -parse-as-library toggle.swift -o toggle 2>&1 | grep error: | sed "s/^/toggle\t/"; ./toggle 2>/dev/null | sed "s/^/toggle\t/"; echo "RC toggle $?"
