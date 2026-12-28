// Which delegate methods a file named in the arguments reaches, and whether an alert shows. Own bundle, public API.
#import <AppKit/AppKit.h>
#import <objc/runtime.h>
static int presented, opened;
static BOOL countPresent(id s, SEL c, NSError *e) { presented++; return YES; }
static void (*realOpen)(id, SEL, NSURL *, BOOL, id);
static void countOpen(id s, SEL c, NSURL *u, BOOL d, id h) { opened++; realOpen(s, c, u, d, h); }
@interface Doc : NSDocument @end
@implementation Doc
- (BOOL) readFromURL: (NSURL *) u ofType: (NSString *) t error: (NSError **) e { printf("document reads, type given %d\n", t != nil); return YES; }
@end
@interface Controller : NSDocumentController @end
@implementation Controller
- (Class) documentClassForType: (NSString *) t { return [Doc class]; }
@end
@interface Plain : NSObject <NSApplicationDelegate> @end
@interface URLs : Plain @end
@implementation URLs
- (void) application: (NSApplication *) a openURLs: (NSArray *) u { printf("openURLs %d\n", (int) u.count); }
@end
@implementation Plain
- (void) applicationDidFinishLaunching: (NSNotification *) n {
    printf("documents %d ", (int) [[NSDocumentController sharedDocumentController] documents].count); printf("launched windows %d modal %d\n", (int) NSApp.windows.count, NSApp.modalWindow != nil);
    [NSTimer scheduledTimerWithTimeInterval: 2 repeats: NO block: ^(NSTimer *t) { printf("after 2 s: errors presented %d, controller opens %d\n", presented, opened); exit(0); }];
}
@end
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool {
    printf("types %d\n", (int) [[NSBundle mainBundle].infoDictionary[@"CFBundleDocumentTypes"] count]);
    [NSApplication sharedApplication]; if (getenv("OWN")) [[Controller alloc] init]; class_replaceMethod([NSDocumentController class], @selector(presentError:), (IMP) countPresent, "c@:@");
    realOpen = (void *) method_setImplementation(class_getInstanceMethod([NSDocumentController class], @selector(openDocumentWithContentsOfURL:display:completionHandler:)), (IMP) countOpen); NSApp.delegate = getenv("PLAIN") ? [Plain new] : [URLs new]; [NSApp setActivationPolicy: 0];
    NSTimer *t = [NSTimer timerWithTimeInterval: 5 repeats: NO block: ^(NSTimer *t) {
        printf("after 5 s: windows %d modal %d\n", (int) NSApp.windows.count, NSApp.modalWindow != nil);
        for (NSWindow *w in NSApp.windows) printf(" window %s visible %d\n", object_getClassName(w), w.visible); exit(0); }];
    [[NSRunLoop mainRunLoop] addTimer: t forMode: NSRunLoopCommonModes]; [NSApp run]; } }
