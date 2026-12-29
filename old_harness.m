#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <stdio.h>

#define KEY(getter) sel_getName(@selector(getter))
#define RETAIN OBJC_ASSOCIATION_RETAIN_NONATOMIC

@class UIBarButtonItemGroup;
@interface UIBarButtonItem : NSObject
@property (nullable, nonatomic, readonly, weak) UIBarButtonItemGroup *buttonGroup;
@end
@implementation UIBarButtonItem
- (UIBarButtonItemGroup *)buttonGroup { return [objc_getAssociatedObject(self, KEY(buttonGroup)) nonretainedObjectValue]; }
@end

@interface UIBarButtonItemGroup : NSObject
@property (nonatomic, copy) NSArray<UIBarButtonItem *> *barButtonItems;
- (instancetype)initWithBarButtonItems:(NSArray *)items representativeItem:(UIBarButtonItem *)representative;
+ (instancetype)_groupWithItems:(NSArray *)items representative:(UIBarButtonItem *)representative;
@end
@implementation UIBarButtonItemGroup
- (instancetype)initWithBarButtonItems:(NSArray *)items representativeItem:(UIBarButtonItem *)representative
{
	if ((self = [super init]))
		_barButtonItems = [items copy];
	return self;
}
+ (instancetype)_groupWithItems:(NSArray<UIBarButtonItem *> *)items representative:(UIBarButtonItem *)representative
{
	UIBarButtonItemGroup *group = [[self alloc] initWithBarButtonItems:items representativeItem:representative];
	for (UIBarButtonItem *item in items)
		objc_setAssociatedObject(item, KEY(buttonGroup), [NSValue valueWithNonretainedObject:group], RETAIN);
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
		puts("PASS");
	}
	return 0;
}
