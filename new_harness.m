#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <stdio.h>
@interface UIBarButtonItem : NSObject
@end
@implementation UIBarButtonItem
@end
@interface UIBarButtonItemGroup : NSObject
@property (nonatomic, copy) NSArray<UIBarButtonItem *> *barButtonItems;
- (instancetype)initWithBarButtonItems:(NSArray *)items representativeItem:(UIBarButtonItem *)representative;
@end
@implementation UIBarButtonItemGroup
- (instancetype)initWithBarButtonItems:(NSArray *)items representativeItem:(UIBarButtonItem *)representative
{
	if ((self = [super init]))
		_barButtonItems = [items copy];
	return self;
}
@end
#define KEY(getter) sel_getName(@selector(getter))
#define COPY OBJC_ASSOCIATION_COPY_NONATOMIC
#define RETAIN OBJC_ASSOCIATION_RETAIN_NONATOMIC
@interface UIBarButtonItem (UIKitAdditions)
@property (nullable, nonatomic, readonly, weak) UIBarButtonItemGroup *buttonGroup;
@end
@interface UIBarButtonItemGroup (UIKitAdditions)
+ (instancetype)_groupWithItems:(NSArray *)items representative:(UIBarButtonItem *)representative;
@end
@implementation UIBarButtonItem (UIKitAdditions)
- (UIBarButtonItemGroup *)buttonGroup
{
	UIBarButtonItemGroup *(^group)(void) = objc_getAssociatedObject(self, KEY(buttonGroup));
	return group ? group() : nil;
}
@end
@implementation UIBarButtonItemGroup (UIKitAdditions)
+ (instancetype)_groupWithItems:(NSArray<UIBarButtonItem *> *)items representative:(UIBarButtonItem *)representative
{
	UIBarButtonItemGroup *group = [[self alloc] initWithBarButtonItems:items representativeItem:representative];
	/* An association cannot be weak, so it holds a block that captures the group weakly. */
	__weak UIBarButtonItemGroup *weakGroup = group;
	for (UIBarButtonItem *item in items)
		objc_setAssociatedObject(item, KEY(buttonGroup), ^{ return weakGroup; }, COPY);
	return group;
}
@end
int main(void)
{
	@autoreleasepool {
		UIBarButtonItem *a = [UIBarButtonItem new], *b = [UIBarButtonItem new];
		@autoreleasepool {
			UIBarButtonItemGroup *brief = [UIBarButtonItemGroup _groupWithItems:@[a, b] representative:nil];
			if (a.buttonGroup != brief || b.buttonGroup != brief) { puts("FAIL: no group"); return 1; }
		}
		puts("group released");
		fflush(stdout);
		for (int i = 0; i < 1000; i++) (void)[[NSMutableString alloc] initWithString:@"reuse"];
		if (a.buttonGroup != nil || b.buttonGroup != nil) { puts("FAIL: the item kept a group that is gone"); return 1; }
		UIBarButtonItemGroup *kept = [UIBarButtonItemGroup _groupWithItems:@[a] representative:nil];
		if (a.buttonGroup != kept || b.buttonGroup != nil) { puts("FAIL: regroup"); return 1; }
		puts("PASS");
	}
	return 0;
}
