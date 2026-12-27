#import <UIKit/UIKit.h>
static NSString *c(UIColor *x, int style) {
	if (x == nil) return @"nil";
	UIColor *y = style < 0 ? x : [x resolvedColorWithTraitCollection:[UITraitCollection traitCollectionWithUserInterfaceStyle:style]];
	CGFloat r = -1, g = -1, b = -1, a = -1; BOOL ok = [y getRed:&r green:&g blue:&b alpha:&a];
	return [NSString stringWithFormat:@"%d %.3f %.3f %.3f %.3f", ok, r, g, b, a];
}
static id trip(id x, Class k, const char *n) {
	NSError *e = nil; NSData *d = nil; id y = nil;
	@try { d = [NSKeyedArchiver archivedDataWithRootObject:x requiringSecureCoding:YES error:&e]; } @catch (NSException *z) { printf("%s: archiving raises %s\n", n, z.name.UTF8String); return nil; }
	if (!d) { printf("%s: archiving fails %s %ld\n", n, e.domain.UTF8String, (long)e.code); return nil; }
	@try { y = [NSKeyedUnarchiver unarchivedObjectOfClass:k fromData:d error:&e]; } @catch (NSException *z) { printf("%s: decoding raises %s\n", n, z.name.UTF8String); return nil; }
	printf("%s: %s equal=%d\n", n, y ? "decoded" : "decoding fails", [x isEqual:y]); return y;
}
int main(void) { @autoreleasepool {
	setvbuf(stdout, NULL, _IONBF, 0);
	UIColor *own = [UIColor colorWithDynamicProvider:^(UITraitCollection *t) { return t.userInterfaceStyle == UIUserInterfaceStyleDark ? UIColor.whiteColor : UIColor.redColor; }];
	UIGraphicsBeginImageContext(CGSizeMake(4, 4)); [UIColor.greenColor setFill]; UIRectFill(CGRectMake(0, 0, 4, 4)); UIImage *im = UIGraphicsGetImageFromCurrentImageContext(); UIGraphicsEndImageContext();
	UIColor *pattern = [UIColor colorWithPatternImage:im];
	NSArray *cs = @[@[@"rgb", [UIColor colorWithRed:.1 green:.2 blue:.3 alpha:.4]], @[@"gray", [UIColor colorWithWhite:.25 alpha:.5]], @[@"systemRed", UIColor.systemRedColor], @[@"label", UIColor.labelColor], @[@"own", own], @[@"pattern", pattern]];
	for (NSArray *p in cs) { UIColor *y = trip(p[1], UIColor.class, [p[0] UTF8String]);
		printf("  before now %s light %s dark %s\n  after  now %s light %s dark %s\n", c(p[1],-1).UTF8String, c(p[1],1).UTF8String, c(p[1],2).UTF8String, c(y,-1).UTF8String, c(y,1).UTF8String, c(y,2).UTF8String); }
	Class K = UIImageSymbolConfiguration.class;
	trip([K configurationWithPointSize:30], K, "size"); trip([K configurationWithPointSize:12 weight:UIImageSymbolWeightBold scale:UIImageSymbolScaleLarge], K, "weight and scale");
	trip([K configurationWithTextStyle:UIFontTextStyleBody], K, "text style"); trip([K unspecifiedConfiguration], K, "unspecified");
	trip([K configurationWithHierarchicalColor:UIColor.redColor], K, "color"); trip([K configurationWithHierarchicalColor:UIColor.systemRedColor], K, "system color"); trip([K configurationWithHierarchicalColor:pattern], K, "pattern color");
	trip([K configurationWithPaletteColors:@[UIColor.redColor, UIColor.blueColor]], K, "palette"); trip([K configurationPreferringMulticolor], K, "multicolor");
	trip([[K configurationWithPointSize:9] configurationWithTraitCollection:[UITraitCollection traitCollectionWithUserInterfaceStyle:UIUserInterfaceStyleDark]], K, "traits");
	trip([[K configurationWithPointSize:9] configurationWithLocale:[NSLocale localeWithLocaleIdentifier:@"de_DE"]], K, "locale");
	trip([K configurationWithPointSize:-3], K, "negative size"); trip([K configurationWithPointSize:NAN], K, "size not a number");
	if (@available(iOS 26.0, *)) { trip([K configurationWithVariableValueMode:UIImageSymbolVariableValueModeDraw], K, "variable mode"); trip([K configurationWithColorRenderingMode:UIImageSymbolColorRenderingModeGradient], K, "rendering mode"); }
	printf("end\n"); exit(0);
} }
