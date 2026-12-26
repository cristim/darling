clang -fobjc-arc -Wno-everything loctable.m -framework Foundation -o loctable && ./loctable 2>&1; echo "RC $?"
