// Calls C functions of GeoServices whose names say what they take. Every case runs in its own process.
#include <objc/runtime.h>
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <sys/wait.h>
#include <unistd.h>
typedef struct { double a, b; } P2; typedef struct { double a, b, c; } P3; typedef struct { double a, b, c, d; } P4;
static void *lib;
#define F(ret, name, ...) ((ret (*)(__VA_ARGS__))dlsym(lib, name))
static void run(const char *what, void (^block)(void)) {
	fflush(stdout); pid_t p = fork();
	if (!p) { alarm(5); printf("%s = ", what); @autoreleasepool { block(); } puts(""); fflush(stdout); _exit(0); }
	int s = 0; waitpid(p, &s, 0); if (s) printf("%s CRASH %d\n", what, s);
}
static void obj(id o) { printf("%s <%s>", o ? [[o description] UTF8String] : "nil", o ? class_getName(object_getClass(o)) : "-"); }
#define R(...) run([NSString stringWithFormat:__VA_ARGS__].UTF8String, ^
int main(void) {
	setvbuf(stdout, NULL, _IOFBF, 1 << 16); lib = dlopen(getenv("LIB"), RTLD_NOW);
	printf("lib %d\n", lib != NULL); void (^say)(id) = ^(id o) { printf("%s ", o ? class_getName(object_getClass(o)) : "nil"); if (o) printf("%s", [[[o description] stringByReplacingOccurrencesOfString:NSHomeDirectory() withString:@"~"] UTF8String]); };
	R(@"FCBaseURLForSharedPrivateData()") { say(F(id, "FCBaseURLForSharedPrivateData", void)()); });
	R(@"FCURLForAccountActionQueue()") { say(F(id, "FCURLForAccountActionQueue", void)()); });
	R(@"FCURLForAppleInternalLibraryBundlesDirectory()") { say(F(id, "FCURLForAppleInternalLibraryBundlesDirectory", void)()); });
	R(@"FCURLForContainerizedUserAccountCachesDirectory()") { say(F(id, "FCURLForContainerizedUserAccountCachesDirectory", void)()); });
	R(@"FCURLForContainerizedUserAccountDocumentDirectory()") { say(F(id, "FCURLForContainerizedUserAccountDocumentDirectory", void)()); });
	R(@"FCURLForContainerizedUserAccountHomeDirectory()") { say(F(id, "FCURLForContainerizedUserAccountHomeDirectory", void)()); });
	R(@"FCURLForTodayDropbox()") { say(F(id, "FCURLForTodayDropbox", void)()); });
	R(@"FCURLForTodayPrivateDataTransactionQueue()") { say(F(id, "FCURLForTodayPrivateDataTransactionQueue", void)()); });
	R(@"FCBundle()") { say(F(id, "FCBundle", void)()); });
	R(@"NewsCoreUserDefaults()") { say(F(id, "NewsCoreUserDefaults", void)()); });
	R(@"NewsCoreSensitiveUserDefaults()") { say(F(id, "NewsCoreSensitiveUserDefaults", void)()); });
	static const char *vs[] = { "1.0", "10.2", "1.2.3", "11", "1.2.3.4", "0.9", "", "a", "10.10.10", "100.0.1", "1.100" };
	for (int i = 0; i < 11; i++) { NSString *v = [NSString stringWithUTF8String:vs[i]]; R(@"version(%s)", vs[i]) { printf("%ld", F(long, "FCIntegerRepresentationOfBundleShortVersionString", id)(v)); }); }
	for (long i = -2; i < 25; i++) R(@"destructive(%ld)", i) { printf("%d", F(BOOL, "FCAccountQueueIsDestructiveActionType", long)(i)); });
	Class S = [NSString class];
	R(@"dynamicCast(NSString,str)") { say(F(id, "FCDynamicCast", Class, id)(S, @"x")); }); R(@"dynamicCast(NSString,num)") { say(F(id, "FCDynamicCast", Class, id)(S, @1)); }); R(@"dynamicCast(NSString,nil)") { say(F(id, "FCDynamicCast", Class, id)(S, nil)); });
	R(@"checkedCast(NSString,str)") { say(F(id, "FCCheckedDynamicCast", Class, id)(S, @"x")); }); R(@"checkedCast(NSString,num)") { say(F(id, "FCCheckedDynamicCast", Class, id)(S, @1)); }); R(@"checkedCast(NSString,nil)") { say(F(id, "FCCheckedDynamicCast", Class, id)(S, nil)); });
	R(@"protocolCast(NSCopying,str)") { say(F(id, "FCProtocolCast", id, id)(@protocol(NSCopying), @"x")); }); R(@"protocolCast(NSCopying,obj)") { say(F(id, "FCProtocolCast", id, id)(@protocol(NSCopying), [NSObject new])); });
	static int ran; static dispatch_semaphore_t d; d = dispatch_semaphore_create(0);
	R(@"performIfNonNil(x,block)") { F(void, "FCPerformIfNonNil", id, id)(@"x", ^(id o) { ran++; printf("ran main=%d ", [NSThread isMainThread]); say(o); }); printf(" ran=%d", ran); });
	R(@"performIfNonNil(nil,block)") { F(void, "FCPerformIfNonNil", id, id)(nil, ^(id o) { ran++; }); printf("ran=%d", ran); });
	R(@"onMain from main") { F(void, "FCPerformBlockOnMainThread", id)(^{ ran++; }); printf("ran=%d", ran); });
	R(@"onMain from other") { __block int before = 9; dispatch_async(dispatch_get_global_queue(0, 0), ^{ F(void, "FCPerformBlockOnMainThread", id)(^{ usleep(50000); ran += [NSThread isMainThread] ? 1 : 100; }); before = ran; }); CFRunLoopRunInMode(kCFRunLoopDefaultMode, 0.5, false); printf("ran=%d at return=%d", ran, before); });
	static unsigned qs[] = { 0, 5, 9, 0x11, 0x15, 0x19, 0x21, 0xffffffff };
	for (int i = 0; i < 8; i++) { long q = (int)qs[i]; R(@"queueForQoS(%ld)", q) { dispatch_queue_t u = F(id, "FCDispatchQueueForQualityOfService", long)(q); printf("%s %s 0x%x global=%d", class_getName(object_getClass(u)), dispatch_queue_get_label(u), dispatch_queue_get_qos_class(u, NULL), u == dispatch_get_global_queue(q, 0)); });
		R(@"asyncWithQoS(%ld,block)", q) { F(void, "FCDispatchAsyncWithQualityOfService", long, id)(q, ^{ printf("0x%x %s ", qos_class_self(), dispatch_queue_get_label(NULL)); dispatch_semaphore_signal(d); }); printf("timeout=%d", dispatch_semaphore_wait(d, dispatch_time(0, 1000000000)) != 0); }); }
	static dispatch_queue_t u; u = dispatch_queue_create("u", 0);
	R(@"asyncPropagation(q,block)") { F(void, "FCDispatchAsyncWithQoSPropagation", id, id)(u, ^{ printf("0x%x %s ", qos_class_self(), dispatch_queue_get_label(NULL)); dispatch_semaphore_signal(d); }); printf("timeout=%d", dispatch_semaphore_wait(d, dispatch_time(0, 1000000000)) != 0); });
	R(@"groupIsEmpty") { dispatch_group_t g = dispatch_group_create(); int a = F(BOOL, "FCDispatchGroupIsEmpty", id)(g); dispatch_group_enter(g); int c = F(BOOL, "FCDispatchGroupIsEmpty", id)(g); dispatch_group_leave(g); printf("%d %d %d", a, c, F(BOOL, "FCDispatchGroupIsEmpty", id)(g)); });
	for (int i = 0; i < 4; i++) R(@"FCRandom() %d", i) { printf("int=%ld", F(long, "FCRandom", void)()); });
	for (int i = 0; i < 3; i++) R(@"FCRandom() double %d", i) { printf("%g", F(double, "FCRandom", void)()); });
	for (int i = 0; i < 3; i++) R(@"FCThumbnailMinimumSize double %d", i) { printf("%g", F(double, "FCPersonalizationBaselineClicksMultiplerForTagID", id)(@"x")); });
	puts("all done"); return 0;
}
