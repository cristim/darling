#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>
#include <string.h>
#include <objc/message.h>
#include <objc/runtime.h>
#define M(R, ...) ((R(*)(id, SEL, ##__VA_ARGS__))objc_msgSend)
#define SELN(s) NSSelectorFromString(@s)
static id (*helper)(void);
static const char *cls(id o) { return o ? object_getClassName(o) : "nil"; }
@interface D : UIResponder <UIApplicationDelegate> @end
static void show(const char *when, id mine) {
    id app = M(id)(NSClassFromString(@"NSApplication"), SELN("sharedApplication")), nd = M(id)(app, SELN("delegate")), d = helper();
    printf("%s: helper %s; NSApp.delegate %s; same %d; is UIApplication.delegate %d\n", when, cls(d), cls(nd), d == nd, d == mine); }
@implementation D
- (BOOL)application:(UIApplication *)a willFinishLaunchingWithOptions:(NSDictionary *)o { show("will finish", self); return YES; }
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o { show("did finish", self);
    dispatch_async(dispatch_get_main_queue(), ^{ show("later", self); exit(0); }); return YES; }
@end
static void item(const char *n, id c) {
    printf("%s: %s title %s id %s footer %s enabled %d\n", n, cls(c), [[c valueForKey:@"title"] description].UTF8String ?: "nil", [[c valueForKey:@"identifier"] description].UTF8String ?: "nil", [[c valueForKey:@"footerText"] description].UTF8String ?: "nil", c ? M(BOOL)(c, SELN("enabled")) : -1); }
int main(int argc, char **argv) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/ShareSheet.framework/ShareSheet", RTLD_NOW); void *mh = dlopen("/System/Library/PrivateFrameworks/UIKitMacHelper.framework/UIKitMacHelper", RTLD_NOW);
    helper = dlsym(mh, "UINSSharedApplicationDelegate");
    if (!strcmp(argv[1], "app")) { alarm(25); return UIApplicationMain(1, argv, nil, @"D"); }
    Class C = NSClassFromString(@"_UIActivityItemCustomization"), G = NSClassFromString(@"_UIActivityItemCustomizationGroup");
    void (^h)(void) = ^{ printf("handler\n"); }; id (*action)(id, SEL, id, id, id, id) = (void *)objc_msgSend; SEL as = SELN("actionCustomizationWithTitle:identifier:footerText:handler:");
    if (!strcmp(argv[1], "make")) {
        id a = action(C, as, @"T", @"i", @"f", h); item("action", a);
        item("switch on", ((id(*)(id, SEL, id, id, id, BOOL, id))objc_msgSend)(C, SELN("switchCustomizationWithTitle:identifier:footerText:value:valueChangedHandler:"), @"T", @"i", @"f", YES, ^(BOOL b) {}));
        item("text", ((id(*)(id, SEL, id, id, id, id, id))objc_msgSend)(C, SELN("textFieldCustomizationWithText:placeholder:identifier:footerText:textChangedHandler:"), @"txt", @"ph", @"i", @"f", ^(NSString *s) {}));
        item("picker", ((id(*)(id, SEL, id, id, long, id, id))objc_msgSend)(C, SELN("pickerCustomizationWithIdentifier:options:selectedOptionIndex:footerText:valueChangedHandler:"), @"i", @[], 0L, @"f", ^(long i) {}));
        item("action nil footer", action(C, as, @"T", @"i", nil, h)); item("base", ((id(*)(id, SEL, id, id, id))objc_msgSend)([C alloc], SELN("_initWithTitle:identifier:footerText:"), @"T", @"i", @"f"));
        id s = objc_getClass(object_getClassName(a)); printf("action class super %s\n", class_getName(class_getSuperclass(s)));
    } else if (!strcmp(argv[1], "equal")) {
        id a = action(C, as, @"T", @"i", @"f", h), b = action(C, as, @"T", @"i", @"f", h);
        printf("same values %d other id %d other title %d other footer %d other handler %d hash %d\n", [a isEqual:b], [a isEqual:action(C, as, @"T", @"j", @"f", h)], [a isEqual:action(C, as, @"U", @"i", @"f", h)], [a isEqual:action(C, as, @"T", @"i", @"g", h)], [a isEqual:action(C, as, @"T", @"i", @"f", ^{})], [a hash] == [b hash]);
        M(void, BOOL)(b, SELN("setEnabled:"), NO); printf("other enabled %d; to string %d\n", [a isEqual:b], [a isEqual:@"x"]);
        id (*grp)(id, SEL, id, id, id) = (void *)objc_msgSend; SEL gs = SELN("_initGroupWithName:identifier:customizations:"); NSMutableArray *m = [@[a] mutableCopy];
        id g = grp([G alloc], gs, @"N", @"g", m), k = grp([G alloc], gs, @"N", @"g", @[a]); [m removeAllObjects];
        printf("group name %s id %s count %d same %d other name %d other id %d other items %d\n", [[g valueForKey:@"name"] UTF8String], [[g valueForKey:@"identifier"] UTF8String], (int)[[g valueForKey:@"customizations"] count], [g isEqual:k], [k isEqual:grp([G alloc], gs, @"O", @"g", @[a])], [k isEqual:grp([G alloc], gs, @"N", @"h", @[a])], [k isEqual:grp([G alloc], gs, @"N", @"g", @[])]);
    } else if (!strcmp(argv[1], "code")) {
        id a = action(C, as, @"T", @"i", @"f", h); M(void, BOOL)(a, SELN("setEnabled:"), NO); id g = ((id(*)(id, SEL, id, id, id))objc_msgSend)([G alloc], SELN("_initGroupWithName:identifier:customizations:"), @"N", @"g", @[a]); NSError *e = nil;
        NSData *d = [NSKeyedArchiver archivedDataWithRootObject:g requiringSecureCoding:YES error:&e]; printf("archived %d %s\n", (int)d.length, e.localizedDescription.UTF8String ?: "");
        id b = [NSKeyedUnarchiver unarchivedObjectOfClass:G fromData:d error:&e]; printf("back %s equal %d %s\n", cls(b), [g isEqual:b], e.localizedDescription.UTF8String ?: ""); item("item back", [[b valueForKey:@"customizations"] firstObject]);
    } else { id n = action(C, as, nil, nil, nil, nil); item("all nil", n); }
} }
