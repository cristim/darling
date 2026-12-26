sw_vers | sed -n 2p
clang -fobjc-arc -Wall mixed.m -framework Foundation -o mixed && ./mixed -AppleLanguages '(de, en)' && DELPROJ=1 ./mixed -AppleLanguages '(de, en)'; echo "RC $?"
