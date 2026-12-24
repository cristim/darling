sw_vers -productVersion; uname -m
for t in socket-semantics write-eof; do clang -w -o $t $t.c 2> /dev/null; echo "build $t $?"; perl -e 'alarm 100; exec @ARGV' ./$t 2>&1; echo "exit $t $?"; done
