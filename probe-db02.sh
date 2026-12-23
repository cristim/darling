#!/bin/bash
# DB-02: where the modes of pkgutil --expand come from. Uses only packages built here, in a new temp dir.
set -u
umask 022
export PATH=/usr/bin:/bin:/usr/sbin:/sbin LC_ALL=C COPYFILE_DISABLE=1
W=$(mktemp -d) && cd "$W" || exit 1
trap 'cd /; rm -rf -- "$W"' EXIT
tree() { find "$1" -print | sort | while IFS= read -r p; do stat -f '%HT|%Sp|%z|%N' "$p"; done; }
run() { echo "--- \$ $*"; "$@" 2>&1; echo "exit=$?"; }
# name, type and mode of every entry of an archive's table of contents
toc() { echo "toc $1"; xar --dump-toc=- -f "$1" | grep -E '<(name|type|mode|file |/file)|</file>|encoding style'; }
mkdir -p root scripts
echo hello > root/hello.txt
printf '#!/bin/sh\nexit 0\n' > scripts/preinstall
chmod 755 scripts/preinstall
pkgbuild --quiet --root root --scripts scripts --identifier org.example.db02 --version 1.0 comp.pkg
productbuild --quiet --package comp.pkg product.pkg
toc comp.pkg
toc product.pkg
echo "=== product under umask 077"
(umask 077; run pkgutil --expand product.pkg p077)
tree p077
echo "=== --force on existing destinations"
mkdir empty full; echo marker > full/marker.txt
run pkgutil --force --expand comp.pkg empty; tree empty
run pkgutil --force --expand comp.pkg full; tree full
echo "=== own xar archive with modes, a link and other files"
mkdir -p src/dir; echo a > src/a; echo b > src/dir/b; chmod 640 src/a; chmod 600 src/dir/b; chmod 750 src/dir; ln -s a src/link
(cd src && xar -cf ../own.xar a dir link)
toc own.xar
run pkgutil --expand own.xar x-own
[ -e x-own ] && tree x-own
echo "=== relative and trailing slash destination"
run pkgutil --expand comp.pkg new/
[ -e new ] && tree new
echo "=== done"
