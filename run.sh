sw_vers -productVersion; uname -m
clang -w -o facts facts.c 2> /dev/null; echo "build $?"; perl -e 'alarm 200; exec @ARGV' ./facts 2>&1; echo "exit $?"
