// What a view-based NSTableView does with a cell view's frame that the program changed, and when it prepares a view
// for reuse. Public API only; prints numbers.
#import <AppKit/AppKit.h>
#include <stdio.h>

@interface Cell : NSTableCellView { @public int prepared, sets; }
@end
@implementation Cell
- (void)prepareForReuse { [super prepareForReuse]; prepared++; }
- (void)setFrameSize:(NSSize)s { sets++; [super setFrameSize:s]; }
@end

@interface Source : NSObject <NSTableViewDataSource, NSTableViewDelegate> { @public NSMutableArray *made; int reused, preparedAtHandOut; }
@end
@implementation Source
- (NSInteger)numberOfRowsInTableView:(NSTableView *)t { return 100; }
- (BOOL)tableView:(NSTableView *)t isGroupRow:(NSInteger)row { return row == 0; }
- (NSView *)tableView:(NSTableView *)t viewForTableColumn:(NSTableColumn *)c row:(NSInteger)row {
	Cell *v = [t makeViewWithIdentifier:@"cell" owner:self];
	if (v) { reused++; if (v->prepared > preparedAtHandOut) preparedAtHandOut = v->prepared; return v; }
	v = [[Cell alloc] initWithFrame:NSMakeRect(0, 0, 50, 20)];
	[v setIdentifier:@"cell"];
	[made addObject:v];
	return v;
}
@end

static NSWindow *window;
static NSTableView *table;
static void settle(void) {
	NSDate *end = [NSDate dateWithTimeIntervalSinceNow:0.3];
	while ([end timeIntervalSinceNow] > 0) {
		NSEvent *e = [NSApp nextEventMatchingMask:NSEventMaskAny untilDate:[NSDate dateWithTimeIntervalSinceNow:0.02] inMode:NSDefaultRunLoopMode dequeue:YES];
		if (e) [NSApp sendEvent:e];
	}
	[window displayIfNeeded];
}
static void show(const char *what) {
	for (int row = 0; row < 2; row++) {
		Cell *v = [table viewAtColumn:0 row:row makeIfNecessary:NO];
		printf("%-34s row %d width %.0f height %.0f x %.0f sets %d\n", what, row, v.frame.size.width, v.frame.size.height, v.frame.origin.x, v ? v->sets : -1);
		if (v) v->sets = 0;
	}
}
static void narrow(void) {
	for (int row = 0; row < 2; row++) { NSView *v = [table viewAtColumn:0 row:row makeIfNecessary:NO]; NSRect f = v.frame; f.size.width = 0; [v setFrame:f]; }
}

int main(void) {
	@autoreleasepool {
		[NSApplication sharedApplication];
		[NSApp setActivationPolicy:NSApplicationActivationPolicyRegular];
		for (int layered = 0; layered < 2; layered++) {
			printf("== layer-backed %d\n", layered);
			window = [[NSWindow alloc] initWithContentRect:NSMakeRect(100, 100, 400, 200) styleMask:NSWindowStyleMaskTitled backing:NSBackingStoreBuffered defer:NO];
			[window setReleasedWhenClosed:NO];
			NSScrollView *scroll = [[NSScrollView alloc] initWithFrame:NSMakeRect(0, 0, 400, 200)];
			if (layered) [scroll setWantsLayer:YES];
			table = [[NSTableView alloc] initWithFrame:NSMakeRect(0, 0, 400, 200)];
			NSTableColumn *column = [[NSTableColumn alloc] initWithIdentifier:@"a"];
			[column setWidth:300];
			[table addTableColumn:column];
			[table setRowHeight:20];
			Source *source = [Source new];
			source->made = [NSMutableArray new];
			[table setDataSource:source];
			[table setDelegate:source];
			[scroll setHasVerticalScroller:YES];
			[scroll setDocumentView:table];
			[window setContentView:scroll];
			[window makeKeyAndOrderFront:nil];
			[table reloadData];
			settle(); show("shown");
			narrow(); show("width set to 0");
			[table setNeedsDisplay:YES]; settle(); show("table redrawn");
			[[table rowViewAtRow:0 makeIfNecessary:NO] setNeedsDisplay:YES]; [[table rowViewAtRow:1 makeIfNecessary:NO] setNeedsDisplay:YES]; settle(); show("row views redrawn");
			for (int row = 0; row < 2; row++) [[table viewAtColumn:0 row:row makeIfNecessary:NO] setNeedsLayout:YES];
			settle(); show("cell views laid out");
			[table setNeedsLayout:YES]; [table layoutSubtreeIfNeeded]; settle(); show("table laid out");
			[table tile]; settle(); show("tile");
			narrow(); [table noteHeightOfRowsWithIndexesChanged:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, 2)]]; settle(); show("heights noted");
			narrow(); [column setWidth:310]; settle(); show("column 10 wider");
			narrow(); [window setContentSize:NSMakeSize(420, 200)]; settle(); show("window 20 wider");
			narrow(); [table reloadDataForRowIndexes:[NSIndexSet indexSetWithIndexesInRange:NSMakeRange(0, 2)] columnIndexes:[NSIndexSet indexSetWithIndex:0]]; settle(); show("rows reloaded");

			NSMutableArray *first = [source->made mutableCopy];
			int before = 0, waiting = 0, waitingPrepared = 0;
			for (Cell *v in first) { before += v->prepared; v->prepared = 0; }
			source->preparedAtHandOut = 0; source->reused = 0;
			[table scrollRowToVisible:60]; settle();
			for (Cell *v in source->made) if (![v superview]) { waiting++; waitingPrepared += v->prepared; }
			printf("scrolled: made %lu, prepared before %d, reused %d, most calls at hand-out %d, waiting views %d with %d calls\n",
			       (unsigned long)[source->made count], before, source->reused, source->preparedAtHandOut, waiting, waitingPrepared);
			[window close];
		}
	}
	return 0;
}
