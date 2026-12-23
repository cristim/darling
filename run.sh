#!/bin/bash
# exception_codes test of darlingserver fix/attach-stop-no-handler: with the fix, on the old sources, and with mutations
set -u
uname -m
git clone -q --filter=blob:none --branch fix/attach-stop-no-handler https://github.com/cristim/darlingserver.git ds && cd ds || exit 1
git log -1 --format=%H
fail=0
echo "##### with the fix"; bash tests/run-exception-codes.sh 2>&1 | tail -12; [ "${PIPESTATUS[0]}" = 0 ] || fail=1
echo "##### old sources, new test"
cp -r duct-tape new-duct-tape; git checkout -q HEAD~1 -- duct-tape
# the old functions have other parameters, which the test does not call directly
bash tests/run-exception-codes.sh >old.txt 2>&1 && { echo "PASSES without the fix"; fail=1; }; tail -12 old.txt
rm -rf duct-tape; cp -r new-duct-tape duct-tape
mutate() {
	perl -0pi -e "$2" "duct-tape/src/$1"
	cmp -s "duct-tape/src/$1" "new-duct-tape/src/$1" && { echo "did not apply: $2"; fail=1; }
	if bash tests/run-exception-codes.sh >m.txt 2>&1; then echo "SURVIVED: $2"; fail=1; else echo "caught: $2: $(grep -m1 -E 'FAIL|error' m.txt | cut -c1-110)"; fi
	cp "new-duct-tape/src/$1" "duct-tape/src/$1"
}
mutate thread.c 's/!taken && signal != SIGSTOP && signal/!taken && signal/'
mutate thread.c 's/signal != SIGSTOP && signal != SIGCONT\)/signal != SIGSTOP)/'
mutate thread.c 's/task, !taken && signal != SIGCONT\)/task, !taken)/'
mutate thread.c 's/task, !taken && signal != SIGCONT\)/task, false)/'
mutate thread.c 's/task, !taken && signal != SIGCONT\)/task, signal != SIGCONT)/'
mutate thread.c 's/if \(!taken && signal/if (signal/'
mutate task.c 's/if \(!enabled\) \{/if (false) {/'
mutate task.c 's/stopped = task->sigexc_stop_unreported/stopped = task->sigexc_stops > 0 && task->sigexc_stop_unreported/'
mutate task.c 's/if \(stopped\) \{\n\t\ttask->sigexc_stop_unreported = false;/if (stopped) {/'
exit $fail
