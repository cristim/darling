clang -w t.m -framework AppKit -o a && ./a; r=$?; echo "RC $r"; exit $r
