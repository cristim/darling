#!/bin/bash
# Mounts a public disk image with darling-dmg on plain Linux and lists it.
set -u
mkdir -p "$RUNNER_TEMP/work/logs"; cd "$RUNNER_TEMP/work"
exec > >(tee logs/results.txt) 2>&1
uname -m
git clone -q --recurse-submodules https://github.com/darlinghq/darling-dmg.git src && git -C src log -1 --format=%h
curl -fsSL -o a.dmg https://github.com/audacity/audacity/releases/download/Audacity-4.0.2/audacity-macOS-4.0.2-arm64.dmg; ls -l a.dmg | cut -c1-60
for c in "g++ -O0" "clang++ -O2"; do
	set -- $c
	echo "##### $c"
	cmake -S src -B "b-$1" -DCMAKE_CXX_COMPILER="$1" -DCMAKE_BUILD_TYPE=None -DCMAKE_CXX_FLAGS="$2" >logs/cmake-$1.txt 2>&1 && cmake --build "b-$1" -j4 >logs/build-$1.txt 2>&1 || { echo BUILD FAILED; tail -15 logs/build-$1.txt logs/cmake-$1.txt; continue; }
	mkdir -p "m-$1"
	timeout 60 "b-$1/darling-dmg" a.dmg "m-$1" >logs/mount-$1.txt 2>&1; echo "mount status $?"
	head -c 1500 logs/mount-$1.txt
	sleep 2
	ls -la "m-$1"; echo "ls status $?"
	find "m-$1" -type f 2>&1 | wc -l
	find "m-$1" -type f -print0 2>/dev/null | sort -z | xargs -0 cat 2>logs/read-$1.txt | sha256sum; head -3 logs/read-$1.txt
	fusermount -u "m-$1"
done
