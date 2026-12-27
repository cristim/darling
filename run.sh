#!/bin/bash
cd "$(dirname "$0")" || exit 1; ulimit -c 0
P=src/private-frameworks; SDK=$(xcrun --show-sdk-path); map="-Xcc -fmodule-map-file=$PWD/$P/Home/swift/shims/module.modulemap"
for arch in x86_64 arm64; do
	O=$PWD/out-$arch; mkdir -p $O/mod
	sc() { xcrun swiftc -target $arch-apple-ios26.0-macabi -sdk $SDK -swift-version 5 -enable-library-evolution -parse-as-library -O -I $O/mod $map "$@"; }
	sc -module-name HomeDataModel -emit-module -emit-module-path $O/mod/HomeDataModel.swiftmodule $P/HomeUI/swift/HomeDataModel.swift || exit 1
	for m in HomeAccessoryControlUI HomeUI Home; do
		f=$P/$m/swift/$m.swift; mkdir -p $O/$m.framework
		extra=; if [ $m = HomeUI ]; then clang -c -w -target $arch-apple-ios26.0-macabi -isysroot $SDK stub.m -o $O/stub.o || exit 1; extra="-L $O -Xlinker $O/stub.o -Xlinker $O/HomeAccessoryControlUI.framework/HomeAccessoryControlUI -lobjc"; fi
		sc -module-name $m -emit-module -emit-module-path $O/mod/$m.swiftmodule -emit-library -o $O/$m.framework/$m $f $extra \
			-Xfrontend -disable-all-autolinking -Xfrontend -disable-force-load-symbols \
			-Xlinker -undefined -Xlinker dynamic_lookup -L $SDK/usr/lib/swift -L $SDK/System/iOSSupport/usr/lib/swift \
			-lswiftCore -lswiftFoundation -lswift_Concurrency -lswiftCoreFoundation -framework Foundation || exit 1
		xcrun nm -gU $O/$m.framework/$m | awk '{print $3}' | sed 's/^_//' | sort -u > $O/$m.exports
		sed 's/^_//' $m.wanted | sort -u > $O/$m.wanted
		echo "== $arch $m wanted $(wc -l < $O/$m.wanted) missing $(comm -23 $O/$m.wanted $O/$m.exports | wc -l)"
		comm -23 $O/$m.wanted $O/$m.exports
		echo "== $arch $m ObjC classes it needs:"; xcrun nm -u $O/$m.framework/$m | grep OBJC_CLASS | tr "\n" " "; echo
	done
done
x="-lobjc -target x86_64-apple-ios26.0-macabi -isysroot $SDK -iframework $SDK/System/iOSSupport/System/Library/Frameworks"
clang $x home_swift_names.c -o t || exit 1
echo "== apple"; ./t
# Ours: the classes that the frameworks link to come from the system
clang $x -x c - -o t2 -Dmain=test_main -c -o t.o < home_swift_names.c
cat > pre.c <<'C'
#include <dlfcn.h>
int test_main(int, char **);
int main(int argc, char **argv) {
	dlopen("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit", RTLD_NOW);
	dlopen("/System/Library/PrivateFrameworks/NetAppsUtilities.framework/NetAppsUtilities", RTLD_NOW);
	dlopen("/System/iOSSupport/System/Library/Frameworks/HomeKit.framework/HomeKit", RTLD_NOW);
	return test_main(argc, argv);
}
C
clang $x pre.c t.o -o ours || exit 1
echo "== ours"; ./ours $PWD/out-x86_64
echo "== empty directory"; mkdir -p none; ./ours $PWD/none
echo "== wrong name"; sed 's/{"HUDashboardContext"/{"HUWrongName"/' home_swift_names.c | clang $x -x c - -Dmain=test_main -c -o w.o && clang $x pre.c w.o -o wrong && ./wrong $PWD/out-x86_64
echo "== end"
