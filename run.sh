sw_vers -productVersion; uname -m
for t in socket-semantics write-eof; do
  clang -w -o $t $t.c 2> /dev/null; echo "build $t $?"
  ./$t > $t.log 2>&1 < /dev/null & p=$!
  n=0; while kill -0 $p 2> /dev/null && [ $n -lt 60 ]; do sleep 1; n=$((n + 1)); done
  if kill -0 $p 2> /dev/null; then sample $p 1 -file $t.sample > /dev/null 2>&1; pkill -9 -x $t; echo "$t: stopped after 60 s"; grep -A25 'Call graph' $t.sample | cut -c1-150; else wait $p; echo "exit $t $?"; fi
  cat $t.log
done
clang -w -o peereid peereid.c && ./peereid
