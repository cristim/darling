# Sourced by the test scripts: verdict bookkeeping and source mutation.
ulimit -c 0
q=$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)
rc=0
fail() { echo "UNEXPECTED: $*"; rc=1; }
# unique <in> <out> <old> <new>
unique() {
	python3 -I -c 'import sys; s=open(sys.argv[1]).read(); assert s.count(sys.argv[3])==1, "no unique match"; open(sys.argv[2],"w").write(s.replace(sys.argv[3],sys.argv[4]))' "$@"
}
head_is() {
	sha=$(git -C "$W" rev-parse HEAD)
	echo "tested $sha"
	[ "${sha#"$1"}" != "$sha" ] || fail "HEAD is not $1"
}
verdict() { echo "VERDICT: $([ $rc = 0 ] && echo PASS || echo FAIL) $sha"; exit $rc; }
