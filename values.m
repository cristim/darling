// Prints numbers and yes/no only; of a text its length, never the text.
#import <AppKit/AppKit.h>
#import <objc/message.h>
#include <stdio.h>

static void print(const char *name, long long value) { printf("%s = %lld\n", name, value); fflush(stdout); }

static void accessory(void)
{
    NSSplitViewItemAccessoryViewController *item = [[NSSplitViewItemAccessoryViewController alloc] initWithNibName:nil bundle:nil];
    SEL get = NSSelectorFromString(@"_barBackgroundRequirement"), set = NSSelectorFromString(@"_setBarBackgroundRequirement:");
    BOOL both = [item respondsToSelector:get] && [item respondsToSelector:set];
    print("accessory has getter and setter", both);
    if (!both)
        return;
    NSUInteger (*read)(id, SEL) = (void *)objc_msgSend;
    void (*write)(id, SEL, NSUInteger) = (void *)objc_msgSend;
    print("requirement default", (long long)read(item, get));
    NSUInteger values[] = {500, 1, 0, 1000, NSUIntegerMax};
    for (int i = 0; i < 5; i++) {
        write(item, set, values[i]);
        printf("requirement set %llu reads", (unsigned long long)values[i]);
        print("", (long long)read(item, get));
    }
}

static void importItem(void)
{
    SEL make = NSSelectorFromString(@"standardImportFromDeviceMenuItem");
    print("NSMenuItem has the import item", [NSMenuItem respondsToSelector:make]);
    if (![NSMenuItem respondsToSelector:make])
        return;
    id (*call)(id, SEL) = (void *)objc_msgSend;
    NSMenuItem *item = call([NSMenuItem class], make), *second = call([NSMenuItem class], make);
    print("import item is an NSMenuItem", [item isMemberOfClass:[NSMenuItem class]]);
    print("import item same instance twice", item == second);
    print("import title length", (long long)item.title.length);
    print("import identifier is the public one", [item.identifier isEqualToString:NSMenuItemImportFromDeviceIdentifier]);
    print("import has action", item.action != NULL);
    print("import action is submenuAction:", item.action == @selector(submenuAction:));
    print("import has target", item.target != nil);
    print("import key equivalent length", (long long)item.keyEquivalent.length);
    print("import enabled", item.enabled);
    print("import hidden", item.hidden);
    print("import tag", item.tag);
    print("import has image", item.image != nil);
    print("import has submenu", item.submenu != nil);
    print("import submenu items", item.submenu ? item.submenu.numberOfItems : -1);
    print("import submenu title length", (long long)item.submenu.title.length);
    print("import submenu autoenables", item.submenu.autoenablesItems);
}

int main(void)
{
    @autoreleasepool {
        [NSApplication sharedApplication];
        void (*parts[])(void) = {accessory, importItem};
        for (int i = 0; i < 2; i++)
            @try {
                parts[i]();
            } @catch (NSException *exception) {
                print("raised in part", i);
            }
    }
    return 0;
}
