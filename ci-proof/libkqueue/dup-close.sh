#!/usr/bin/env bash
D=${OUT:?}
H=$(cd "$(dirname "$0")" && pwd)
R=$H/host
L=${KQUEUE:?}
X=${XNU:?}
B=darling/src/libsystem_kernel/emulation/src/xnu_syscall/bsd/impl I=darling/src/libsystem_kernel/emulation/include
export TMPDIR=$D/tmp ASAN_OPTIONS=detect_leaks=0; ulimit -c 0; O=$D/d6; mkdir -p "$TMPDIR" "$O"
exec > "$D/step6.log" 2>&1
# test/configure is a link to a generated file which the repository does not carry
sum() { (cd "$L" && cat $(git ls-files src test | grep -vx test/configure) | sha256sum | cut -c1-16); }
[ "$(git -C "$L" rev-parse --short HEAD)" = 08f797b ] || { echo "WRONG HEAD, want 08f797b"; exit 1; }
echo "source before: $(sum) HEAD $(git -C "$L" rev-parse --short HEAD) dirty=$(git -C "$L" status --porcelain | wc -l)"
# "before" is the branch without the closing of refused registrations
for t in base:5caef5c old:19d865a before:19d865a parent:644b5f0; do mkdir -p "$O/${t%%:*}lk"; git -C "$L" archive "${t#*:}" src include test | tar -x -C "$O/${t%%:*}lk"; done
# "old" is an earlier draft of the fix, rebuilt from the branch and a patch
patch -s -p1 -d "$O/oldlk" < "$H/old.patch" || echo "BUILD FAILED old"
for t in main:origin/main pr414:cf4cd570 oldx:767961c3; do mkdir -p "$O/x-${t%%:*}"; git -C "$X" archive "${t#*:}" darling/src/libsystem_kernel/emulation | tar -x -C "$O/x-${t%%:*}"; done
mkdir -p "$O/x-pr414/t"; git -C "$X" archive cf4cd570 darling/tests | tar -x -C "$O/x-pr414"
find "$O" -type f -size 0 -name '*.c' | head -3 | sed 's/^/EMPTY /'

echo "== committed test"
# the draft preceding the fix, rebuilt from the branch and a patch
mkdir -p "$D/prev"; git -C "$L" archive 2be9a2a src include | tar -x -C "$D/prev"; patch -s -p1 -d "$D/prev" < "$H/prev.patch" || echo "BUILD FAILED prev"
mkdir -p "$O/prevlk"; cp -r "$D/prev/src" "$D/prev/include" "$O/prevlk/"
h() { sh "$1" "$2" > "$O/h.txt" 2>&1; rc=$?
  # the fixture prints PASS or FAIL only when it was built and ran to its end
  if grep -qE '^(PASS|FAIL) (dup-close|proc-track)' "$O/h.txt"; then what="ran"
  elif grep -q 'error:' "$O/h.txt"; then what="BUILD FAILED"
  else what="DID NOT FINISH"; fi
  echo "[$3] $what rc=$rc fails=$(grep -c '^FAIL line' "$O/h.txt") $(grep -v '^FAIL line' "$O/h.txt" | head -3 | cut -c1-200 | tr '\n' ';')"; }
