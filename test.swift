/* Names that Mac Catalyst applications use from ShareSheet, UIKit, AXRuntime and UIKitMacHelper without a
 * public header. The expectations are what macOS 26 does; there the test must run from an application bundle. */
#import <UIKit/UIKit.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>

@interface NSObject (Names)
+ (UIColor *)_catalystAccentColor;
+ (id)actionCustomizationWithTitle:(NSString *)t identifier:(NSString *)i footerText:(NSString *)f handler:(void (^)(void))h;
+ (id)switchCustomizationWithTitle:(NSString *)t identifier:(NSString *)i footerText:(NSString *)f value:(BOOL)v valueChangedHandler:(void (^)(BOOL))h;
+ (id)textFieldCustomizationWithText:(NSString *)t placeholder:(NSString *)p identifier:(NSString *)i footerText:(NSString *)f textChangedHandler:(void (^)(NSString *))h;
+ (id)pickerCustomizationWithIdentifier:(NSString *)i options:(NSArray *)o selectedOptionIndex:(NSInteger)n footerText:(NSString *)f valueChangedHandler:(void (^)(NSInteger))h;
- (id)_initGroupWithName:(NSString *)n identifier:(NSString *)i customizations:(NSArray *)c;
- (void)setEnabled:(BOOL)enabled;
- (BOOL)enabled;
@end

static int failures;

static void expect(BOOL ok, const char *what)
{
	if (!ok) {
		fprintf(stderr, "FAIL: %s\n", what);
		failures++;
	}
}

static void *load(const char *path)
{
	void *image = dlopen(path, RTLD_NOW);
	expect(image != NULL, path);
	return image;
}

static void expectString(void *image, const char *name, NSString *value)
{
	CFStringRef const *s = image ? dlsym(image, name) : NULL;
	expect(s != NULL && [(__bridge NSString *)*s isEqualToString:value], name);
}

static BOOL has(id c, NSString *title, NSString *footer)
{
	NSString *t = [c valueForKey:@"title"], *f = [c valueForKey:@"footerText"];
	return c != nil && (t == title || [t isEqualToString:title]) && (f == footer || [f isEqualToString:footer]) &&
	       [[c valueForKey:@"identifier"] isEqualToString:@"i"] && [c enabled];
}

static void testCustomizations(void)
{
	Class item = NSClassFromString(@"_UIActivityItemCustomization");
	Class group = NSClassFromString(@"_UIActivityItemCustomizationGroup");
	id a = [item actionCustomizationWithTitle:@"T" identifier:@"i" footerText:@"f" handler:^{}];
	expect(has(a, @"T", @"f"), "action");
	expect(has([item actionCustomizationWithTitle:@"T" identifier:@"i" footerText:nil handler:^{}], @"T", nil), "no footer");
	expect(has([item switchCustomizationWithTitle:@"T" identifier:@"i" footerText:@"f" value:YES valueChangedHandler:^(BOOL v) {}], @"T", @"f"), "switch");
	expect(has([item textFieldCustomizationWithText:@"text" placeholder:@"p" identifier:@"i" footerText:@"f" textChangedHandler:^(NSString *s) {}], @"text", @"f"), "text field");
	expect(has([item pickerCustomizationWithIdentifier:@"i" options:@[] selectedOptionIndex:0 footerText:@"f" valueChangedHandler:^(NSInteger n) {}], nil, @"f"), "picker");

	id b = [item actionCustomizationWithTitle:@"T" identifier:@"i" footerText:@"f" handler:nil];
	expect([a isEqual:b], "same values are equal whatever the handler");
	expect(![a isEqual:[item actionCustomizationWithTitle:@"U" identifier:@"i" footerText:@"f" handler:nil]], "other title");
	expect(![a isEqual:[item actionCustomizationWithTitle:@"T" identifier:@"j" footerText:@"f" handler:nil]], "other identifier");
	expect(![a isEqual:[item actionCustomizationWithTitle:@"T" identifier:@"i" footerText:@"g" handler:nil]], "other footer");
	expect(![a isEqual:@"T"], "not equal to a string");
	[b setEnabled:NO];
	expect(![a isEqual:b], "other enabled");

	NSMutableArray *items = [NSMutableArray arrayWithObject:b];
	id g = [[group alloc] _initGroupWithName:@"N" identifier:@"g" customizations:items];
	[items removeAllObjects];
	expect([[g valueForKey:@"customizations"] count] == 1, "the group copies its items");
	expect([g isEqual:[[group alloc] _initGroupWithName:@"N" identifier:@"g" customizations:@[b]]], "equal groups");
	expect(![g isEqual:[[group alloc] _initGroupWithName:@"O" identifier:@"g" customizations:@[b]]], "other group name");
	expect(![g isEqual:[[group alloc] _initGroupWithName:@"N" identifier:@"h" customizations:@[b]]], "other group identifier");
	expect(![g isEqual:[[group alloc] _initGroupWithName:@"N" identifier:@"g" customizations:@[]]], "other group items");

	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:g requiringSecureCoding:YES error:NULL];
	id back = data ? [NSKeyedUnarchiver unarchivedObjectOfClass:group fromData:data error:NULL] : nil;
	expect(back != nil && [g isEqual:back] && ![[[back valueForKey:@"customizations"] firstObject] enabled], "archived group");
}

