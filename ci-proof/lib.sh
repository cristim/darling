# Shared by the run.sh of each job: tool checks, checkouts at exact commits, one result line per test.
set -u
ci=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
work=${RUNNER_TEMP:?}/work
logs=$work/logs
mkdir -p "$work" "$logs"
status=0

need() {
	local t
	for t in "$@"; do command -v "$t" > /dev/null || { echo "MISSING TOOL $t"; exit 1; }; done
}

# repo <owner> <name>: full clone in $work/repo/<name>
repo() { git clone -q --no-checkout "https://github.com/$1/$2.git" "$work/repo/$2" || exit 1; }

# tree <name> <sha> <directory>: a clean checkout of exactly that commit
tree() {
	git -C "$work/repo/$1" worktree add -q --detach "$work/$3" "$2" || exit 1
	[ "$(git -C "$work/$3" rev-parse HEAD)" = "$2" ] || exit 1
	echo "checked out $1 $2"
}

# job <name> <command...>: output to the job's log, and OUT set to its own directory
job() {
	local name=$1 rc
	shift
	mkdir -p "$work/out/$name"
	echo "===== $name"
	OUT=$work/out/$name "$@" 2>&1 | tee "$logs/$name.log"
	rc=${PIPESTATUS[0]}
	result "$name" "$rc"
}

result() {
	echo "JOB $1: exit $2" | tee -a "$logs/results.log"
	[ "$2" = 0 ] || status=1
}

versions() {
	uname -srm
	local t
	for t in gcc g++ clang cmake python3; do command -v "$t" > /dev/null && "$t" --version | head -1; done
}
