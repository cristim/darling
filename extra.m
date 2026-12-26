// Public API and runtime only: a code signing requirement on a connection with a custom transport.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
@interface NSXPCConnection (S) - (id)_initWithCustomTransport:(id)t; @end
@interface L : NSObject @end
@implementation L
- (void)setTargetQueue:(id)q {} - (void)setErrorHandler:(id)h {} - (void)setMessageHandler:(id)h {} - (void)resume {} - (void)cancel { printf("extra: cancel\n"); } - (int)processIdentifier { return 1; } - (void)sendMessage:(id)m {}
- (NSMethodSignature *)methodSignatureForSelector:(SEL)s { printf("extra: unknown %s\n", sel_getName(s)); return [NSMethodSignature signatureWithObjCTypes:"v@:"]; } - (void)forwardInvocation:(NSInvocation *)i {}
@end
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool { for (int i = atoi(getenv("I")), n = 0; !n; n++) { NSXPCConnection *c = [[NSXPCConnection alloc] _initWithCustomTransport:i & 1 ? nil : [L new]]; NSString *r = i < 2 ? @"identifier \"org.example.x\"" : @"not ( valid"; printf("extra: %d made, setting %s\n", i, r.UTF8String); @try { [c setCodeSigningRequirement:r]; printf("extra: %d accepted\n", i); } @catch (NSException *e) { printf("extra: %d raised %s: %s\n", i, e.name.UTF8String, e.reason.UTF8String); } } } return 0; }