h "$L/test/run-dup-close-host.sh" "$L" head; grep '^FAIL line' "$O/h.txt"
h "$L/test/run-dup-close-host.sh" "$O/baselk" base
# the parent of this change: the proc and fs descriptors
h "$L/test/run-dup-close-host.sh" "$O/parentlk" parent; grep '^FAIL line' "$O/h.txt" | cut -c1-120
# 305fde0 also needs its own helpers cut out
mkdir -p "$O/t305"; cp "$L/test/dup-close-host.c" "$L/test/run-dup-close-host.sh" "$O/t305/"
python3 -I - "$O/t305" <<'PY'
import sys
d = sys.argv[1]
s = open(d + '/run-dup-close-host.sh').read()
a = s.index("awk '/^kqueue_close"); b = s.index('# prints the function $2')
s = s[:a] + """{ awk '/^knote_set_epollfd\\(/ { print "void"; on = 1 } on { print } on && /^}/ { exit }' "$src/common/knote.c"
awk '/^kqueue_move_epfd\\(/ { print "#ifdef DARLING"; print "static void"; on = 1 } /^kqueue_close\\(int kqfd\\)$/ { c = 1 } on { print } c && /^}/ { exit }' "$src/common/kqueue.c" | sed 's/^int VISIBLE$/int/'
} > "$work/close.inc"
""" + s[b:]
open(d + '/run-dup-close-host.sh', 'w').write(s)
PY
h "$O/t305/run-dup-close-host.sh" "$O/oldlk" 305fde0; grep '^FAIL line' "$O/h.txt" | head -12 | cut -c1-120

echo "== mutations (committed test)"
m() { rm -rf "$O/mut"; mkdir -p "$O/mut"; cp -r "$L/src" "$O/mut/"; sed -i "$2" "$O/mut/src/$1"
  cmp -s "$L/src/$1" "$O/mut/src/$1" && { echo "not applied: $2"; return; }
  h "$L/test/run-dup-close-host.sh" "$O/mut" "$1 $2"; }
m linux/platform.c 's/kq->kq_id = kq_internal_fd(_dup_4libkqueue(number));/kq->kq_id = number;/'
m linux/platform.c '/^    (void) fcntl(number, F_SETFD, FD_CLOEXEC);$/d'
m linux/platform.c '/^        number = kq_internal_fd(number);$/s/.*/        ;/'
m linux/platform.c '/if (kq->kq_id < 0) {$/,/errno = EMFILE;/{/__close_for_kqueue(number);/d}'
m linux/platform.c '/if (filter_register_all(kq) < 0) {$/,/^#endif$/{/__close_for_kqueue(number);/s/.*/        ;/}'
m common/kqueue.c '/^\t\tmap_delete(kqmap, kqfd);$/d'
m common/kqueue.c '/^\t\t__close_for_kqueue(kqfd);$/d'
m common/kqueue.c '/^        map_delete(kqmap, newfd);$/d'
m common/kqueue.c '/^        kqueue_delref(replaced);$/d'
m common/kqueue.c 's/if (kq != NULL \&\& kq != replaced)/if (kq != NULL)/'
m common/kqueue.c '/^    if (kqptr == private)$/s/.*/    if (kqptr == private \&\& fd < 0)/'
for f in read write user; do m linux/$f.c '/NULL) < 0)$/{n;s/.*dbg_perror("epoll_ctl(2)");/            return (-1);/}'; done
m linux/vnode.c '/EPOLL_CTL_DEL, ifd, NULL) < 0)$/{n;s/.*/        return (-1);/}'

m linux/read.c '/EPOLL_CTL_ADD, kn->kdata.kn_eventfd, &ev) < 0) {$/,/return (-1);/{/__close_for_kqueue(evfd);/d}'
m linux/read.c '/EPOLL_CTL_ADD, kn->kdata.kn_dupfd, &ev) < 0) {$/,/return (-1);/{/__close_for_kqueue/d}'
m linux/write.c '/EPOLL_CTL_ADD, kn->kdata.kn_dupfd, &ev) < 0) {$/,/return (-1);/{/__close_for_kqueue/d}'
m linux/fs.c '/EPOLL_CTL_ADD, kn->kdata.kn_dupfd, &ev) < 0) {$/,/return (-1);/{/__close_for_kqueue/d}'
m linux/fs.c '/NULL) < 0)$/{n;s/.*dbg_perror("epoll_ctl(2)");/            return (-1);/}'
m linux/proc.c '/if (!(kn->kev.fflags & NOTE_PASSINGFD))$/{n;s/.*/            ;/}'
m linux/proc.c 's/if (!(kn->kev.fflags \& NOTE_PASSINGFD))$/if (1)/'
echo "== forked child test"
for t in 67a9f7f:pt-parent a3e6c35:pt-mid 97b2316:pt-old 709d6d3:pt-int; do mkdir -p "$O/${t#*:}lk"; git -C "$L" archive "${t%%:*}" src | tar -x -C "$O/${t#*:}lk"; done
p() { h "$L/test/run-proc-track-host.sh" "$1" "$2"; }
p "$L" pt-head; grep '^FAIL line' "$O/h.txt"
for t in pt-parent pt-mid pt-old pt-int; do p "$O/${t}lk" $t; grep '^FAIL line' "$O/h.txt" | cut -c1-120; done
mp() { rm -rf "$O/mut"; mkdir -p "$O/mut"; cp -r "$L/src" "$O/mut/"; sed -i "$1" "$O/mut/src/linux/proc.c"
  cmp -s "$L/src/linux/proc.c" "$O/mut/src/linux/proc.c" && { echo "not applied: $1"; return; }
  p "$O/mut" "linux/proc.c $1"; }
