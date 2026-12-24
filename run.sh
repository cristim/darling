sw_vers -productVersion
clang -Wall -framework CoreServices -o t t.c && ./t; echo "exit $?"
mkdir -p d && cd d && mkdir -p A.app/Contents/MacOS && printf "#!/bin/sh\necho ran > \"\${0%%/A.app/*}/ran\"\n" > A.app/Contents/MacOS/A && chmod 755 A.app/Contents/MacOS/A && printf "<plist version=\"1.0\"><dict><key>CFBundleExecutable</key><string>A</string><key>CFBundleIdentifier</key><string>org.darlinghq.test.a</string><key>CFBundlePackageType</key><string>APPL</string></dict></plist>" > A.app/Contents/Info.plist; open A.app; echo "open $?"; sleep 5; ls
