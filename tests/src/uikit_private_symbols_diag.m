// CFLAGS: -fobjc-arc -Isrc/frameworks/UIKit/include -F/System/iOSSupport/System/Library/Frameworks -framework Foundation -framework UIKit
/* +[UIImage _systemImageNamed:] and -[UIStatusBarManager setDebugMenuHandler:], which News calls, as they
 * behave on macOS 26.7.3. */
#import <UIKit/UIKit.h>
#include <stdio.h>
#include <stdlib.h>
#include <signal.h>
#include <pthread.h>
#include <unistd.h>
#include <dlfcn.h>
#include <sys/ucontext.h>
static void where(const char *what, unsigned long pc) { Dl_info i = {0}; dladdr((void *)pc, &i); printf("CRASH %s %#lx %s %s+%lu\n", what, pc, i.dli_fname ?: "?", i.dli_sname ?: "?", i.dli_saddr ? pc - (unsigned long)i.dli_saddr : 0); }
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <objc/runtime.h>
static unsigned long pixels; static size_t pixelsWide, pixelsHigh, pixelsRow;
static void region(const char *what, unsigned long a)
{
	mach_vm_address_t at = a; mach_vm_size_t size = 0; vm_region_basic_info_data_64_t info; mach_msg_type_number_t n = VM_REGION_BASIC_INFO_COUNT_64; mach_port_t name = 0;
	kern_return_t k = mach_vm_region(mach_task_self(), &at, &size, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&info, &n, &name);
	printf("CRASH region of %s %#lx: result %d start %#llx size %#llx protection %d max %d shared %d%s\n", what, a, k, at, size, info.protection, info.max_protection, info.shared, k == 0 && a >= at ? "" : " (address is in a hole)");
}
typedef BOOL (*Present)(id, SEL, const void *, size_t, size_t, size_t, CGRect, BOOL, id); static Present oldPresent;
static BOOL present(id self, SEL _cmd, const void *b, size_t w, size_t h, size_t row, CGRect d, BOOL o, id owner)
{
	pixels = (unsigned long)b; pixelsWide = w; pixelsHigh = h; pixelsRow = row;
	printf("STEP present %p %zux%zu row %zu page size %lu owner %s\n", b, w, h, row, (unsigned long)vm_page_size, object_getClassName(owner)); region("first pixel", pixels); region("last pixel", pixels + h * row - 1);
	volatile char sum = 0; for (size_t i = 0; i < h * row; i += 1024) sum += ((const char *)b)[i]; printf("STEP all pixels readable here\n");
	return oldPresent(self, _cmd, b, w, h, row, d, o, owner);
}
static void hookPresent(void)
{
	for (NSString *n in @[ @"CGSWindowX11", @"CGSWindow" ]) { Method m = class_getInstanceMethod(NSClassFromString(n), NSSelectorFromString(@"presentBackingBytes:width:height:bytesPerRow:damage:opaque:owner:")); printf("STEP %s %s\n", n.UTF8String, m ? "has presentBackingBytes" : "-"); if (m) { oldPresent = (Present)method_setImplementation(m, (IMP)present); return; } }
}
static void crashed(int sig, siginfo_t *info, void *context)
{
	ucontext_t *u = context;
	signal(SIGSEGV, SIG_DFL); signal(SIGBUS, SIG_DFL);
	printf("CRASH signal %d address %p main thread %d\n", sig, info->si_addr, pthread_main_np());
	region("fault", (unsigned long)info->si_addr); printf("CRASH offset from first pixel %ld of %zu\n", (long)((unsigned long)info->si_addr - pixels), pixelsHigh * pixelsRow);
#if __arm64__
	for (int i = 0; i < 8; i++) printf("CRASH x%d %#llx\n", i, u->uc_mcontext->__ss.__x[i]);
	unsigned long pc = u->uc_mcontext->__ss.__pc, lr = u->uc_mcontext->__ss.__lr, fp = u->uc_mcontext->__ss.__fp;
	where("lr", lr);
#else
	unsigned long pc = u->uc_mcontext->__ss.__rip, fp = u->uc_mcontext->__ss.__rbp;
#endif
	where("pc", pc);
	for (int i = 0; i < 40 && fp > 0x10000 && !(fp & 7); i++) { unsigned long *f = (unsigned long *)fp; where("frame", f[1]); if (f[0] <= fp) break; fp = f[0]; }
	_exit(9);
}
#include <pthread.h>

@interface UIImage (TestSPI)
+ (UIImage *)_systemImageNamed:(NSString *)name;
@end
@interface UIStatusBarManager (TestSPI)
@property (nonatomic, copy) void (^debugMenuHandler)(void);
@end

static int failures;
#define CHECK(condition) do { int ok = !!(condition); printf("%s %s\n", ok ? "PASS" : "FAIL", #condition); failures += !ok; } while (0)

@interface AppDelegate : UIResponder <UIApplicationDelegate>
@end
@implementation AppDelegate
- (void)check:(UIApplication *)application
{
	printf("STEP check\n");
	UIImage *symbol = [UIImage _systemImageNamed:@"star"];
	CHECK(symbol != nil && symbol.isSymbolImage);
	CHECK(CGSizeEqualToSize(symbol.size, [UIImage systemImageNamed:@"star"].size));
	CHECK([UIImage _systemImageNamed:@"news"].isSymbolImage && [UIImage systemImageNamed:@"news"] == nil);
	CHECK([UIImage _systemImageNamed:@"no.such.symbol.name"] == nil);
	CHECK([UIImage _systemImageNamed:@""] == nil && [UIImage _systemImageNamed:nil] == nil);

	UIWindowScene *scene = (UIWindowScene *)application.connectedScenes.anyObject;
	UIStatusBarManager *manager = scene.statusBarManager;
	CHECK(manager != nil && scene.statusBarManager == manager);
	CHECK(manager.debugMenuHandler == nil);
	__block int called = 0;
	manager.debugMenuHandler = ^{ called++; };
	CHECK(scene.statusBarManager.debugMenuHandler != nil && called == 0);
	manager.debugMenuHandler = nil;
	CHECK(manager.debugMenuHandler == nil);

	printf("%d failures\n", failures);
	fflush(stdout);
	exit(failures != 0);
}

- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options
{
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{ [self check:application]; });
	printf("STEP launched\n"); hookPresent();
	return YES;
}
@end

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	static char stack[1 << 16];
	stack_t alternative = { .ss_sp = stack, .ss_size = sizeof(stack) };
	sigaltstack(&alternative, NULL);
	struct sigaction action = { .sa_sigaction = crashed, .sa_flags = SA_SIGINFO | SA_ONSTACK };
	sigaction(SIGSEGV, &action, NULL); sigaction(SIGBUS, &action, NULL); sigaction(SIGILL, &action, NULL); sigaction(SIGTRAP, &action, NULL);
	@autoreleasepool {
		return UIApplicationMain(argc, argv, nil, @"AppDelegate");
	}
}
