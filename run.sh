sw_vers | sed -n 2p
mkdir -p M.app/Contents/MacOS M.app/Contents/Resources/{en,de}.lproj
cat > M.app/Contents/Info.plist <<'X'
<?xml version="1.0" encoding="UTF-8"?><plist version="1.0"><dict><key>CFBundleIdentifier</key><string>org.example.m</string><key>CFBundleExecutable</key><string>mixed</string><key>CFBundlePackageType</key><string>APPL</string><key>CFBundleDevelopmentRegion</key><string>en</string><key>CFBundleLocalizations</key><array><string>en</string><string>de</string></array></dict></plist>
X
clang -fobjc-arc -Wall mixed.m -framework Foundation -o M.app/Contents/MacOS/mixed && M.app/Contents/MacOS/mixed -AppleLanguages '(de, en)' && DELPROJ=1 M.app/Contents/MacOS/mixed -AppleLanguages '(de, en)'; echo "RC $?"
