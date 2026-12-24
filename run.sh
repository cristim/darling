sw_vers -productVersion; xcodebuild -version | head -1
echo start; date
exec 2>&1; git clone -q https://github.com/cristim/darling-stub-gen.git s && cd s && git checkout -q 850a1855a359f4b154b95a3bb113113b72df9f51 && git submodule -q update --init --recursive || { echo "clone failed $?"; exit 1; }
lim() { perl -e 'alarm shift; exec @ARGV' "$@"; }
t() { lim 400 xcodebuild build-for-testing -project darling-stub-gen.xcodeproj -scheme darling-stub-gen-test -derivedDataPath ../dd CODE_SIGN_IDENTITY=- MACOSX_DEPLOYMENT_TARGET=12.3 > ../$1.log 2>&1; echo "build $1 $?"; grep -E "error:" ../$1.log | cut -c1-260 | sort -u | head; tail -2 ../$1.log | cut -c1-200
  x=$(find "$(cd .. && pwd)/dd/Build/Products" -name '*.xctest' | head -1); echo "bundle $x"; DYLD_FRAMEWORK_PATH=$(dirname "$x") lim 120 "$(xcrun -f xctest)" "$x" > ../$1.t 2>&1; echo "RESULT $1 $?"; tail -15 ../$1.t; grep -E "Test Case.*(passed|failed)|error:|Executed" ../$1.t | cut -c1-260 | sort -u | head -40; }
git checkout -q HEAD~1 -- src; t before; git checkout -q HEAD -- src; t after
lim 400 xcodebuild -project darling-stub-gen.xcodeproj -scheme darling-stub-gen -derivedDataPath ../dd CODE_SIGN_IDENTITY=- MACOSX_DEPLOYMENT_TARGET=12.3 > ../b.log 2>&1; echo "build $?"
printf '#import <Foundation/Foundation.h>\n@interface A : NSObject\n@end\n@implementation A\n+ (id)x { return [NSArray array]; }\n@end\n' > a.m; clang -dynamiclib -framework Foundation a.m -o libA.dylib; p=$(find "$(cd .. && pwd)/dd/Build/Products" -type f -name darling-stub-gen | head -1); mkdir o; "$p" libA.dylib o; echo "run $?"; find o -name 'undefinied*' -exec cat {} +; echo "nm:"; nm -m libA.dylib | grep undefined
printf 'extern int nowhere(void);\nint f(void) { return nowhere(); }\n' > d.c; clang -dynamiclib -undefined dynamic_lookup d.c -o libD.dylib; mkdir o2; "$p" libD.dylib o2; echo "run $?"; find o2 -name 'undefinied*' -exec cat {} +; echo "nm:"; nm -m libD.dylib | grep undefined
