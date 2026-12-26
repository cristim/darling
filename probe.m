// Values and results of the documented SharedWithYou API, plus named-selector questions about one class asked for by
// name. Lists no methods, properties or ivars. One question per process.
#import <AppKit/AppKit.h>
#import <SharedWithYou/SharedWithYou.h>
#import <objc/runtime.h>
#define P(...) printf("%s\n", [[NSString stringWithFormat: __VA_ARGS__] UTF8String])
#define V(x) P(@"%s=%ld", #x, (long)(x))
@interface D : NSObject <SWHighlightCenterDelegate> @end
@implementation D
- (void)highlightCenterHighlightsDidChange: (SWHighlightCenter *)c { P(@"didChange main=%d n=%lu", NSThread.isMainThread, (unsigned long)c.highlights.count); }
@end
static void spin(double s) { [NSRunLoop.mainRunLoop runUntilDate: [NSDate dateWithTimeIntervalSinceNow: s]]; }
int main(int argc, char **argv) { @autoreleasepool {
	[NSApplication sharedApplication];
	NSString *q = @(argv[1]);
	NSURL *url = [NSURL URLWithString: @"https://example.com/a"];
	Class T = NSClassFromString(@"_SWCollaborationToolbarItem");
	if ([q isEqual: @"enums"]) {
		V(SWAttributionViewBackgroundStyleDefault); V(SWAttributionViewBackgroundStyleColor); V(SWAttributionViewBackgroundStyleMaterial);
		V(SWAttributionViewDisplayContextSummary); V(SWAttributionViewDisplayContextDetail);
		V(SWAttributionViewHorizontalAlignmentDefault); V(SWAttributionViewHorizontalAlignmentLeading); V(SWAttributionViewHorizontalAlignmentCenter); V(SWAttributionViewHorizontalAlignmentTrailing);
		V(SWHighlightChangeEventTriggerEdit); V(SWHighlightChangeEventTriggerComment);
		V(SWHighlightCenterErrorCodeNoError); V(SWHighlightCenterErrorCodeInternalError); V(SWHighlightCenterErrorCodeInvalidURL); V(SWHighlightCenterErrorCodeAccessDenied);
	} else if ([q isEqual: @"supers"]) {
		for (NSString *n in @[@"SWHighlightCenter", @"SWHighlight", @"SWCollaborationHighlight", @"SWAttributionView", @"SWHighlightChangeEvent", @"_SWCollaborationToolbarItem", @"SWCollaborationToolbarItem"])
			P(@"%@: %@", n, NSClassFromString(n) ? NSStringFromClass([NSClassFromString(n) superclass]) : @"no class");
	} else if ([q isEqual: @"center"]) {
		SWHighlightCenter *c = [SWHighlightCenter new]; D *d = [D new]; c.delegate = d;
		P(@"highlights %@ title '%@' support %d", c.highlights, SWHighlightCenter.highlightCollectionTitle, SWHighlightCenter.isSystemCollaborationSupportAvailable);
		spin(3); P(@"after 3 s: %@", c.highlights);
	} else if ([q isEqual: @"collab-id"]) {
		NSError *e = nil; id h = [[SWHighlightCenter new] collaborationHighlightForIdentifier: @"none" error: &e]; P(@"%@ | %@ %ld | %@", h, e.domain, (long)e.code, e.localizedDescription);
	} else if ([q isEqual: @"url"] || [q isEqual: @"collab-url"]) {
		SWHighlightCenter *c = [SWHighlightCenter new];
		void (^done)(id, NSError *) = ^(id h, NSError *e) { P(@"done main=%d %@ | %@ %ld | %@", NSThread.isMainThread, h, e.domain, (long)e.code, e.localizedDescription); };
		if ([q isEqual: @"url"]) [c getHighlightForURL: url completionHandler: done]; else [c getCollaborationHighlightForURL: url completionHandler: done];
		P(@"returned"); spin(8);
	} else if ([q isEqual: @"attribution"]) {
		SWAttributionView *v = [SWAttributionView new];
		P(@"bg %ld ctx %ld align %ld hl %@ hide '%@' width %g supp %@ frame %@ intrinsic %@ fitting %@", (long)v.backgroundStyle, (long)v.displayContext, (long)v.horizontalAlignment, v.highlight, v.menuTitleForHideAction, v.preferredMaxLayoutWidth, v.supplementalMenu, NSStringFromRect(v.frame), NSStringFromSize(v.intrinsicContentSize), NSStringFromSize(v.fittingSize));
	} else if ([q isEqual: @"attribution-menu"]) {
		NSMenu *m = [SWAttributionView new].highlightMenu; P(@"%@ n=%ld", m ? @"menu" : @"nil", (long)m.numberOfItems);
	} else if ([q isEqual: @"event"]) {
		SWHighlight *h = [[NSClassFromString(@"SWHighlight") alloc] init]; P(@"highlight %d url %@ id %@", h != nil, h.URL, h.identifier);
		SWHighlightChangeEvent *e = [[SWHighlightChangeEvent alloc] initWithHighlight: h trigger: SWHighlightChangeEventTriggerComment]; P(@"event %d url %@ trigger %ld", e != nil, e.highlightURL, (long)e.changeEventTrigger);
	} else if ([q isEqual: @"toolbar-selectors"]) {
		for (NSString *s in @[@"initWithItemProvider:", @"initWithItemIdentifier:", @"manageButtonTitle", @"showManageButton", @"showsParticipantCount", @"activeParticipantCount", @"setActiveParticipantCount:", @"detailViewListContent", @"setDetailViewListContent:", @"pendingAccessRequestsCount", @"dismissPopoverAnimated:completion:", @"dismissPopover:", @"headerTitle", @"headerSubtitle", @"headerImage", @"delegate", @"cloudSharingDelegate", @"cloudSharingServiceDelegate", @"itemProvider", @"setItemProvider:", @"setContentView:", @"setShowManageButton:"])
			P(@"%@ %d", s, [T instancesRespondToSelector: NSSelectorFromString(s)]);
	} else if ([q isEqual: @"toolbar-init"]) {
		NSToolbarItem *i = [[T alloc] initWithItemIdentifier: @"x"]; P(@"id %@ label '%@' view %@ action %d menuForm '%@' enabled %d", i.itemIdentifier, i.label, i.view.className, i.action != NULL, i.menuFormRepresentation.title, i.enabled);
	} else if ([q isEqual: @"toolbar-provider"]) {
		if (![T instancesRespondToSelector: @selector(initWithItemProvider:)]) { P(@"no such init"); return 0; }
		NSToolbarItem *i = [(id)[T alloc] initWithItemProvider: [NSItemProvider new]]; P(@"id %@ label '%@' view %@", i.itemIdentifier, i.label, i.view.className);
	}
} return 0; }
