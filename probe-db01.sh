#!/bin/bash
# DB-01: pkgutil --expand black-box behaviour. Uses only content created here.
set -u
umask 022
export PATH=/usr/bin:/bin:/usr/sbin:/sbin
export LC_ALL=C COPYFILE_DISABLE=1
ORIG=${TMPDIR:-/tmp}
while [ "$ORIG" != / ] && [ "${ORIG%/}" != "$ORIG" ]; do ORIG=${ORIG%/}; done
W=$(mktemp -d "$ORIG/db01.XXXXXX" 2>/dev/null) || { echo "mktemp failed" >&2; exit 1; }
cd "$W" 2>/dev/null || { echo "cannot enter work dir" >&2; exit 1; }
REAL=$(pwd -P) || exit 1
cd "$REAL" 2>/dev/null || { echo "cannot enter work dir" >&2; exit 1; }
export TMPDIR="$REAL"

# Removes only the resolved work dir, and only if it has the mktemp name.
cleanup() {
	cd / || return
	case "${REAL##*/}" in
	db01.??????) [ "${REAL#/}" != "$REAL" ] && rm -rf -- "$REAL" ;;
	esac
}
trap cleanup EXIT
trap 'exit 1' HUP INT PIPE TERM

# One "length, path, label" line per spelling of a path, with and without /private.
spell() {
	local p
	case "$2" in /*) ;; *) return ;; esac
	for p in "$2" "/private$2" "${2#/private}"; do
		# a very short parent would mangle unrelated output
		case "$p" in
		/|/tmp|/var|/var/tmp|/private|/private/tmp|/private/var|/private/var/tmp) continue ;;
		esac
		printf '%s\t%s\t%s\n' "${#p}" "$p" "$1"
	done
}
MAP=$({
	spell WORK "$REAL"
	spell WORK "$W"
	spell TMPBASE "${REAL%/*}"
	spell TMPBASE "$ORIG"
} | sort -rn)

# Literal replacement, longest path first, so no temp path reaches the output.
clean() {
	local line n p label m
	local userdir='(/private)?/var/folders/[^/[:space:]]+/[^/[:space:]]+'
	while IFS= read -r line || [ -n "$line" ]; do
		while IFS=$'\t' read -r n p label; do
			[ -n "$p" ] && line=${line//"$p"/$label}
		done <<< "$MAP"
		# any other per-user macOS dir (T, C, X, 0), up to the hash
		while [[ $line =~ $userdir ]]; do
			m=${BASH_REMATCH[0]}
			line=${line//"$m"/USERDIR}
		done
		printf '%s\n' "$line"
	done
}

run() {
	echo "--- \$ $*"
	"$@" > out.txt 2> err.txt
	rc=$?
	echo "exit=$rc"
	echo "stdout:"; clean < out.txt
	echo "stderr:"; clean < err.txt
}

# Names, types, modes and sizes only. No file content is printed.
tree() {
	if [ ! -e "$1" ] && [ ! -L "$1" ]; then echo "tree $1: does not exist"; return; fi
	echo "tree $1 (type|mode|size|name)"
	find "$1" -print | sort | while IFS= read -r p; do
		stat -f '%HT|%Sp|%z|%N' "$p"
	done
}

# First 4 bytes of every regular file, to tell archive formats apart.
magic() {
	[ -d "$1" ] || return 0
	echo "magic of files under $1"
	find "$1" -type f -print | sort | while IFS= read -r p; do
		echo "$p: $(od -An -tx1 -N4 "$p" | tr -d ' \n')"
	done
}

echo "=== sw_vers"; sw_vers

mkdir -p root/sub scripts res
echo "hello from db01" > root/hello.txt
echo "nested file" > root/sub/nested.txt
printf '#!/bin/sh\necho db01\n' > root/tool.sh
chmod 755 root/tool.sh
for m in 0600 0777; do
	printf '#!/bin/sh\necho db01\n' > "root/mode$m.sh"
	printf '#!/bin/sh\nexit 0\n' > "scripts/mode$m.sh"
	chmod "$m" "root/mode$m.sh" "scripts/mode$m.sh"
done
ln -s hello.txt root/link
printf '#!/bin/sh\nexit 0\n' > scripts/preinstall
printf '#!/bin/sh\nexit 0\n' > scripts/postinstall
echo "helper data" > scripts/helper.txt
chmod 755 scripts/preinstall scripts/postinstall
echo "db01 readme" > res/readme.txt

echo "=== build"
run pkgbuild --root root --scripts scripts --identifier org.example.db01 \
	--version 1.0 --install-location /usr/local/db01 comp.pkg
run productbuild --package comp.pkg --resources res product.pkg
run pkgbuild --root root --identifier org.example.db01noscripts --version 1.0 \
	--install-location /usr/local/db01 noscripts.pkg

echo "=== expand: success cases"
for n in comp product noscripts; do
	run pkgutil --expand "$n.pkg" "x-$n"
	tree "x-$n"
	magic "x-$n"
done

echo "=== expand: under umask 077"
umask 077
run pkgutil --expand comp.pkg x-umask077
tree x-umask077
umask 022

echo "=== expand: existing destinations"
mkdir empty full
echo marker > full/marker.txt
echo marker > afile
for d in empty full full/ afile; do
	run pkgutil --expand comp.pkg "$d"
	tree "${d%/}"
done
echo "afile still says: $(cat afile 2>&1)"
run pkgutil --expand comp.pkg x-comp
tree x-comp

echo "=== expand: bad input"
run pkgutil --expand missing.pkg x-missing
tree x-missing
echo "this is not a package" > notapkg.pkg
run pkgutil --expand notapkg.pkg x-notapkg
tree x-notapkg
: > zero.pkg
run pkgutil --expand zero.pkg x-zero
tree x-zero
run pkgutil --expand root x-fromdir
tree x-fromdir
run pkgutil --expand comp.pkg no/such/parent/dest
tree no

echo "=== expand: argument count"
run pkgutil --expand comp.pkg
run pkgutil --expand
echo "=== done"