mp '/^\tif (fd >= 0)$/{n;s/.*/\t\t;/}'
mp '/^\tkn->kev.fflags = kev->fflags;$/d'
mp '/no usable kqchan passed with reply");$/{n;s/.*/return -1;/}'
mp 's/if (!(src->kev.fflags \& NOTE_FORK) \&\& !(dst->fflags \& NOTE_TRACKERR))$/if (!(src->kev.fflags \& NOTE_FORK))/'
mp '/change.udata = src->kev.udata;$/d'
mp 's/if (!knote_lookup(filt, \&change)) {$/if (1) {/'
mp 's/reply.data \& NOTE_PDATAMASK/reply.data \& 0xffff/'
mp '/fd = -1; \/\/ the new knote/s/.*/;/'
mp 's/if (reply.header.number != dserver_kqchan_msgnum_notification)$/if (1)/'
mp '/proc_watch(kn, EPOLLIN | EPOLLOUT);$/d'
mp '/^    kn->data.events = events;$/d'
mp '/EPOLL_CTL_MOD, kn->kdata.kn_dupfd, &ev) < 0)$/s/.*/    if (ev.events == 0)/'
mp 's/if (src->data.events \& EPOLLOUT)$/if (0)/'
mp '/proc_watch(src, EPOLLIN);$/d'
mp '/rv = send(src->kdata.kn_dupfd/,/while/s/errno == EINTR/0/'
mp '/rv = recvmsg(/,/while/s/errno == EINTR/0/'
mp '/rv = send(kn->kdata.kn_dupfd/,/while/s/errno == EINTR/0/'
mp '/errno = EPIPE;$/s/.*/;/'

build() { # out, libkqueue tree, close.c, flags
  local o=$1 lk=$2 c=$3 x=$O/x-main f; shift 3; mkdir -p "$o/emu/darling" "$o/emu/os"; ln -sfn "$x/$I" "$o/emu/darling/emulation"; : > "$o/emu/os/tsd.h"
  local def="-DDARLING=1 -D__linux__=1 -D_GNU_SOURCE -DNDEBUG -DHAVE_SYS_EVENTFD_H=1 -DHAVE_SYS_TIMERFD_H=1 -Dkqueue=kqueue_impl -Dkevent=kevent_impl -Dkevent64=kevent64_impl"
  # the Darling build lets implicit declarations pass; platform.c relies on that
  local cf="-O1 -g -w -Wno-error=implicit-function-declaration -pthread -I$R/inc -I$lk/include -I$lk/src/common $def $*"
  for f in common/kqueue common/knote common/filter common/map common/kevent common/memorystatus linux/vnode linux/read linux/write; do gcc $cf -include "$R/pre.h" -c "$lk/src/$f.c" -o "$o/$(basename $f).o" || return 1; done
  gcc $cf -include "$R/pre.h" -include "$R/platform-pre.h" -c "$lk/src/linux/platform.c" -o "$o/platform.o" || return 1
  gcc $cf -include "$R/pre.h" -c "$R/shim.c" -o "$o/shim.o" || return 1
  for f in "$c" "$x/$B/unistd/dup.c" "$x/$B/unistd/dup2.c"; do gcc -std=gnu11 -O1 -g -w -D__arm64__ -I"$o/emu" "$@" -c "$f" -o "$o/sys_$(basename $f .c).o" || return 1; done
  gcc -O1 -g -w "$@" -c "$R/stubs.c" -o "$o/stubs.o"; }
