# cases.sh BIN...: run each directed case on its own, print the failing ones
export ASAN_OPTIONS=detect_leaks=0; ulimit -c 0; cd $(dirname $0)
for b in "$@"; do n=0; bad=""; for c in $(./bin_$b); do n=$((n+1)); timeout 10 ./bin_$b $c >/dev/null 2>&1 || bad="$bad $c"; done; echo "$b $n cases, failing:${bad:- none}"; done
