#import <UIKit/UIKit.h>
#include <stdio.h>
@interface CI : NSObject <UINSIntegerTraitDefinition> @end
@implementation CI + (NSInteger)defaultValue { return 5; } @end
@interface CF : NSObject <UICGFloatTraitDefinition> @end
@implementation CF + (CGFloat)defaultValue { return 2.5; } @end
@interface CO : NSObject <UIObjectTraitDefinition> @end
@implementation CO + (id<NSObject>)defaultValue { return @"d"; } @end
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    UITraitCollection *empty = [[UITraitCollection alloc] init];
#define SHOW(w, t) printf("%-24s equal-empty %d changed %lu\n", w, [t isEqual:empty], (unsigned long)[t changedTraitsFromTraitCollection:empty].count)
    UITraitCollection *f = [UITraitCollection traitCollectionWithCGFloatValue:2.5 forTrait:CF.class], *f7 = [UITraitCollection traitCollectionWithCGFloatValue:7 forTrait:CF.class];
    UITraitCollection *o = [UITraitCollection traitCollectionWithObject:[NSMutableString stringWithString:@"d"] forTrait:CO.class], *o7 = [UITraitCollection traitCollectionWithObject:@"x" forTrait:CO.class], *n = [UITraitCollection traitCollectionWithObject:nil forTrait:CO.class];
    SHOW("float default", f); SHOW("float 7", f7); SHOW("object default", o); SHOW("object x", o7); SHOW("object nil", n);
    printf("merged float %g object %s nil over x %s; nil reads %s\n", [[UITraitCollection traitCollectionWithTraitsFromCollections:@[f7, f]] valueForCGFloatTrait:CF.class],
        [[[UITraitCollection traitCollectionWithTraitsFromCollections:@[o7, o]] objectForTrait:CO.class] description].UTF8String,
        [[[UITraitCollection traitCollectionWithTraitsFromCollections:@[o7, n]] objectForTrait:CO.class] description].UTF8String, [[n objectForTrait:CO.class] description].UTF8String);
    [empty traitCollectionByModifyingTraits:^(id<UIMutableTraits> m) {
        [m setNSIntegerValue:7 forTrait:CI.class]; [m setNSIntegerValue:5 forTrait:CI.class]; printf("block int back to default reads %ld\n", (long)[m valueForNSIntegerTrait:CI.class]); }];
    UIView *outer = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 9, 9)], *inner = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 5, 5)];
    [outer addSubview:inner];
    [outer.traitOverrides setNSIntegerValue:7 forTrait:CI.class]; outer.traitOverrides.legibilityWeight = UILegibilityWeightBold;
    [outer updateTraitsIfNeeded]; [inner updateTraitsIfNeeded];
    printf("inherited int %ld weight %ld contains %d\n", (long)[inner.traitCollection valueForNSIntegerTrait:CI.class], (long)inner.traitCollection.legibilityWeight, [inner.traitOverrides containsTrait:CI.class]);
    [inner.traitOverrides setNSIntegerValue:5 forTrait:CI.class]; inner.traitOverrides.legibilityWeight = UILegibilityWeightUnspecified;
    [inner updateTraitsIfNeeded];
    printf("overridden with defaults int %ld weight %ld contains %d %d\n", (long)[inner.traitCollection valueForNSIntegerTrait:CI.class], (long)inner.traitCollection.legibilityWeight,
        [inner.traitOverrides containsTrait:CI.class], [inner.traitOverrides containsTrait:UITraitLegibilityWeight.class]);
    printf("PASS\n");
} }
