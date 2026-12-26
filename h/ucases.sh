# ucases.sh: directed cases of bin_uses
export ASAN_OPTIONS=detect_leaks=0; ulimit -c 0; cd $(dirname $0); n=0; bad=""
for c in $(./bin_uses); do n=$((n+1)); timeout 20 ./bin_uses $c >uc.$c 2>&1 || bad="$bad $c"; done
echo "uses $n cases, failing:${bad:- none}"
