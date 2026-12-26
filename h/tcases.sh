# tcases.sh: the directed tree and search cases of bin_tree
export ASAN_OPTIONS=detect_leaks=0; ulimit -c 0; cd $(dirname $0); n=0; bad=""
for c in $(./bin_tree); do n=$((n+1)); timeout 30 ./bin_tree $c >tc.$c 2>&1 || bad="$bad $c"; done
echo "tree $n cases, failing:${bad:- none}"
