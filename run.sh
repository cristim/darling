sw_vers -productVersion; uname -m
clang -w -o t t.c && ./t; echo "exit $?"
clang -w -arch x86_64 -o tx t.c && ./tx a bb ccc; echo "exit $?"
