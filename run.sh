clang -w t.m -framework AppKit -o a && ./a && clang -w w.m -framework AppKit -o w && ./w; r=$?; echo "RC $r"; exit $r
