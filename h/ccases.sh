# ccases.sh: cases of bin_cached; some must be refused (exit 20 no subgraph, 21 no value)
export ASAN_OPTIONS=detect_leaks=0; ulimit -c 0; cd $(dirname $0); n=0; bad=""
for c in $(./bin_cached); do n=$((n+1)); timeout 10 ./bin_cached $c >cc.$c 2>&1; r=$?
  case $c in invalid_owner|no_current|invalidated_by_equality_read|invalidated_while_making|owner_never_in_subgraph|offset_own_subgraph_gone) want=20;; reads_itself) want=21;; *) want=0;; esac
  [ $r = $want ] || bad="$bad $c($r)"; done
echo "cached $n cases, failing:${bad:- none}"
