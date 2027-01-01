sw_vers -productVersion
clang -w -fno-objc-arc -framework Foundation p.m -o p >/dev/null 2>&1 || { echo "compile failed"; exit 1; }
./p 2>/dev/null || echo " exit=$?"
