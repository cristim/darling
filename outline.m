// Public AppKit API only. How NSCell and NSOutlineView treat object values that do not adopt NSCopying,
// and when expanding an item changes the width of the outline column.
#import <AppKit/AppKit.h>
#import <objc/runtime.h>

@interface Plain : NSObject { @public NSString *_name; } @end
@implementation Plain
- (NSString *)description { return _name; }
@end
@interface Copying : Plain <NSCopying> @end
static int gCopies;
@implementation Copying
- (id)copyWithZone:(NSZone *)z { gCopies++; Copying *c = [[Copying alloc] init]; c->_name = [_name copy]; return c; }
@end

static int gCellSets, gCellPlain, gValueCalls, gViewCalls, gViewSets;
@interface LogCell : NSTextFieldCell @end
@implementation LogCell
- (void)setObjectValue:(id)v { gCellSets++; if ([v isMemberOfClass:[Plain class]]) gCellPlain++; [super setObjectValue:v]; }
@end
@interface LogCellView : NSTableCellView @end
@implementation LogCellView
- (void)setObjectValue:(id)v { gViewSets++; [super setObjectValue:v]; }
@end

@interface Source : NSObject <NSOutlineViewDataSource> { @public NSDictionary *_children; BOOL _strings; } @end
@implementation Source
- (NSArray *)kids:(id)i { return _children[i ? ((Plain *)i)->_name : @""]; }
- (NSInteger)outlineView:(NSOutlineView *)o numberOfChildrenOfItem:(id)i { return [self kids:i].count; }
- (id)outlineView:(NSOutlineView *)o child:(NSInteger)n ofItem:(id)i { return [self kids:i][n]; }
- (BOOL)outlineView:(NSOutlineView *)o isItemExpandable:(id)i { return [self kids:i].count > 0; }
- (id)outlineView:(NSOutlineView *)o objectValueForTableColumn:(NSTableColumn *)c byItem:(id)i {
	gValueCalls++; return _strings ? (id)((Plain *)i)->_name : i;
}
@end
@interface ViewSource : Source <NSOutlineViewDelegate> @end
@implementation ViewSource
- (NSView *)outlineView:(NSOutlineView *)o viewForTableColumn:(NSTableColumn *)c item:(id)i {
	gViewCalls++;
	LogCellView *v = [[LogCellView alloc] initWithFrame:NSMakeRect(0, 0, 100, 17)];
	NSTextField *t = [NSTextField labelWithString:((Plain *)i)->_name];
	t.translatesAutoresizingMaskIntoConstraints = NO; [v addSubview:t]; v.textField = t;
	[NSLayoutConstraint activateConstraints:@[[t.leadingAnchor constraintEqualToAnchor:v.leadingAnchor], [t.trailingAnchor constraintEqualToAnchor:v.trailingAnchor],
		[t.topAnchor constraintEqualToAnchor:v.topAnchor]]];
	return v;
}
@end

static void cell(Class k) {
	Plain *p = [[Plain alloc] init]; p->_name = @"plain"; Copying *q = [[Copying alloc] init]; q->_name = @"copying";
	NSCell *c = [[k alloc] initTextCell:@"x"];
	@try { [c setObjectValue:p]; printf("%s plain: same=%d string=%s\n", class_getName(k), [c objectValue] == p, c.stringValue.UTF8String); }
	@catch (NSException *e) { printf("%s plain: threw %s: %s\n", class_getName(k), e.name.UTF8String, e.reason.UTF8String); }
	gCopies = 0;
	@try { [c setObjectValue:q]; printf("%s copying: same=%d copies=%d string=%s\n", class_getName(k), [c objectValue] == q, gCopies, c.stringValue.UTF8String); }
	@catch (NSException *e) { printf("%s copying: threw %s\n", class_getName(k), e.name.UTF8String); }
	@try { NSCell *d = [c copy]; printf("%s copy of the cell: %s\n", class_getName(k), d ? "ok" : "nil"); } @catch (NSException *e) { printf("copy threw\n"); }
	@try { [c setObjectValue:p]; NSCell *d = [c copy]; printf("%s copy of the cell with plain: same=%d\n", class_getName(k), [d objectValue] == p); }
	@catch (NSException *e) { printf("%s copy with plain: threw %s\n", class_getName(k), e.name.UTF8String); }
}