link() { # out, program, extra
  local o=$1 n=$2 s=$3; shift 3; gcc -O1 -g -w -D_GNU_SOURCE -pthread -I"$R" -I"$R/inc" "$@" "$s" "$o"/*.o -Wl,--wrap=epoll_wait -o "$o/$n.bin"; }
A=-fsanitize=address,undefined
C414=$O/x-pr414/$B/unistd/close.c
for t in new:$L old:$O/oldlk prev:$O/prevlk; do n=${t%%:*} lk=${t#*:}
  for c in main:$O/x-main/$B/unistd/close.c 414:$C414; do v=$n-${c%%:*}; build "$O/$v" "$lk" "${c#*:}" $A || echo "BUILD FAILED $v"
    link "$O/$v" p3 "$H/p3.c" $A; link "$O/$v" probe "$H/probe.c" $A
    link "$O/$v" itest "$R/itest.c" $A "$R/wrapstub.c"; link "$O/$v" churn "$R/churn.c" $A "$R/wrapstub.c"; link "$O/$v" guest "$R/guest.c" $A "$R/wrapstub.c"; done; done
# the churn case alone on the trees which do not close a refused registration
for t in base before; do build "$O/$t-414" "$O/${t}lk" "$C414" $A && link "$O/$t-414" churn "$R/churn.c" $A "$R/wrapstub.c" || echo "BUILD FAILED $t-414"; done
build "$O/tsan" "$L" "$C414" -fsanitize=thread && link "$O/tsan" p3 "$H/p3.c" -fsanitize=thread && link "$O/tsan" probe "$H/probe.c" -fsanitize=thread || echo "BUILD FAILED tsan"
build "$O/tsanold" "$O/oldlk" "$C414" -fsanitize=thread && link "$O/tsanold" p3 "$H/p3.c" -fsanitize=thread || echo "BUILD FAILED tsanold"

r() { [ -x "$O/$1/$2.bin" ] || { echo "BUILD FAILED $1 $2"; return; }; timeout 120 "$O/$1/$2.bin" $3 $4 > "$O/out.txt" 2>&1; rc=$?; echo "[$1 $2 $3] rc=$rc $(grep -aE 'fds|kevent|waiter|files|poll|closed|lost|ERROR:|setup|SUMMARY|errors|write|original|child' "$O/out.txt" | head -2 | cut -c1-200 | tr '\n' ';')"; }
echo "== cases and probe (main close.c)"
for v in old-main prev-main new-main; do for c in close-dup2-waiter close-dup2-race first-dup-window nested-poll first-dup-race vnode-leak; do r $v p3 $c; done
  for c in paused pipe limit fork held prefork forkheld rawclose; do r $v probe $c; done; r $v probe threads 2000; done
echo "== with #414 close.c"
for c in close-dup2-waiter close-dup2-race first-dup-window nested-poll first-dup-race vnode-leak; do r new-414 p3 $c; done
for c in dup-close-releases original-close-releases dup2-over-kqueue churn fork; do r new-414 itest $c; r new-main itest $c; done
# these and the guest file test #414 itself, so they run with its close.c only
for c in dup-other-number-kept cycles blocked-waiters left reuse; do r new-414 itest $c; done
r new-414 guest ""
for c in held prefork forkheld rawclose paused pipe limit fork; do r new-414 probe $c; done
for v in new-414 new-main old-414 base-414 before-414; do n=0; : > "$O/ch.txt"; for i in $(seq 25); do timeout 30 "$O/$v/churn.bin" churn >> "$O/ch.txt" 2>&1 || n=$((n+1)); done; echo "[$v churn.c] failed $n of 25, most open at the end $(sed -n 's/^open at end //p' "$O/ch.txt" | sort -n | tail -1) $(grep -aE 'setup|ERROR:|SUMMARY' "$O/ch.txt" | sort | uniq -c | head -3 | cut -c1-200 | tr '\n' ';')"; done
for v in tsanold tsan; do TSAN_OPTIONS=exitcode=66 timeout 300 "$O/$v/p3.bin" first-dup-race > "$O/$v.txt" 2>&1; echo "[$v p3 first-dup-race] rc=$? $(grep -a 'kevent errors' $O/$v.txt) $(grep -a SUMMARY $O/$v.txt | sed 's/.*ThreadSanitizer: //' | sed "s|$D/||" | sort | uniq -c | head -4 | cut -c1-200 | tr '\n' ';')"; done
TSAN_OPTIONS=exitcode=66 timeout 300 "$O/tsan/probe.bin" threads 200 > "$O/t.txt" 2>&1; echo "[tsan probe threads] rc=$? $(grep -a 'errors in' $O/t.txt) reports=$(grep -ac SUMMARY $O/t.txt)"
for c in held prefork forkheld; do TSAN_OPTIONS=exitcode=66 timeout 300 "$O/tsan/probe.bin" $c > "$O/t.txt" 2>&1; echo "[tsan $c] rc=$? reports=$(grep -a SUMMARY $O/t.txt | sed 's/.*ThreadSanitizer: //' | sed "s|$D/||" | head -3 | cut -c1-200 | tr '\n' ';')"; done
echo "== mutations (whole library)"
w() { rm -rf "$O/mutlk" "$O/wm"; mkdir -p "$O/mutlk"; cp -r "$L/src" "$L/include" "$O/mutlk/"; sed -i "$2" "$O/mutlk/src/common/$1"
  cmp -s "$L/src/common/$1" "$O/mutlk/src/common/$1" && { echo "not applied: $2"; return; }
  build "$O/wm" "$O/mutlk" "$C414" $A && link "$O/wm" probe "$H/probe.c" $A || { echo "BUILD FAILED $2"; return; }
  echo "mutation $2"; shift 2; for c in "$@"; do r wm probe $c; done; }
w kqueue.c 's/map_insert(kqmap, number, kq)/map_insert(kqmap, kq->kq_id, kq)/' limit paused
w kqueue.c '/^    LIST_INSERT_HEAD(&kq_live_list, kq, kq_live);$/d' held forkheld prefork
w kqueue.c '/^\tLIST_REMOVE(kq, kq_live);$/d' held rawclose
w kqueue.c '/^        kqueue_delref(tmp);$/s/.*/        ;/' rawclose
w kqueue.c '/^void VISIBLE kqueue_prefork/,/^}/s/^        kqueue_lock(kq);$/        ;/' prefork
w kqueue.c '/^    map_foreach(kqmap, kqueue_atfork_number_cb, kq);$/d' fork
echo "== #414's own tests without its fix"
build "$O/oldx-close" "$L" "$O/x-oldx/$B/unistd/close.c" $A && link "$O/oldx-close" guest "$R/guest.c" $A "$R/wrapstub.c" && r oldx-close guest ""
for t in x-oldx x-pr414; do bash "$O/x-pr414/darling/tests/run-close-kqueue-host.sh" "$O/$t" > "$O/out.txt" 2>&1; echo "[host test on $t] rc=$? $(grep -aE 'FAIL|PASS|error|Assert' $O/out.txt | head -3 | cut -c1-200 | tr '\n' ';')"; done
echo "== merge with #46"; git -C "$L" fetch -q origin pull/46/head && { git -C "$L" merge-tree --write-tree HEAD FETCH_HEAD >/dev/null 2>&1; echo "#46 rc=$?"; }
echo "source after: $(sum) HEAD $(git -C "$L" rev-parse --short HEAD) dirty=$(git -C "$L" status --porcelain | wc -l)"
echo DONE
