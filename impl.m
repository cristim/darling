#import "SYHeader.h"
@implementation UITextFormattingViewControllerComponent
@synthesize componentKey = _componentKey, preferredSize = _preferredSize;

- (instancetype)initWithComponentKey:(UITextFormattingViewControllerComponentKey)componentKey
                       preferredSize:(UITextFormattingViewControllerComponentSize)preferredSize
{
	if ((self = [super init])) {
		_componentKey = [componentKey copy];
		_preferredSize = preferredSize;
	}
	return self;
}

- (BOOL)isEqual:(id)object
{
	if (![object isKindOfClass:[UITextFormattingViewControllerComponent class]])
		return NO;
	UITextFormattingViewControllerComponent *other = object;
	return _preferredSize == other->_preferredSize
	       && (_componentKey == other->_componentKey || [_componentKey isEqualToString:other->_componentKey]);
}

- (NSUInteger)hash { return [_componentKey hash] ^ (NSUInteger)_preferredSize; }

- (id)copyWithZone:(NSZone *)zone
{
	return [[[self class] allocWithZone:zone] initWithComponentKey:_componentKey preferredSize:_preferredSize];
}

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithCoder:(NSCoder *)coder
{
	return [self initWithComponentKey:[coder decodeObjectOfClass:[NSString class] forKey:@"componentKey"]
	                    preferredSize:[coder decodeIntegerForKey:@"preferredSize"]];
}

- (void)encodeWithCoder:(NSCoder *)coder
{
	[coder encodeObject:_componentKey forKey:@"componentKey"];
	[coder encodeInteger:_preferredSize forKey:@"preferredSize"];
}
@end

@implementation UITextFormattingViewControllerComponentGroup
@synthesize components = _components;

- (instancetype)initWithComponents:(NSArray<UITextFormattingViewControllerComponent *> *)components
{
	if ((self = [super init]))
		_components = [components copy];
	return self;
}

- (BOOL)isEqual:(id)object
{
	if (![object isKindOfClass:[UITextFormattingViewControllerComponentGroup class]])
		return NO;
	UITextFormattingViewControllerComponentGroup *other = object;
	return _components == other->_components || [_components isEqualToArray:other->_components];
}

- (NSUInteger)hash { return [_components hash]; }

- (id)copyWithZone:(NSZone *)zone { return [[[self class] allocWithZone:zone] initWithComponents:_components]; }

+ (BOOL)supportsSecureCoding { return YES; }

- (instancetype)initWithCoder:(NSCoder *)coder
{
	return [self initWithComponents:[coder decodeArrayOfObjectsOfClass:[UITextFormattingViewControllerComponent class]
	                                                            forKey:@"components"] ?: @[]];
}

- (void)encodeWithCoder:(NSCoder *)coder { [coder encodeObject:_components forKey:@"components"]; }
@end

@implementation UITextFormattingViewController
@end

@implementation UITextFormattingViewControllerFormattingDescriptor
@synthesize strikethroughPresent = _strikethroughPresent;
@end

@implementation UITextFormattingViewControllerChangeValue
@end
static char buttonGroupKey;
#define KEY(name) (&name##Key)
#define RETAIN OBJC_ASSOCIATION_RETAIN_NONATOMIC
@implementation SYItem
- (SYGroup *)buttonGroup { return [objc_getAssociatedObject(self, KEY(buttonGroup)) nonretainedObjectValue]; }
@end
@implementation SYGroup
- (instancetype)initWithBarButtonItems:(NSArray *)items representativeItem:(SYItem *)representative
{
	if ((self = [super init])) {
		_barButtonItems = [items copy];
		_representativeItem = representative;
	}
	return self;
}
@end
@implementation SYGroup (UIKitAdditions)
+ (instancetype)_groupWithItems:(NSArray<SYItem *> *)items representative:(SYItem *)representative
{
	SYGroup *group = [[self alloc] initWithBarButtonItems:items representativeItem:representative];
	for (SYItem *item in items)
		objc_setAssociatedObject(item, KEY(buttonGroup), [NSValue valueWithNonretainedObject:group], RETAIN);
	return group;
}

+ (instancetype)fixedGroupWithRepresentativeItem:(SYItem *)representative items:(NSArray *)items
{
	return [self _groupWithItems:items representative:representative];
}

@end
