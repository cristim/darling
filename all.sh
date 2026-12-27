A=P.app/Contents; mkdir -p $A/MacOS
cat > $A/Info.plist <<'P'
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>org.example.probe</string><key>CFBundleExecutable</key><string>P</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleName</key><string>P</string></dict></plist>
P
clang -w -fobjc-arc -framework Cocoa -framework UserNotifications probe.m -o $A/MacOS/P && codesign -s - P.app; $A/MacOS/P 2>/dev/null; echo "rc $?"
