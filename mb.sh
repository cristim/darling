sw_vers -productVersion
for t in wb rb; do clang -w -framework Foundation $t.m -o $t 2>/dev/null && ./$t; echo "$t exit $?"; done
cat > e.m <<'X'
#import <Foundation/Foundation.h>
int main(void) { @autoreleasepool { NSStringEncoding e[] = {NSUTF16StringEncoding, NSUTF32StringEncoding, NSUTF8StringEncoding};
for (int i = 0; i < 3; i++) printf("empty 0x%lx: %s\n", (unsigned long)e[i], [[[@"" dataUsingEncoding:e[i]] description] UTF8String]); } return 0; }
X
clang -w -framework Foundation e.m -o e 2>/dev/null && ./e