static void testAccentColor(void)
{
	for (NSNumber *style in @[@(UIUserInterfaceStyleLight), @(UIUserInterfaceStyleDark)]) {
		UITraitCollection *traits = [UITraitCollection traitCollectionWithUserInterfaceStyle:[style integerValue]];
		expect([[[UIColor _catalystAccentColor] resolvedColorWithTraitCollection:traits]
		               isEqual:[[UIColor tintColor] resolvedColorWithTraitCollection:traits]], "accent color");
	}
}

@interface NamesDelegate : UIResponder <UIApplicationDelegate>
@end

@implementation NamesDelegate
- (BOOL)application:(UIApplication *)application didFinishLaunchingWithOptions:(NSDictionary *)options
{
	void *helper = load("/System/Library/PrivateFrameworks/UIKitMacHelper.framework/UIKitMacHelper");
	id (*shared)(void) = helper ? dlsym(helper, "UINSSharedApplicationDelegate") : NULL;
	id app = [NSClassFromString(@"NSApplication") valueForKey:@"sharedApplication"];
	expect(shared != NULL && shared() != nil && shared() == [app valueForKey:@"delegate"] && shared() != self,
	       "UINSSharedApplicationDelegate is AppKit's delegate");
	testAccentColor();
	if (failures == 0)
		puts("PASS");
	exit(failures != 0);
}
@end

int main(int argc, char **argv)
{
	@autoreleasepool {
		void *uikit = load("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit");
		void *ax = load("/System/Library/PrivateFrameworks/AXRuntime.framework/AXRuntime");
		expectString(uikit, "UIActivityTypeCloudSharing", @"com.apple.UIKit.activity.CloudSharing");
		expectString(uikit, "UIActivityTypeCreateReminder", @"com.apple.reminders.sharingextension");
		expectString(uikit, "UIActivityTypeSaveToFiles", @"com.apple.DocumentManagerUICore.SaveToFiles");
		expectString(uikit, "UIActivityTypeSaveToNotes", @"com.apple.mobilenotes.SharingExtension");
		expectString(uikit, "UIActivityTypeUserDefaults", @"com.apple.UIKit.activity.UserDefaults");
		expectString(uikit, "UIFlowLayoutCommonRowHorizontalAlignmentKey", @"UIFlowLayoutCommonRowHorizontalAlignmentKey");
		expectString(uikit, "UIFlowLayoutLastRowHorizontalAlignmentKey", @"UIFlowLayoutLastRowHorizontalAlignmentKey");
		expectString(uikit, "UIFlowLayoutRowVerticalAlignmentKey", @"UIFlowLayoutRowVerticalAlignmentKey");
		expectString(ax, "UIAccessibilityTokenAnnouncementPriority", @"UIAccessibilityTokenAnnouncementPriority");
		expectString(ax, "UIAccessibilityTokenLowPitch", @"UIAccessibilityTokenLowPitch");
		testCustomizations();
		return UIApplicationMain(argc, argv, nil, @"NamesDelegate");
	}
}
