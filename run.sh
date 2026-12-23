#!/bin/bash
cd darling; rc=0; git rev-parse HEAD
t() { local n=$1; shift; if out=$(timeout 120 "$@" 2>&1); then echo "ok $n: $(tail -1 <<<"$out")"; else echo "FAILED $n ($?)"; tail -30 <<<"$out"; rc=1; fi; }
t install-bindir sh tests/install-bindir.sh .
t uninstall sh tests/uninstall.sh .
t shutdown-own bash tests/shutdown-user-own-containers.sh
for d in bin program; do
  gcc -std=gnu11 -Wall -Wextra -D_GNU_SOURCE -DLAUNCHER_BINDIR="\"$d\"" -Isrc/startup tests/launcher/mode.c src/startup/launcher-mode.c src/startup/launcher-server.c -o /tmp/mode-$d || rc=1
  t mode-$d /tmp/mode-$d
done
gcc -std=gnu11 -Wall -Wextra -D_GNU_SOURCE -Isrc/startup tests/launcher/mode.c src/startup/launcher-mode.c src/startup/launcher-server.c -o /tmp/mode-default || rc=1
t mode-default /tmp/mode-default
mkdir /tmp/di; printf 'cmake_minimum_required(VERSION 3.13)\nproject(di NONE)\ninclude(GNUInstallDirs)\nenable_testing()\nset(CMAKE_SOURCE_DIR %s)\nadd_subdirectory(%s/src/desktop-integration desktop)\n' "$PWD" "$PWD" > /tmp/di/CMakeLists.txt
t di-configure cmake -S /tmp/di -B /tmp/di/build -DCMAKE_INSTALL_PREFIX=/usr/local
t desktop python3 tests/darling-desktop.py src/desktop-integration/darling-desktop src/desktop-integration/org.darlinghq.Darling.xml /tmp/di/build/desktop/org.darlinghq.Darling.MachOBinary.desktop /tmp/di/build/desktop/org.darlinghq.Darling.AppBundle.desktop /usr/local/bin
exit $rc