static void runOutline(const char *label, BOOL views, BOOL strings, BOOL autoresize) {
	Source *s = views ? [[ViewSource alloc] init] : [[Source alloc] init]; s->_strings = strings;
	Plain *(^mk)(NSString *) = ^(NSString *n) { Plain *p = [[Plain alloc] init]; p->_name = n; return p; };
	NSString *wide = [@"" stringByPaddingToLength:80 withString:@"W" startingAtIndex:0];
	s->_children = @{@"": @[mk(@"root"), mk(@"other")], @"root": @[mk(@"short"), mk(wide)]};
	NSWindow *w = [[NSWindow alloc] initWithContentRect:NSMakeRect(0, 0, 400, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
	w.releasedWhenClosed = NO;
	NSScrollView *sv = [[NSScrollView alloc] initWithFrame:w.contentView.bounds]; NSOutlineView *o = [[NSOutlineView alloc] initWithFrame:sv.bounds];
	NSTableColumn *c = [[NSTableColumn alloc] initWithIdentifier:@"c"]; c.width = 120; c.minWidth = 10; c.maxWidth = 10000; c.title = @"T"; c.dataCell = [[LogCell alloc] initTextCell:@""];
	o.columnAutoresizingStyle = NSTableViewNoColumnAutoresizing; [o addTableColumn:c]; o.outlineTableColumn = c; o.autoresizesOutlineColumn = autoresize;
	sv.documentView = o; [w.contentView addSubview:sv]; o.dataSource = s; if (views) o.delegate = (id)s;
	@try {
		[o reloadData]; [w.contentView layoutSubtreeIfNeeded];
		id root = [o itemAtRow:0];
		#define REPORT(step) printf("%s %s: width=%.1f min=%.1f cellSets=%d cellPlain=%d values=%d views=%d viewSets=%d rows=%ld\n", label, step, c.width, c.minWidth, gCellSets, gCellPlain, gValueCalls, gViewCalls, gViewSets, (long)o.numberOfRows); gCellSets = gCellPlain = gValueCalls = gViewCalls = gViewSets = 0
		gCellSets = gCellPlain = gValueCalls = gViewCalls = gViewSets = 0;
		REPORT("start"); [o expandItem:root]; REPORT("expand"); [w.contentView layoutSubtreeIfNeeded]; [w displayIfNeeded]; REPORT("display");
		[[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.5]]; REPORT("later");
		[o collapseItem:root]; REPORT("collapse"); [[NSRunLoop currentRunLoop] runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.5]]; REPORT("collapse-later");
	} @catch (NSException *e) { printf("%s: threw %s: %s\n", label, e.name.UTF8String, e.reason.UTF8String); }
}

int main(void) {
	@autoreleasepool {
		setvbuf(stdout, NULL, _IOLBF, 0); [NSApplication sharedApplication];
		printf("autoresizesOutlineColumn default=%d\n", [[NSOutlineView alloc] initWithFrame:NSZeroRect].autoresizesOutlineColumn);
		cell([NSCell class]); cell([NSTextFieldCell class]); cell([NSActionCell class]);
		for (int a = 1; a >= 0; a--) {
			printf("-- autoresizesOutlineColumn=%d\n", a);
			runOutline("view-based, plain values", YES, NO, a); runOutline("view-based, string values", YES, YES, a);
			runOutline("cell-based, string values", NO, YES, a); runOutline("cell-based, plain values", NO, NO, a);
		}
		printf("DONE\n");
	}
	return 0;
}
