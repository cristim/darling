sw_vers -productVersion; uname -m
networksetup -listallhardwareports | grep -ciE "wi-fi|airport"
clang -w -fno-objc-arc -framework Foundation -framework CoreWLAN -o t t.m && ./t; echo "exit $?"
