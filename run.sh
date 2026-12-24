sw_vers -productVersion; uname -m
clang -w test.c -o t1 && clang -w ours.c -o ours; echo "build $?"
sudo ./t1; echo "RESULT Apple's vmmap: exit $?"
sudo ./t1 ./ours; echo "RESULT ours: exit $?"
