#import <UIKit/UIKit.h>
static NSString *S(NSSet *s) { return s ? [[[s allObjects] sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@"+"] : @"nil"; }
static void P(const char *t, UITextFormattingViewControllerFormattingDescriptor *d) {
	NSMutableArray *f = [NSMutableArray array], *c = [NSMutableArray array];
	for (UIFont *x in d.fonts) [f addObject:@((int)x.pointSize)];
	for (UIColor *x in d.textColors) { CGFloat r = 0, g = 0, b = 0, a = 0; [x getRed:&r green:&g blue:&b alpha:&a]; [c addObject:[NSString stringWithFormat:@"%d%d%d%d", (int)r, (int)g, (int)b, (int)a]]; }
	printf("SY %s key=%s fonts=%s colors=%s lh=%g al=%s lists=%s hl=%s u=%d s=%d\n", t, d.formattingStyleKey.UTF8String ?: "nil",
		d.fonts ? [f componentsJoinedByString:@"+"].UTF8String : "nil", d.textColors ? [c componentsJoinedByString:@"+"].UTF8String : "nil",
		(double)d.lineHeight, S(d.textAlignments).UTF8String, S(d.textLists).UTF8String, S(d.highlights).UTF8String, d.underlinePresent, d.strikethroughPresent);
}
#define D(a) [[UITextFormattingViewControllerFormattingDescriptor alloc] initWithAttributes:a]
int main(void) { @autoreleasepool {
	setvbuf(stdout, NULL, _IONBF, 0);
	P("init", [[UITextFormattingViewControllerFormattingDescriptor alloc] init]);
	P("empty", D(@{}));
	P("u1", D(@{NSUnderlineStyleAttributeName: @1})); P("u0", D(@{NSUnderlineStyleAttributeName: @0}));
	P("s1", D(@{NSStrikethroughStyleAttributeName: @1})); P("s0", D(@{NSStrikethroughStyleAttributeName: @0}));
	P("font", D(@{NSFontAttributeName: [UIFont systemFontOfSize:23]}));
	P("color", D(@{NSForegroundColorAttributeName: [UIColor colorWithRed:1 green:0 blue:0 alpha:1]}));
	P("bg", D(@{NSBackgroundColorAttributeName: [UIColor colorWithRed:1 green:0 blue:0 alpha:1]}));
	NSMutableParagraphStyle *p = [NSMutableParagraphStyle new];
	P("pdefault", D(@{NSParagraphStyleAttributeName: p}));
	NSTextAlignment al[] = {NSTextAlignmentLeft, NSTextAlignmentCenter, NSTextAlignmentRight, NSTextAlignmentJustified, NSTextAlignmentNatural};
	for (int i = 0; i < 5; i++) { p.alignment = al[i]; P([NSString stringWithFormat:@"align%d", i].UTF8String, D(@{NSParagraphStyleAttributeName: p})); }
	p = [NSMutableParagraphStyle new]; p.minimumLineHeight = 11; P("minlh", D(@{NSParagraphStyleAttributeName: p}));
	p.maximumLineHeight = 31; P("minmaxlh", D(@{NSParagraphStyleAttributeName: p}));
	p = [NSMutableParagraphStyle new]; p.lineHeightMultiple = 2; P("multlh", D(@{NSParagraphStyleAttributeName: p}));
	p = [NSMutableParagraphStyle new]; p.maximumLineHeight = 31; P("maxlh", D(@{NSParagraphStyleAttributeName: p}));
	NSString *m[] = {NSTextListMarkerDisc, NSTextListMarkerDecimal, NSTextListMarkerHyphen, NSTextListMarkerSquare};
	for (int i = 0; i < 4; i++) { p = [NSMutableParagraphStyle new]; p.textLists = @[[[NSTextList alloc] initWithMarkerFormat:m[i] options:0]]; P([NSString stringWithFormat:@"list%d", i].UTF8String, D(@{NSParagraphStyleAttributeName: p})); }
	NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString:@"abcdef"];
	[s addAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:11], NSUnderlineStyleAttributeName: @1} range:NSMakeRange(0, 2)];
	[s addAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:31], NSStrikethroughStyleAttributeName: @1, NSForegroundColorAttributeName: [UIColor colorWithRed:0 green:0 blue:1 alpha:1]} range:NSMakeRange(2, 2)];
	[s addAttributes:@{NSFontAttributeName: [UIFont systemFontOfSize:11]} range:NSMakeRange(4, 2)];
	NSRange r[] = {{0, 6}, {0, 2}, {2, 2}, {4, 2}, {3, 0}, {6, 0}, {0, 0}};
	for (int i = 0; i < 7; i++) @try { P([NSString stringWithFormat:@"range%d", i].UTF8String, [[UITextFormattingViewControllerFormattingDescriptor alloc] initWithString:s range:r[i]]); } @catch (NSException *e) { printf("SY range%d throws %s\n", i, e.name.UTF8String); }
	P("emptystr", [[UITextFormattingViewControllerFormattingDescriptor alloc] initWithString:[NSAttributedString new] range:NSMakeRange(0, 0)]);
	UITextFormattingViewController *vc = [[UITextFormattingViewController alloc] initWithConfiguration:[UITextFormattingViewControllerConfiguration new]];
	printf("SY vc conf=%d desc=%d deleg=%d\n", vc.configuration != nil, vc.formattingDescriptor != nil, vc.delegate != nil);
	UIBarButtonItem *a = [[UIBarButtonItem alloc] initWithTitle:@"a" style:0 target:nil action:nil], *b = [[UIBarButtonItem alloc] initWithTitle:@"b" style:0 target:nil action:nil];
	UIBarButtonItemGroup *g = [[UIBarButtonItemGroup alloc] initWithBarButtonItems:@[a] representativeItem:b];
	printf("SY group items=%d rep=%d\n", (int)g.barButtonItems.count, g.representativeItem == b);
} return 0; }
