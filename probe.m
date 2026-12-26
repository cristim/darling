// Public runtime API only: how NSXPCConnection drives a caller-supplied transport.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <xpc/xpc.h>
extern const char *_protocol_getMethodTypeEncoding(Protocol *, SEL, BOOL, BOOL);
@protocol Svc - (void)oneWay:(NSString *)s; - (void)ask:(NSString *)s reply:(void (^)(NSString *))r; @end
@interface Obj : NSObject <Svc> @end
@implementation Obj - (void)oneWay:(NSString *)s { printf("    EXPORTED oneWay %s current %d\n", s.UTF8String, [NSXPCConnection currentConnection] != nil); } - (void)ask:(NSString *)s reply:(void (^)(NSString *))r { printf("    EXPORTED ask %s\n", s.UTF8String); r([s stringByAppendingString:@"!"]); } @end
static void show(const char *n, id m) { char *d = m ? xpc_copy_description((xpc_object_t)m) : strdup("nil"); printf("    %s class %s: %s\n", n, m ? object_getClassName(m) : "nil", d); free(d); }
@interface T : NSObject { @public dispatch_queue_t q; void (^onMessage)(id, id); int second; void (^onError)(id); __weak T *peer; const char *name; BOOL noReply; int bad; } @end
#define LOG(...) do { printf("  [%s] ", name); printf(__VA_ARGS__); printf("\n"); } while (0)
@implementation T
- (audit_token_t)auditToken { LOG("auditToken"); audit_token_t t = {{1, 2, 3, 4, 5, 6, 7, 8}}; return t; }
- (void)resume { LOG("resume"); } - (void)activate { LOG("activate"); } - (void)cancel { LOG("cancel"); } - (void)suspend { LOG("suspend"); }
- (int)processIdentifier { LOG("processIdentifier"); return 4242; } - (int)auditSessionIdentifier { LOG("auditSessionIdentifier"); return 77; }
- (unsigned)effectiveGroupIdentifier { LOG("egid"); return 88; } - (unsigned)effectiveUserIdentifier { LOG("euid"); return 99; }
- (void)setTargetQueue:(dispatch_queue_t)x { LOG("setTargetQueue: %s", x ? dispatch_queue_get_label(x) : "NULL"); q = x; }
- (void)setErrorHandler:(void (^)(id))h { LOG("setErrorHandler: %d", h != nil); onError = [h copy]; } - (void)setMessageHandler:(void (^)(id, id))h { LOG("setMessageHandler: %d", h != nil); onMessage = [h copy]; }
- (void)sendBarrierBlock:(void (^)(void))b { LOG("sendBarrierBlock:"); b(); }
- (void)sendMessage:(id)m { LOG("sendMessage:"); show("message", m); T *p = peer; if (p) dispatch_async(p->q ?: dispatch_get_main_queue(), ^{ p->onMessage(m, nil); }); }
- (void)sendNotification:(id)m { LOG("sendNotification:"); show("notification", m); T *p = peer; if (p) dispatch_async(p->q ?: dispatch_get_main_queue(), ^{ p->onMessage(m, nil); }); }
static id fake(id m) { xpc_object_t r = xpc_dictionary_create(NULL, NULL, 0); return (id)r; }
- (void)sendMessageWithReply:(id)m onQueue:(dispatch_queue_t)rq replyHandler:(void (^)(id))h { LOG("sendMessageWithReply:onQueue: %s", rq ? dispatch_queue_get_label(rq) : "NULL"); show("message", m); if (second) { T *o = peer; int w = second; dispatch_async(o->q, ^{ printf("    deliver with second = %s\n", w == 1 ? "nil" : w == 2 ? "an empty dictionary" : "the message"); o->onMessage(m, w == 1 ? nil : w == 2 ? (id)xpc_dictionary_create(NULL, NULL, 0) : m); }); return; } if (noReply) return; h = [h copy]; id r = bad == 1 ? (id)XPC_ERROR_CONNECTION_INVALID : bad == 2 ? (id)XPC_ERROR_CONNECTION_INTERRUPTED : bad == 3 ? [NSError errorWithDomain:@"Mine" code:7 userInfo:nil] : fake(m); dispatch_async(rq ?: q, ^{ h(r); }); }
- (id)sendMessageWithReplySync:(id)m { LOG("sendMessageWithReplySync:"); show("message", m); return bad == 1 ? (id)XPC_ERROR_CONNECTION_INVALID : bad == 3 ? (id)[NSError errorWithDomain:@"Mine" code:7 userInfo:nil] : fake(m); }
- (BOOL)respondsToSelector:(SEL)s { BOOL r = [super respondsToSelector:s]; LOG("respondsToSelector: %s %d", sel_getName(s), r); return r; }
- (id)forwardingTargetForSelector:(SEL)s { LOG("UNKNOWN %s", sel_getName(s)); return nil; }
- (void)dealloc { printf("  [%s] dealloc\n", name); }
@end
static NSXPCConnection *make(T *t) { return ((id (*)(id, SEL, id))objc_msgSend)([NSXPCConnection alloc], sel_registerName("_initWithCustomTransport:"), t); }
static void spin(void) { [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.4]]; }
#define STEP(s, ...) do { printf("STEP %s\n", s); @try { __VA_ARGS__; } @catch (NSException *e) { printf("  raised %s: %s\n", e.name.UTF8String, e.reason.UTF8String); } spin(); } while (0)
static void arm(NSXPCConnection *c, const char *n) { c.invalidationHandler = ^{ printf("    HANDLER %s invalidated\n", n); }; c.interruptionHandler = ^{ printf("    HANDLER %s interrupted\n", n); }; }
static T *tr(const char *n) { T *t = [T new]; t->name = n; return t; }
int main(void) { setvbuf(stdout, 0, _IONBF, 0); @autoreleasepool {
	if (getenv("OWN")) { // who keeps whom alive
		for (int inv = 0; inv < 3; inv++) { T *t = tr("own"); __weak NSXPCConnection *w; __weak T *wt = t; printf("OWN case %d (%s)\n", inv, inv == 0 ? "just released" : inv == 1 ? "invalidate, then released" : "invalid error, then released");
			@autoreleasepool { NSXPCConnection *c = make(t); w = c; arm(c, "own"); [c resume]; if (inv == 1) [c invalidate]; if (inv == 2) t->onError((id)XPC_ERROR_CONNECTION_INVALID); c = nil; } spin(); printf("  connection alive %d, message handler kept %d, error handler kept %d\n", w != nil, t->onMessage != nil, t->onError != nil);
			if (!w && inv == 0) { t->onError((id)XPC_ERROR_CONNECTION_INTERRUPTED); printf("  error after the connection is gone: survived\n"); }
			t->onMessage = nil; t->onError = nil; spin(); printf("  handlers cleared: connection alive %d\n", w != nil); t = nil; spin(); printf("  transport alive %d\n", wt != nil); }
		NSXPCConnection *c = make(nil); c.exportedObject = nil; STEP("nil transport resume", [c resume]); STEP("nil transport pid", printf("  %d\n", c.processIdentifier)); STEP("nil transport invalidate", [c invalidate]); return 0; }
	Protocol *p = objc_getProtocol("_NSXPCTransport"); unsigned k; struct objc_method_description *d = protocol_copyMethodDescriptionList(p, YES, YES, &k); for (unsigned i = 0; i < k; i++) printf("TYPE %s %s\n", sel_getName(d[i].name), _protocol_getMethodTypeEncoding(p, d[i].name, YES, YES) ?: "?");
	T *a = tr("a"), *b = tr("b"); a->peer = b; b->peer = a; __block NSXPCConnection *ca, *cb;
	STEP("init", ca = make(a); cb = make(b)); 
	STEP("description", printf("  %s\n", ca.description.UTF8String)); STEP("serviceName", printf("  %s\n", ca.serviceName.UTF8String)); STEP("endpoint", printf("  %s\n", ca.endpoint.description.UTF8String)); STEP("_xpcConnection", ((id (*)(id, SEL))objc_msgSend)(ca, sel_registerName("_xpcConnection"))); STEP("entitlement", printf("  %s\n", [((id (*)(id, SEL, id))objc_msgSend)(ca, sel_registerName("valueForEntitlement:"), @"x") description].UTF8String)); STEP("auditToken", ((audit_token_t (*)(id, SEL))objc_msgSend_stret)(ca, sel_registerName("auditToken")));
	arm(ca, "a"); arm(cb, "b"); ca.remoteObjectInterface = [NSXPCInterface interfaceWithProtocol:@protocol(Svc)]; cb.exportedInterface = [NSXPCInterface interfaceWithProtocol:@protocol(Svc)]; cb.exportedObject = [Obj new];
	STEP("queue", ((void (*)(id, SEL, id))objc_msgSend)(ca, sel_registerName("_setQueue:"), dispatch_queue_create("mine", NULL)));
	STEP("resume", [ca resume]; [cb resume]); STEP("suspend+resume", [ca suspend]; [ca resume]); STEP("activate", [ca activate]);
	STEP("ids", printf("  pid %d asid %d euid %u egid %u\n", ca.processIdentifier, ca.auditSessionIdentifier, ca.effectiveUserIdentifier, ca.effectiveGroupIdentifier));
	STEP("one way", [[ca remoteObjectProxyWithErrorHandler:^(NSError *e) { printf("    ERROR %s\n", e.description.UTF8String); }] oneWay:@"hi"]);
	STEP("ask, empty reply", [[ca remoteObjectProxyWithErrorHandler:^(NSError *e) { printf("    ERROR %s\n", e.description.UTF8String); }] ask:@"q" reply:^(NSString *r) { printf("    REPLY %s\n", r.UTF8String); }]);
	for (int i = 1; i <= 2; i++) { a->bad = i; printf("bad %d\n", i); STEP("ask, bad reply", [[ca remoteObjectProxyWithErrorHandler:^(NSError *e) { printf("    ERROR %s\n", e.description.UTF8String); }] ask:@"q" reply:^(NSString *r) { printf("    REPLY %s\n", r.UTF8String); }]); }
	for (int i = 0; i <= 1; i++) { a->bad = i; printf("bad %d\n", i); STEP("sync ask", [[ca synchronousRemoteObjectProxyWithErrorHandler:^(NSError *e) { printf("    ERROR %s\n", e.description.UTF8String); }] ask:@"q" reply:^(NSString *r) { printf("    REPLY %s\n", r.UTF8String); }]); } a->bad = 0;
	for (int i = atoi(getenv("W")), j = 0; i && !j; j++) { a->second = i; STEP("ask, delivered to b", [[ca remoteObjectProxyWithErrorHandler:^(NSError *e) { printf("    ERROR %s\n", e.description.UTF8String); }] ask:@"q" reply:^(NSString *r) { printf("    REPLY %s\n", r.UTF8String); }]); } a->second = 0;
	STEP("barrier", [ca scheduleSendBarrierBlock:^{ printf("    BARRIER\n"); }]);
	a->noReply = YES; STEP("ask, never answered", [[ca remoteObjectProxyWithErrorHandler:^(NSError *e) { printf("    ERROR %s\n", e.description.UTF8String); }] ask:@"q" reply:^(NSString *r) { printf("    REPLY %s\n", r.UTF8String); }]);
	STEP("error interrupted", dispatch_async(a->q ?: dispatch_get_main_queue(), ^{ a->onError((id)XPC_ERROR_CONNECTION_INTERRUPTED); })); STEP("invalidate", [ca invalidate]); STEP("error invalid after invalidate", dispatch_async(a->q ?: dispatch_get_main_queue(), ^{ a->onError((id)XPC_ERROR_CONNECTION_INVALID); }));
	STEP("send after invalidate", [[ca remoteObjectProxyWithErrorHandler:^(NSError *e) { printf("    ERROR %s\n", e.description.UTF8String); }] oneWay:@"late"]);
	STEP("b: error invalid", dispatch_async(b->q ?: dispatch_get_main_queue(), ^{ b->onError((id)XPC_ERROR_CONNECTION_INVALID); }));
	STEP("release", ca = nil; cb = nil; a->onMessage = nil; a->onError = nil; b->onMessage = nil; b->onError = nil; a = nil; b = nil);
	T *n = tr("nserror"); NSXPCConnection *cn = make(n); arm(cn, "n"); [cn resume]; STEP("interrupted", n->onError((id)XPC_ERROR_CONNECTION_INTERRUPTED)); STEP("invalid", n->onError((id)XPC_ERROR_CONNECTION_INVALID)); STEP("invalid again", n->onError((id)XPC_ERROR_CONNECTION_INVALID));
} return 0; }
