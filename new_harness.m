#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#include <stdio.h>

#define KEY(getter) sel_getName(@selector(getter))
#define COPY OBJC_ASSOCIATION_COPY_NONATOMIC
#define RETAIN OBJC_ASSOCIATION_RETAIN_NONATOMIC

static id weakAssociatedObject(id object, const void *key)
{
	id (^box)(void) = objc_getAssociatedObject(object, key);
	return box ? box() : nil;
}

static void setWeakAssociatedObject(id object, const void *key, id value)
{
	if (value == nil) {
		objc_setAssociatedObject(object, key, nil, OBJC_ASSOCIATION_ASSIGN);
		return;
	}
	__weak id weakValue = value;
	objc_setAssociatedObject(object, key, ^id { return weakValue; }, COPY);
}

@class UIBarButtonItemGroup;
@interface UIBarButtonItem : NSObject
@property (nullable, nonatomic, readonly, weak) UIBarButtonItemGroup *buttonGroup;
- (void)_setButtonGroup:(UIBarButtonItemGroup *)group;
@end
@implementation UIBarButtonItem {
	__weak UIBarButtonItemGroup *_buttonGroup;
}
- (UIBarButtonItemGroup *)buttonGroup { return _buttonGroup; }
- (void)_setButtonGroup:(UIBarButtonItemGroup *)group { _buttonGroup = group; }
@end

@interface UIBarButtonItemGroup : NSObject
@property (nonatomic, copy) NSArray<UIBarButtonItem *> *barButtonItems;
- (instancetype)initWithBarButtonItems:(NSArray *)items representativeItem:(UIBarButtonItem *)representative;
+ (instancetype)_groupWithItems:(NSArray *)items representative:(UIBarButtonItem *)representative;
@end
@implementation UIBarButtonItemGroup {
	NSArray *_barButtonItems;
	UIBarButtonItem *_representativeItem;
}
- (instancetype)initWithBarButtonItems:(NSArray *)items representativeItem:(UIBarButtonItem *)representative
{
	if ((self = [super init])) {
		_representativeItem = representative;
		[self setBarButtonItems:items];
	}
	return self;
}
- (NSArray *)barButtonItems { return _barButtonItems; }
- (void)setBarButtonItems:(NSArray *)items
{
	for (UIBarButtonItem *item in _barButtonItems)
		if ([item buttonGroup] == self)
			[item _setButtonGroup:nil];
	_barButtonItems = [items copy];
	for (UIBarButtonItem *item in _barButtonItems)
		[item _setButtonGroup:self];
}
+ (instancetype)_groupWithItems:(NSArray<UIBarButtonItem *> *)items representative:(UIBarButtonItem *)representative
{
	return [[self alloc] initWithBarButtonItems:items representativeItem:representative];
}
@end

@interface FakeNavItem : NSObject
@property (nullable, nonatomic, weak) id renameDelegate;
@end
@implementation FakeNavItem
- (id)renameDelegate { return weakAssociatedObject(self, KEY(renameDelegate)); }
- (void)setRenameDelegate:(id)delegate { setWeakAssociatedObject(self, KEY(renameDelegate), delegate); }
@end

@interface FakeToolbar : NSObject
@property (nullable, nonatomic, weak) id delegate;
@end
@implementation FakeToolbar
- (id)delegate { return weakAssociatedObject(self, KEY(delegate)); }
- (void)setDelegate:(id)delegate { setWeakAssociatedObject(self, KEY(delegate), delegate); }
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

		UIBarButtonItemGroup *direct = [[UIBarButtonItemGroup alloc] initWithBarButtonItems:@[a, b] representativeItem:nil];
		if (a.buttonGroup != direct || b.buttonGroup != direct) { puts("FAIL: direct init"); return 1; }
		direct.barButtonItems = @[a];
		if (a.buttonGroup != direct || b.buttonGroup != nil) { puts("FAIL: remove item"); return 1; }
		UIBarButtonItemGroup *moved = [[UIBarButtonItemGroup alloc] initWithBarButtonItems:@[a] representativeItem:nil];
		if (a.buttonGroup != moved) { puts("FAIL: move item"); return 1; }
		direct.barButtonItems = @[];
		if (a.buttonGroup != moved) { puts("FAIL: old group cleared moved item"); return 1; }

		FakeNavItem *nav = [FakeNavItem new];
		FakeToolbar *bar = [FakeToolbar new];
		@autoreleasepool {
			NSObject *d1 = [NSObject new], *d2 = [NSObject new];
			nav.renameDelegate = d1;
			bar.delegate = d2;
			if (nav.renameDelegate != d1 || bar.delegate != d2) { puts("FAIL: delegates not set"); return 1; }
		}
		for (int i = 0; i < 1000; i++) (void)[[NSMutableString alloc] initWithString:@"reuse"];
		if (nav.renameDelegate != nil || bar.delegate != nil) { puts("FAIL: weak delegate kept"); return 1; }
		puts("PASS");
	}
	return 0;
}
