// Prints the public constants and the default configuration of UITextFormattingViewController.
#import <UIKit/UIKit.h>
#include <stdio.h>
#define K(n) printf("%s = \"%s\"\n", #n, [UITextFormattingViewController##n UTF8String])
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		K(FontAttributesComponentKey); K(FontPickerComponentKey); K(FontSizeComponentKey);
		K(FormattingStylesComponentKey); K(HighlightComponentKey); K(HighlightPickerComponentKey);
		K(ListStylesComponentKey); K(TextAlignmentComponentKey); K(TextAlignmentAndJustificationComponentKey);
		K(TextColorComponentKey); K(TextIndentationComponentKey); K(LineHeightComponentKey);
#ifdef NEW
		K(FontPointSizeComponentKey);
#endif
		printf("sizes automatic %ld mini %ld small %ld regular %ld large %ld extra large %ld\n",
			(long)UITextFormattingViewControllerComponentSizeAutomatic, (long)UITextFormattingViewControllerComponentSizeMini,
			(long)UITextFormattingViewControllerComponentSizeSmall, (long)UITextFormattingViewControllerComponentSizeRegular,
			(long)UITextFormattingViewControllerComponentSizeLarge, (long)UITextFormattingViewControllerComponentSizeExtraLarge);
		UITextFormattingViewControllerConfiguration *c = [UITextFormattingViewControllerConfiguration new];
		for (UITextFormattingViewControllerComponentGroup *g in c.groups) {
			printf("group");
			for (UITextFormattingViewControllerComponent *e in g.components)
				printf(" %s/%ld", e.componentKey.UTF8String, (long)e.preferredSize);
			printf("\n");
		}
		printf("styles %s font picker %s\n", c.formattingStyles.description.UTF8String ?: "nil",
			c.fontPickerConfiguration.description.UTF8String ? "set" : "nil");
		UITextFormattingViewControllerComponent *a = [[UITextFormattingViewControllerComponent alloc]
			initWithComponentKey:UITextFormattingViewControllerFontSizeComponentKey
			preferredSize:UITextFormattingViewControllerComponentSizeSmall], *b = [[UITextFormattingViewControllerComponent alloc]
			initWithComponentKey:UITextFormattingViewControllerFontSizeComponentKey
			preferredSize:UITextFormattingViewControllerComponentSizeSmall];
		printf("component equal %d copy same %d\n", [a isEqual:b], [a copy] == a);
		UITextFormattingViewControllerComponentGroup *g = [[UITextFormattingViewControllerComponentGroup alloc] initWithComponents:@[a]],
			*h = [[UITextFormattingViewControllerComponentGroup alloc] initWithComponents:@[b]];
		printf("group equal %d copy same %d\n", [g isEqual:h], [g copy] == g);
		UITextFormattingViewControllerConfiguration *x = [[UITextFormattingViewControllerConfiguration alloc] initWithGroups:@[g]],
			*y = [x copy];
		printf("configuration equal-to-copy %d copy same %d\n", [x isEqual:y], x == y);
		for (id o in @[a, g, x]) {
			NSError *err = nil;
			NSData *d = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:&err];
			id r = d ? [NSKeyedUnarchiver unarchivedObjectOfClass:[o class] fromData:d error:&err] : nil;
			printf("%s archives %d round trip equal %d\n", object_getClassName(o), d != nil, [r isEqual:o]);
		}
	}
	return 0;
}
