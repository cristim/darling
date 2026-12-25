#import <UIKit/UIKit.h>
#include <stdio.h>
@interface Custom : NSObject <UINSIntegerTraitDefinition> @end
@implementation Custom + (NSInteger)defaultValue { return 5; } @end
static UITraitCollection *empty, *heavy;
static void show(const char *what, UITraitCollection *t) {
    UITraitCollection *merged = [UITraitCollection traitCollectionWithTraitsFromCollections:@[heavy, t]];
    printf("%-28s weight %ld equal-empty %d changed %lu merged-over-heavy %ld custom %ld\n", what, (long)t.legibilityWeight,
        [t isEqual:empty], (unsigned long)[t changedTraitsFromTraitCollection:empty].count, (long)merged.legibilityWeight, (long)[t valueForNSIntegerTrait:Custom.class]);
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    empty = [[UITraitCollection alloc] init]; heavy = [UITraitCollection traitCollectionWithLegibilityWeight:UILegibilityWeightBold];
    show("factory", [UITraitCollection traitCollectionWithLegibilityWeight:UILegibilityWeightUnspecified]);
    show("block setter", [empty traitCollectionByModifyingTraits:^(id<UIMutableTraits> m) { m.legibilityWeight = UILegibilityWeightUnspecified; }]);
    show("block setValue", [empty traitCollectionByModifyingTraits:^(id<UIMutableTraits> m) { [m setNSIntegerValue:-1 forTrait:UITraitLegibilityWeight.class]; }]);
    show("with value", [UITraitCollection traitCollectionWithNSIntegerValue:-1 forTrait:UITraitLegibilityWeight.class]);
    show("replacing on empty", [empty traitCollectionByReplacingNSIntegerValue:-1 forTrait:UITraitLegibilityWeight.class]);
    show("replacing on heavy", [heavy traitCollectionByReplacingNSIntegerValue:-1 forTrait:UITraitLegibilityWeight.class]);
    show("block setter on heavy", [heavy traitCollectionByModifyingTraits:^(id<UIMutableTraits> m) { m.legibilityWeight = UILegibilityWeightUnspecified; }]);
    UITraitCollection *c5 = [UITraitCollection traitCollectionWithNSIntegerValue:5 forTrait:Custom.class], *c7 = [UITraitCollection traitCollectionWithNSIntegerValue:7 forTrait:Custom.class];
    show("custom default", c5); show("custom 7", c7);
    show("custom 7 then default", [UITraitCollection traitCollectionWithTraitsFromCollections:@[c7, c5]]);
    show("custom 7 then empty", [UITraitCollection traitCollectionWithTraitsFromCollections:@[c7, empty]]);
    show("custom 7 replaced by default", [c7 traitCollectionByReplacingNSIntegerValue:5 forTrait:Custom.class]);
    printf("PASS\n");
} }
