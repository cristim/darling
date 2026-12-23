#!/bin/sh
[ -n "${APPLE_BUMP_BASH:-}" ] || { APPLE_BUMP_BASH=1; export APPLE_BUMP_BASH; exec /bin/bash "$0" "$@"; }
# exit 0 pass, 1 fail, 77 skipped (not a pass)
set -u
ulimit -c 0
fail() { echo "RESULT FAIL $*"; exit 1; }
pass() { echo "RESULT PASS $*"; exit 0; }
skip() { echo "RESULT SKIP $*"; exit 77; }
need() { local f; for f; do [ -x "$f" ] || skip "no $f in the guest"; done; }
W=$(mktemp -d /tmp/applebump.XXXXXX) && cd "$W" || fail "no work directory"
need /usr/bin/vim
export HOME=$W TERM=dumb
printf 'int main(void) { return 0; }\n' > a.c
/usr/bin/vim -N -u NONE -i NONE -n -es -c 'redir! > r1' -c 'echo $VIMRUNTIME' -c 'redir END' -c 'qa!' < /dev/null > out 2>&1
rt=$(tr -d '\r\n' < r1); echo "runtime $rt"
[ -n "$rt" ] && [ -f "$rt/filetype.vim" ] && [ -f "$rt/defaults.vim" ] && [ -f "$rt/doc/tags" ] || fail "runtime files are missing"
/usr/bin/vim -N -u NONE -i NONE -n -es -c 'filetype plugin on' -c 'syntax on' -c 'edit a.c' -c 'redir! > r2' -c 'echo &ft exists("b:current_syntax")' -c 'redir END' -c 'qa!' < /dev/null > out 2>&1
[ "$(tr -d '\r\n' < r2)" = "c 1" ] || { cat r2; head -5 out; fail "no syntax for a C file"; }
/usr/bin/vim -N -u NONE -i NONE -n -es -c 'help' -c 'redir! > r3' -c 'echo &bt' -c 'redir END' -c 'qa!' < /dev/null > out 2>&1
[ "$(tr -d '\r\n' < r3)" = help ] || fail "no :help"
: > empty.vim
/usr/bin/vim -N -u empty.vim -i NONE -n -es -c 'redir! > r4' -c 'echo exists("g:loaded_matchparen") exists("g:loaded_netrwPlugin") "[" . v:errmsg . "]"' -c 'redir END' -c 'qa!' < /dev/null > out 2>&1
[ "$(tr -d '\r\n' < r4)" = "1 1 []" ] || { cat r4; head -5 out; fail "the plugins do not load"; }
pass "vim runtime"
