sw_vers -productVersion; xcodebuild -version | head -1
git clone -q https://github.com/cristim/darling-stub-gen.git s && cd s && git checkout -q 850a1855a359f4b154b95a3bb113113b72df9f51 && git submodule -q update --init --recursive || exit 1
t() { xcodebuild test -project darling-stub-gen.xcodeproj -scheme darling-stub-gen-test -derivedDataPath ../dd CODE_SIGN_IDENTITY=- > ../$1.log 2>&1; echo "RESULT $1 $?"; grep -E "Test Case.*(passed|failed)|error:|Executed|TEST (FAILED|SUCC)" ../$1.log | cut -c1-260 | sort -u | head -40; }
git checkout -q HEAD~1 -- src; t before; git checkout -q HEAD -- src; t after
xcodebuild -project darling-stub-gen.xcodeproj -scheme darling-stub-gen -derivedDataPath ../dd CODE_SIGN_IDENTITY=- > ../b.log 2>&1; echo "build $?"
printf '#import <Foundation/Foundation.h>\n@interface A : NSObject\n@end\n@implementation A\n+ (id)x { return [NSArray array]; }\n@end\n' > a.m; clang -dynamiclib -framework Foundation a.m -o libA.dylib; p=$(find ../dd/Build/Products -type f -name darling-stub-gen | head -1); mkdir o; "$p" libA.dylib o; echo "run $?"; find o -name 'undefinied*' -exec cat {} +; echo "nm:"; nm -m libA.dylib | grep undefined
