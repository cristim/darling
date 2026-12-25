#import <UIKit/UIKit.h>
#include <stdio.h>
@interface Custom : NSObject <UINSIntegerTraitDefinition> @end
@implementation Custom + (NSInteger)defaultValue { return 5; } @end
static UITraitCollection *none, *bold;
static void show(const char *what, UITraitCollection *t) {
    UITraitCollection *merged = [UITraitCollection traitCollectionWithTraitsFromCollections:@[bold, t]];
    printf("%-28s weight %ld equal-empty %d changed %lu merged-over-bold %ld custom %ld\n", what, (long)t.legibilityWeight,
        [t isEqual:none], (unsigned long)[t changedTraitsFromTraitCollection:none].count, (long)merged.legibilityWeight, (long)[t valueForNSIntegerTrait:Custom.class]);
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    none = [[UITraitCollection alloc] init]; bold = [UITraitCollection traitCollectionWithLegibilityWeight:UILegibilityWeightBold];
    show("factory", [UITraitCollection traitCollectionWithLegibilityWeight:UILegibilityWeightUnspecified]);
    show("block setter", [none traitCollectionByModifyingTraits:^(id<UIMutableTraits> m) { m.legibilityWeight = UILegibilityWeightUnspecified; }]);
    show("block setValue", [none traitCollectionByModifyingTraits:^(id<UIMutableTraits> m) { [m setNSIntegerValue:-1 forTrait:UITraitLegibilityWeight.class]; }]);
    show("with value", [UITraitCollection traitCollectionWithNSIntegerValue:-1 forTrait:UITraitLegibilityWeight.class]);
    show("replacing on empty", [none traitCollectionByReplacingNSIntegerValue:-1 forTrait:UITraitLegibilityWeight.class]);
    show("replacing on bold", [bold traitCollectionByReplacingNSIntegerValue:-1 forTrait:UITraitLegibilityWeight.class]);
    show("block setter on bold", [bold traitCollectionByModifyingTraits:^(id<UIMutableTraits> m) { m.legibilityWeight = UILegibilityWeightUnspecified; }]);
    UITraitCollection *c5 = [UITraitCollection traitCollectionWithNSIntegerValue:5 forTrait:Custom.class], *c7 = [UITraitCollection traitCollectionWithNSIntegerValue:7 forTrait:Custom.class];
    show("custom default", c5); show("custom 7", c7);
    show("custom 7 then default", [UITraitCollection traitCollectionWithTraitsFromCollections:@[c7, c5]]);
    show("custom 7 then empty", [UITraitCollection traitCollectionWithTraitsFromCollections:@[c7, none]]);
    show("custom 7 replaced by default", [c7 traitCollectionByReplacingNSIntegerValue:5 forTrait:Custom.class]);
    printf("PASS\n");
} }
