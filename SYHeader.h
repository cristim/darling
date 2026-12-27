#import <UIKit/UIKit.h>
#import <objc/runtime.h>
#include "UITextFormattingViewControllerComponent.h"
#include "UITextFormattingViewController.h"
NS_ASSUME_NONNULL_BEGIN
@class SYGroup;
@interface SYItem : NSObject
@property (nullable, nonatomic, readonly, weak) SYGroup *buttonGroup;
@end
@interface SYGroup : NSObject
- (instancetype)initWithBarButtonItems:(NSArray<SYItem *> *)barButtonItems representativeItem:(nullable SYItem *)representativeItem;
@property (nonatomic, copy) NSArray<SYItem *> *barButtonItems;
@property (nullable, nonatomic, strong) SYItem *representativeItem;
@end
@interface SYGroup (UIKitAdditions)
+ (instancetype)fixedGroupWithRepresentativeItem:(nullable SYItem *)representativeItem
                                           items:(NSArray<SYItem *> *)items NS_REFINED_FOR_SWIFT;
@end
NS_ASSUME_NONNULL_END
