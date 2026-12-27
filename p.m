// The selection methods of Darling's NSTableView in a class of their own, run on the sequences of its tests.
#import <AppKit/AppKit.h>
#include <stdio.h>
#undef NS_EXTRA
#define NS_EXTRA(c, o) (o)
static NSInteger refused = -1; static int failures, changes;
@interface Table : NSObject { @public
    NSIndexSet *_selectedRowIndexes; NSMutableArray *_selectedColumns; NSMutableDictionary *_rowViews; id _headerView, _editingCell, _delegate;
    NSInteger _editedRow, _lastSelectedRow, _shiftAnchor, _shiftEnd, _keyAnchor, _keyEnd, rows; BOOL _allowsEmptySelection, multiple; }
- (BOOL) _userSelectRowIndexes: (NSIndexSet *) i byExtendingSelection: (BOOL) e lastRow: (NSInteger) r;
- (BOOL) _userSelectRowIndexes: (NSIndexSet *) i byExtendingSelection: (BOOL) e;
- (void) selectRowIndexes: (NSIndexSet *) i byExtendingSelection: (BOOL) e;
- (void) _setLastSelectedRow: (NSInteger) r; - (NSInteger) selectedRow; - (NSIndexSet *) selectedRowIndexes; - (BOOL) isRowSelected: (NSInteger) r;
- (void) _setSelectedRowIndexes: (NSIndexSet *) v announce: (BOOL) a; - (void) _setSelectedRowIndexes: (NSIndexSet *) v;
- (NSInteger) _lastRowFollowing: (NSInteger) r step: (NSInteger) s; - (void) _rememberClickFromRow: (NSInteger) a toRow: (NSInteger) e;
- (void) _moveExtensionFromRow: (NSInteger) a toRow: (NSInteger) r step: (NSInteger) s; - (NSIndexSet *) _delegateFilteredSelection: (NSIndexSet *) p;
- (void) _toggleSelectionOfRow: (NSInteger) r; - (void) _extendSelectionToRow: (NSInteger) r; - (void) _moveUp: (BOOL) u extend: (BOOL) e;
- (void) selectAll: (id) s; - (void) deselectRow: (NSInteger) r; - (NSInteger) numberOfSelectedRows; - (void) shrink;
@end
@implementation Table
- (NSInteger) numberOfRows { return rows; }
- (BOOL) allowsMultipleSelection { return multiple; } - (BOOL) allowsEmptySelection { return _allowsEmptySelection; }
- (BOOL) delegateSelectionShouldChange { return YES; } - (BOOL) delegateShouldSelectRow: (NSInteger) r { return r != refused; }
- (void) setNeedsDisplay: (BOOL) f {} - (void) noteSelectionDidChange { changes++; } - (void) scrollRowToVisible: (NSInteger) r {} - (void) _finishEditingWithTextMovement: (NSInteger) m {}
- (NSIndexSet *) selectedRowIndexes {
    return NS_EXTRA(NSTableView, self)->_selectedRowIndexes;
}

- (void) _setSelectedRowIndexes: (NSIndexSet *) value {
    [self _setSelectedRowIndexes: value announce: YES];
}

- (void) _setSelectedRowIndexes: (NSIndexSet *) value announce: (BOOL) announce {
    value = [value copy];
    [NS_EXTRA(NSTableView, self)->_selectedRowIndexes release];
    NS_EXTRA(NSTableView, self)->_selectedRowIndexes = value;

    if ([NS_EXTRA(NSTableView, self)->_selectedRowIndexes count] == 0 &&
        !NS_EXTRA(NSTableView, self)->_allowsEmptySelection &&
        [self numberOfRows] > 0) {
        [NS_EXTRA(NSTableView, self)->_selectedRowIndexes release];
        NS_EXTRA(NSTableView, self)->_selectedRowIndexes = [[NSIndexSet alloc] initWithIndex: 0];
    }

    // From here on this row stays the last one, even if the one before is selected again.
    [self _setLastSelectedRow: [self selectedRow]];

    if ([NS_EXTRA(NSTableView, self)->_selectedRowIndexes count] > 0 && [NS_EXTRA(NSTableView, self)->_selectedColumns count] > 0) {
        // selecting a row deselects the previously selected column
        [NS_EXTRA(NSTableView, self)->_selectedColumns removeAllObjects];
        [self setNeedsDisplay: YES];
        [_headerView setNeedsDisplay: YES];
    }

    for (NSNumber *key in NS_EXTRA(NSTableView, self)->_rowViews)
        [[NS_EXTRA(NSTableView, self)->_rowViews objectForKey: key]
                setSelected: [NS_EXTRA(NSTableView, self)->_selectedRowIndexes containsIndex: [key integerValue]]];

    if (announce)
        [self noteSelectionDidChange];
    else
        [self setNeedsDisplay: YES];
}

- (void) selectRowIndexes: (NSIndexSet *) indexes
        byExtendingSelection: (BOOL) extend
{
    unsigned index;
    NSIndexSet *newIndexes;
    NSInteger i, last,
    try
        ;
    BOOL changed = NO;

    // Mac OS X doesn't raise an exception if one of the indices
    // is out of range. Instead, the selection is left untouched.
    if ([indexes firstIndex] != NSNotFound &&
        ([indexes firstIndex] < 0 ||
         [indexes lastIndex] >= [self numberOfRows]))
        return;

    if (extend && [indexes count] > 0)
        [self _setLastSelectedRow: [indexes lastIndex]];

    // Selecting a row deselects all columns.
    if ([NS_EXTRA(NSTableView, self)->_selectedColumns count]) {
        [NS_EXTRA(NSTableView, self)->_selectedColumns removeAllObjects];
        [self setNeedsDisplay: YES];
        [_headerView setNeedsDisplay: YES];
        changed = YES;
    }

    if (extend) {
        NSMutableIndexSet *mutableIndexes = [[NSMutableIndexSet alloc]
                initWithIndexSet: NS_EXTRA(NSTableView, self)->_selectedRowIndexes];
        [mutableIndexes addIndexes: indexes];
        newIndexes = [[[NSIndexSet alloc] initWithIndexSet: mutableIndexes]
                autorelease];
        [mutableIndexes release];
    } else
        newIndexes = indexes;

    // Find the changed rows and mark them for redraw.
    i = [NS_EXTRA(NSTableView, self)->_selectedRowIndexes firstIndex];
    if (i == NSNotFound)
        i = [newIndexes firstIndex];
    else {
        try
            = [newIndexes firstIndex];
        if (try != NSNotFound && try < i)
            i =
            try
                ;
    }
    last = [NS_EXTRA(NSTableView, self)->_selectedRowIndexes lastIndex];
    if (last == NSNotFound)
        last = [newIndexes lastIndex];
    else {
        try
            = [newIndexes lastIndex];
        if (try != NSNotFound && try > last)
            last =
            try
                ;
    }
    if (i != NSNotFound) // If i is valid, last is valid as well.
        for (; i <= last; i++)
            if ([NS_EXTRA(NSTableView, self)->_selectedRowIndexes containsIndex: i] !=
                [newIndexes containsIndex: i]) {
                if (_editedRow == i && _editingCell != nil)
                    [self _finishEditingWithTextMovement: NSIllegalTextMovement];

                [self setNeedsDisplay: YES];
                changed = YES;
                // NSLog(@"NSTableView row %d for redraw.", i);
            }

    if (changed)
        [self _setSelectedRowIndexes: newIndexes];
}

- (NSInteger) selectedRow {
    NSIndexSet *selected = NS_EXTRA(NSTableView, self)->_selectedRowIndexes;

    if ([selected count] == 0)
        return -1;
    return [selected containsIndex: NS_EXTRA(NSTableView, self)->_lastSelectedRow] ? NS_EXTRA(NSTableView, self)->_lastSelectedRow : [selected lastIndex];
}

- (void) _setLastSelectedRow: (NSInteger) row {
    NS_EXTRA(NSTableView, self)->_lastSelectedRow = row;
}

- (void) deselectRow: (NSInteger) row {
    NSIndexSet *selectedRowIndexes = [self selectedRowIndexes];

    if ([selectedRowIndexes containsIndex: row]) {
        NSMutableIndexSet *newSelection =
                [[selectedRowIndexes mutableCopy] autorelease];

        [newSelection removeIndex: row];
        // QUIRK: the nearest selected row before it is the last selected one then, or else the nearest after it. Evidence and
        // test: see -selectedRow.
        if (row == [self selectedRow] && [newSelection count] > 0) {
            NSUInteger nearest = [newSelection indexLessThanIndex: row];
            [self _setLastSelectedRow: nearest != NSNotFound ? nearest : [newSelection firstIndex]];
        }
        [self selectRowIndexes: newSelection byExtendingSelection: NO];
    }
}

- (BOOL) isRowSelected: (NSInteger) row {
    return [NS_EXTRA(NSTableView, self)->_selectedRowIndexes containsIndex: row];
}

- (NSInteger) numberOfSelectedRows {
    return [NS_EXTRA(NSTableView, self)->_selectedRowIndexes count];
}

- (void) selectAll: sender {
    if (![self allowsMultipleSelection] || [self numberOfRows] == 0 || ![self delegateSelectionShouldChange])
        return;
    [self _userSelectRowIndexes: [NSIndexSet
                                         indexSetWithIndexesInRange:
                                                 NSMakeRange(0, [self numberOfRows])]
           byExtendingSelection: NO
                lastRow: [self numberOfRows] - 1];

    // QUIRK: it counts as an extension to the last row. Evidence and test: see -selectedRow.
    // GUESS: not if the delegate refused that row.
    if (![self isRowSelected: [self numberOfRows] - 1])
        return;
    NSInteger anchor = NS_EXTRA(NSTableView, self)->_shiftAnchor;

    NS_EXTRA(NSTableView, self)->_keyAnchor = [self isRowSelected: anchor] ? anchor : [self selectedRow];
    NS_EXTRA(NSTableView, self)->_keyEnd = NS_EXTRA(NSTableView, self)->_shiftEnd = [self numberOfRows] - 1;
}

- (NSIndexSet *) _delegateFilteredSelection: (NSIndexSet *) proposed {
    if ([_delegate respondsToSelector: @selector(tableView:selectionIndexesForProposedSelection:)]) {
        NSIndexSet *result = [_delegate tableView: self selectionIndexesForProposedSelection: proposed];

        return result != nil ? result : [NSIndexSet indexSet];
    }

    // NSOutlineView overrides delegateShouldSelectRow: to ask about the item
    NSMutableIndexSet *allowed = [[proposed mutableCopy] autorelease];

    for (NSUInteger row = [proposed firstIndex]; row != NSNotFound; row = [proposed indexGreaterThanIndex: row]) {
        if (![self delegateShouldSelectRow: row])
            [allowed removeIndex: row];
    }
    return allowed;
}

- (void) _rememberClickFromRow: (NSInteger) anchor toRow: (NSInteger) end {
    NS_EXTRA(NSTableView, self)->_shiftAnchor = anchor;
    NS_EXTRA(NSTableView, self)->_shiftEnd = end;
    NS_EXTRA(NSTableView, self)->_keyAnchor = anchor;
    NS_EXTRA(NSTableView, self)->_keyEnd = end;
}

- (void) _toggleSelectionOfRow: (NSInteger) row {
    if (![self isRowSelected: row]) {
        [self _userSelectRowIndexes: [NSIndexSet indexSetWithIndex: row] byExtendingSelection: [self allowsMultipleSelection] lastRow: row];
        if ([self isRowSelected: row])
            [self _rememberClickFromRow: row toRow: row];
    } else if ([self allowsEmptySelection] || [self numberOfSelectedRows] > 1) {
        NSMutableIndexSet *remaining = [[[self selectedRowIndexes] mutableCopy] autorelease];

        [remaining removeIndex: row];
        [self _userSelectRowIndexes: remaining byExtendingSelection: NO];

        // QUIRK: the next Shift-click starts at the selected row after this one, and replaces the rows that follow that one
        // directly. After the last selected row it is the one before. Evidence and test as above.
        NSIndexSet *current = [self selectedRowIndexes];
        if ([current count] && ![current containsIndex: row]) {
            NSUInteger anchor = [current indexGreaterThanIndex: row];
            if (anchor == NSNotFound)
                anchor = [current lastIndex];
            NSUInteger end = anchor;
            while ([current containsIndex: end + 1])
                end++;
            [self _rememberClickFromRow: anchor toRow: end];
        }
    }
}

- (void) _extendSelectionToRow: (NSInteger) row {
    NSIndexSet *current = [self selectedRowIndexes];
    BOOL wasSelected = [current containsIndex: row];
    NSInteger anchor = [current count] > 0 ? [current lastIndex] : 0;
    NSInteger end = [self _lastRowFollowing: anchor step: -1];

    if ([current containsIndex: NS_EXTRA(NSTableView, self)->_shiftAnchor]) {
        anchor = NS_EXTRA(NSTableView, self)->_shiftAnchor;
        end = NS_EXTRA(NSTableView, self)->_shiftEnd;
    }

    NSInteger step = row > anchor ? 1 : row < anchor ? -1 : 0;
    NSMutableIndexSet *rows = [[current mutableCopy] autorelease];

    [rows removeIndexesInRange: NSMakeRange(MIN(anchor, end), ABS(anchor - end) + 1)];
    if (wasSelected && step != 0)
        for (NSInteger next = row + step; next >= 0 && [rows containsIndex: next]; next += step)
            [rows removeIndex: next];
    [rows addIndexesInRange: NSMakeRange(MIN(anchor, row), ABS(anchor - row) + 1)];
    [self _userSelectRowIndexes: rows byExtendingSelection: NO lastRow: row];

    // If the delegate refused the row, this is still where the next Shift-click starts, but not the arrow keys.
    NS_EXTRA(NSTableView, self)->_shiftAnchor = anchor;
    NS_EXTRA(NSTableView, self)->_shiftEnd = wasSelected ? row : [self _lastRowFollowing: row step: step];
    if ([self isRowSelected: row]) {
        NS_EXTRA(NSTableView, self)->_keyAnchor = anchor;
        NS_EXTRA(NSTableView, self)->_keyEnd = NS_EXTRA(NSTableView, self)->_shiftEnd;
    }
}

- (NSInteger) _lastRowFollowing: (NSInteger) row step: (NSInteger) step {
    NSIndexSet *selected = [self selectedRowIndexes];

    while (step != 0 && row + step >= 0 && [selected containsIndex: row + step])
        row += step;
    return row;
}

- (BOOL) _userSelectRowIndexes: (NSIndexSet *) indexes byExtendingSelection: (BOOL) extend {
    return [self _userSelectRowIndexes: indexes byExtendingSelection: extend lastRow: -1];
}

- (BOOL) _userSelectRowIndexes: (NSIndexSet *) indexes byExtendingSelection: (BOOL) extend lastRow: (NSInteger) row {
    NSIndexSet *current = NS_EXTRA(NSTableView, self)->_selectedRowIndexes;
    NSMutableIndexSet *proposed = [[indexes mutableCopy] autorelease];

    if (extend)
        [proposed addIndexes: current];

    NSIndexSet *result = [self _delegateFilteredSelection: proposed];

    // A proposal the delegate rejected completely leaves the selection as it is
    if ([result count] == 0 && [proposed count] > 0)
        return NO;
    if (row >= 0 && [result containsIndex: row])
        [self _setLastSelectedRow: row];
    if ([result isEqualToIndexSet: current])
        return NO;
    [self selectRowIndexes: result byExtendingSelection: NO];
    return YES;
}

- (void) _moveUp: (BOOL) up extend: (BOOL) extend {
    // The delegate may change the selection.
    NSIndexSet *selected = [[NS_EXTRA(NSTableView, self)->_selectedRowIndexes retain] autorelease];
    NSInteger numberOfRows = [self numberOfRows];
    NSInteger selectedRow = [self selectedRow], step = up ? -1 : 1;
    NSInteger rowToSelect = selectedRow >= 0 ? selectedRow + step : up ? numberOfRows - 1 : 0;

    if (extend && selectedRow >= 0 && [self allowsMultipleSelection]) {
        if (![self delegateSelectionShouldChange])
            return;
        while (rowToSelect >= 0 && rowToSelect < numberOfRows &&
               [[self _delegateFilteredSelection: [NSIndexSet indexSetWithIndex: rowToSelect]] count] == 0)
            rowToSelect += step;
        if (rowToSelect >= 0 && rowToSelect < numberOfRows)
            [self _moveExtensionFromRow: selectedRow toRow: rowToSelect step: step];
        return;
    }
    rowToSelect = MAX(MIN(rowToSelect, numberOfRows - 1), 0);

    // Rows the delegate refuses are stepped over when moving without extending
    while (rowToSelect >= 0 && rowToSelect < numberOfRows) {
        NSIndexSet *proposed = [NSIndexSet indexSetWithIndex: rowToSelect];

        if (![self delegateSelectionShouldChange])
            return;

        NSIndexSet *result = [self _delegateFilteredSelection: proposed];

        if ([result count] == 0) {
            rowToSelect += up ? -1 : 1;
            continue;
        }
        if ([result containsIndex: rowToSelect])
            [self _setLastSelectedRow: rowToSelect];
        if (![result isEqualToIndexSet: selected])
            [self selectRowIndexes: result byExtendingSelection: NO];
        [self scrollRowToVisible: rowToSelect];
        break;
    }
}

- (void) _moveExtensionFromRow: (NSInteger) selectedRow toRow: (NSInteger) row step: (NSInteger) step {
    NSIndexSet *selected = [self selectedRowIndexes];
    NSInteger anchor = NS_EXTRA(NSTableView, self)->_keyAnchor, end = NS_EXTRA(NSTableView, self)->_keyEnd;

    if (![selected containsIndex: anchor] || selectedRow < MIN(anchor, end) || selectedRow > MAX(anchor, end))
        anchor = end = selectedRow;
    if ((row - anchor) * step > 0 && ![selected containsIndex: row])
        row = [self _lastRowFollowing: row step: step];

    NSMutableIndexSet *rows = [[selected mutableCopy] autorelease];

    [rows removeIndexesInRange: NSMakeRange(MIN(anchor, end), ABS(anchor - end) + 1)];
    [rows addIndexesInRange: NSMakeRange(MIN(anchor, row), ABS(anchor - row) + 1)];
    [self _userSelectRowIndexes: rows byExtendingSelection: NO lastRow: row];
    if (![self isRowSelected: row])
        return; // GUESS: a refused extension is not remembered
    NS_EXTRA(NSTableView, self)->_keyAnchor = anchor;
    NS_EXTRA(NSTableView, self)->_keyEnd = NS_EXTRA(NSTableView, self)->_shiftEnd = row;
    [self scrollRowToVisible: row];
}
- (void) shrink { NSInteger numberOfRows = rows;
    NSMutableIndexSet *selection =
            [[NS_EXTRA(NSTableView, self)->_selectedRowIndexes mutableCopy] autorelease];
    NSUInteger idx;

    while (selection != nil &&
           (idx = [selection lastIndex]) != NSNotFound &&
           (numberOfRows <= 0 || idx >= (NSUInteger) numberOfRows))
        [selection removeIndex: idx];

    /* Do not change the selection if it didnt change. _setSelectedRowIndexes
       posts a notification and doing it unnecessarily can cause performance and
       behavior problems. For example, if there is no selection in a newly
       created tableview and you post the notification indirectly with
       setDataSource:, an application which expects a non-empty selection will
       have problems.

       FIXME: investigate whether _setSelectedRowIndexes: should do this check
       or not.
      */
    // An empty selection regains row 0 once rows appear and empty selection is disallowed, unless columns are selected (macOS).
    if (selection != nil &&
        (![selection isEqualToIndexSet: NS_EXTRA(NSTableView, self)->_selectedRowIndexes] ||
         ([selection count] == 0 && !NS_EXTRA(NSTableView, self)->_allowsEmptySelection && numberOfRows > 0 &&
          [NS_EXTRA(NSTableView, self)->_selectedColumns count] == 0))) {
        // QUIRK: when the last selected row is gone, the first one takes its place. Evidence and test: see -selectedRow.
        if ([selection count] > 0 && ![selection containsIndex: [self selectedRow]])
            [self _setLastSelectedRow: [selection firstIndex]];
        [self _setSelectedRowIndexes: selection];
    }
}
@end
static Table *table;
static void click(NSInteger r) { if ([table->_selectedRowIndexes count] || YES) { [table _userSelectRowIndexes: [NSIndexSet indexSetWithIndex: r] byExtendingSelection: NO lastRow: r]; [table _rememberClickFromRow: r toRow: r]; } }
static void drag(NSInteger a, NSInteger b) { click(a); if (!table->multiple) return; for (NSInteger r = a; r != b;) { r += b > a ? 1 : -1; [table _userSelectRowIndexes: [NSIndexSet indexSetWithIndexesInRange: NSMakeRange(MIN(a, r), ABS(a - r) + 1)] byExtendingSelection: NO lastRow: r]; [table _rememberClickFromRow: a toRow: r]; } }
static BOOL steps(const char *text, BOOL last) {
    for (NSString *step in [[NSString stringWithUTF8String: text] componentsSeparatedByString: @" "]) {
        NSArray *sides = [step componentsSeparatedByString: @"="]; NSString *what = [sides objectAtIndex: 0]; NSMutableIndexSet *set = [NSMutableIndexSet indexSet];
        for (NSUInteger i = 0; i < [what length]; i++) if ([what characterAtIndex: i] >= '0' && [what characterAtIndex: i] <= '9') [set addIndex: [what characterAtIndex: i] - '0'];
        NSInteger r = [what characterAtIndex: [what length] - 1] - '0'; BOOL shift = [what rangeOfString: @"s"].length > 0;
        switch ([what characterAtIndex: 0]) {
        case 'p': case 'q': [table selectRowIndexes: set byExtendingSelection: NO]; break;
        case 'e': [table selectRowIndexes: set byExtendingSelection: YES]; break;
        case 'x': [table deselectRow: r]; break;
        case 'a': [table selectAll: nil]; break;
        case 'z': [table selectRowIndexes: [NSIndexSet indexSet] byExtendingSelection: NO]; break;
        case 'r': break;
        case 'm': { NSArray *p = [[sides objectAtIndex: 1] componentsSeparatedByString: @"/"]; NSMutableIndexSet *q = [NSMutableIndexSet indexSet]; for (NSUInteger i = 0; i < [[p objectAtIndex: 0] length]; i++) [q addIndex: [[p objectAtIndex: 0] characterAtIndex: i] - '0']; table->_lastSelectedRow = [[p objectAtIndex: 1] integerValue]; [table _setSelectedRowIndexes: q announce: NO]; break; }
        case 'n': table->rows = r; [table shrink]; break;
        case 'u': [table _moveUp: YES extend: NO]; break; case 'v': [table _moveUp: NO extend: NO]; break;
        case 'U': [table _moveUp: YES extend: YES]; break; case 'V': [table _moveUp: NO extend: YES]; break;
        case 't': [table _userSelectRowIndexes: [NSIndexSet indexSetWithIndex: r] byExtendingSelection: NO lastRow: r]; break;
        case 'd': drag([what characterAtIndex: 1] - '0', r); break;
        default: if ([what rangeOfString: @"c"].length) [table _toggleSelectionOfRow: r]; else if (shift && table->multiple) [table _extendSelectionToRow: r]; else click(r);
        }
        NSMutableString *result = [NSMutableString string]; for (NSInteger i = 0; i < 8; i++) if ([table isRowSelected: i]) [result appendFormat: @"%d", (int) i];
        if (last) [result appendFormat: @"/%d", (int) [table selectedRow]];
        if (![result isEqual: [sides objectAtIndex: 1]]) { printf("FAIL %s at %s: %s\n", text, [step UTF8String], [result UTF8String]); failures++; return NO; }
    }
    return YES;
}
static void reset(BOOL m, BOOL e) { refused = refused; table->rows = 8; table->multiple = m; table->_allowsEmptySelection = YES; [table selectRowIndexes: [NSIndexSet indexSet] byExtendingSelection: NO]; table->_allowsEmptySelection = e; changes = 0; }
static void run(BOOL m, NSInteger no, const char *text) { refused = -1; reset(m, YES); refused = no; steps(text, YES); }
static void runClicks(BOOL m, BOOL e, const char *text, int want) { reset(m, e); if (steps(text, NO) && want >= 0 && changes != want) { printf("FAIL %s: %d changes\n", text, changes); failures++; } }
int main(void) { @autoreleasepool {
        table = [[Table alloc] init]; table->_selectedRowIndexes = [[NSIndexSet alloc] init]; table->_lastSelectedRow = table->_shiftAnchor = table->_keyAnchor = table->_editedRow = -1;
        run(YES, -1, "p5=5/5 p15=15/5 p1=1/1 p15=15/1 p135=135/1");
        run(YES, -1, "p5=5/5 e1=15/1 e3=135/3 x3=15/1 x5=1/1");
        run(YES, -1, "p1=1/1 e35=135/5 e2=1235/2 x2=135/1");
        run(YES, -1, "p35=35/5 e35=35/5 e5=35/5 e3=35/3");
        run(YES, -1, "p26=26/6 x6=2/2 e4=24/4 x4=2/2");
        run(YES, -1, "1=1/1 c4=14/4 e2=124/2 x2=14/1");
        run(YES, -1, "1=1/1 c5=15/5 e3=135/3 x1=35/3");
        run(YES, -1, "a=01234567/7");
        run(YES, -1, "3=3/3 a=01234567/7");
        run(YES, -1, "p3=3/3 a=01234567/7 z=/-1");
        run(YES, -1, "p25=25/5 r=25/5");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 r=135/3");
        run(YES, -1, "3=3/3 u=2/2 u=1/1 v=2/2");
        run(YES, -1, "3=3/3 U=23/2 U=123/1 V=23/2 V=3/3 V=34/4");
        run(YES, -1, "3=3/3 V=34/4 V=345/5 U=34/4 U=3/3 U=23/2");
        run(YES, -1, "p25=25/5 u=4/4");
        run(YES, -1, "p25=25/5 v=6/6");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 u=2/2");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 v=4/4");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 U=1235/1");
        run(YES, -1, "p25=25/5 U=245/4 s0=012345/0");
        run(YES, -1, "3=3/3 V=34/4 V=345/5 s1=123/1");
        run(YES, -1, "3=3/3 U=23/2 s6=3456/6");
        run(YES, -1, "p246=246/6 x4=26/6");
        run(YES, -1, "p246=246/6 x6=24/4 x4=2/2");
        run(YES, -1, "1=1/1 c6=16/6 c5=156/5 c6=15/5 s3=1345/3");
        run(YES, -1, "1=1/1 c3=13/3 c5=135/5 c5=13/3 s0=0123/0");
        run(YES, -1, "2=2/2 c4=24/4 c5=245/5 c5=24/4 s7=24567/7");
        run(NO, -1, "p5=5/5 p1=1/1 e3=13/3");
        run(NO, -1, "3=3/3 U=2/2 V=3/3");
        run(NO, -1, "3=3/3 u=2/2 v=3/3");
        run(NO, -1, "p5=5/5 x5=/-1");
        run(YES, -1, "1=1/1 c6=16/6 c3=136/3 c1=36/3 s4=346/4");
        run(YES, -1, "6=6/6 c1=16/1 c3=136/3 c3=16/6 s4=1456/4");
        run(YES, -1, "1=1/1 c6=16/6 c3=136/3 c3=16/6 s4=1456/4");
        run(YES, -1, "5=5/5 c2=25/2 c7=257/7 c2=57/7 s4=457/4");
        run(YES, -1, "4=4/4 c6=46/6 c1=146/1 c4=16/1 s3=13456/3");
        run(YES, -1, "1=1/1 p4=4/4 s6=456/6 s2=234/2");
        run(YES, -1, "1=1/1 p25=25/5 s7=2567/7");
        run(YES, -1, "1=1/1 p25=25/5 s3=2345/3");
        run(YES, -1, "1=1/1 p25=25/5 s0=012345/0");
        run(YES, -1, "5=5/5 p25=25/5 s7=2567/7");
        run(YES, -1, "d14=1234/4 s6=123456/6 s2=12/2");
        run(YES, -1, "d41=1234/1 s6=456/6 s2=234/2");
        run(YES, -1, "d14=1234/4 s3=123/3");
        run(YES, -1, "1=1/1 c4=14/4 d56=56/6 s7=567/7");
        run(YES, -1, "3=3/3 s5=345/5 p3=3/3 s1=123/1");
        run(YES, -1, "1=1/1 c5=15/5 s3=1345/3 s7=1567/7");
        run(YES, -1, "1=1/1 c5=15/5 s3=1345/3 c3=145/5 s0=01234/0");
        run(YES, 3, "1=1/1 3=1/1 s5=1245/5");
        run(YES, 3, "1=1/1 c5=15/5 3=15/5 s6=156/6");
        run(YES, 3, "1=1/1 s5=1245/5 s4=124/4");
        run(YES, 3, "1=1/1 c3=1/1 s5=1245/5");
        run(YES, 3, "1=1/1 s3=12/1 s5=1245/5");
        run(YES, 3, "1=1/1 s3=12/1");
        run(YES, -1, "2=2/2 c5=25/5 p1=1/1 p25=25/5 s7=2567/7");
        run(YES, -1, "5=5/5 c2=25/2 p1=1/1 p25=25/5 s7=234567/7");
        run(YES, -1, "5=5/5 c2=25/2 p1=1/1 p25=25/5 V=256/6");
        run(YES, -1, "5=5/5 c2=25/2 e7=257/7 x7=25/5 s0=0125/0");
        run(YES, -1, "3=3/3 v=4/4 s6=456/6");
        run(YES, -1, "3=3/3 u=2/2 s6=23456/6");
        run(YES, -1, "1=1/1 c5=15/5 v=6/6 s2=23456/2");
        run(YES, -1, "1=1/1 c5=15/5 v=6/6 V=67/7 s2=234567/2");
        run(YES, -1, "3=3/3 t6=6/6 s4=456/4");
        run(YES, -1, "3=3/3 V=34/4 V=345/5 v=6/6 s2=23456/2");
        run(YES, -1, "p246=246/6 x2=46/6");
        run(YES, -1, "1=1/1 c4=14/4 c6=146/6 e2=1246/2 x2=146/1");
        run(YES, -1, "p246=246/6 e4=246/4 x4=26/2 x2=6/6");
        run(YES, -1, "1=1/1 c3=13/3 e1=13/1 s5=1345/5");
        run(YES, -1, "1=1/1 c3=13/3 e1=13/1 V=123/3");
        run(YES, -1, "1=1/1 c3=13/3 e1=13/1 U=013/0");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 V=1345/5");
        run(YES, -1, "1=1/1 c6=16/6 c5=156/5 c3=1356/3 V=13456/6");
        run(YES, -1, "1=1/1 c6=16/6 c5=156/5 c3=1356/3 V=13456/6 V=134567/7 U=13456/6");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 U=1235/1 V=235/2");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 U=1235/1 U=01235/0");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 s2=1235/2 s4=345/4");
        run(YES, -1, "p7=7/7 V=7/7");
        run(YES, -1, "p0=0/0 U=0/0");
        run(YES, -1, "7=7/7 U=67/6 V=7/7 V=7/7");
        run(YES, -1, "0=0/0 V=01/1 U=0/0 U=0/0");
        run(YES, -1, "V=0/0");
        run(YES, -1, "U=7/7");
        run(YES, -1, "v=0/0");
        run(YES, -1, "z=/-1 u=7/7");
        run(YES, -1, "1=1/1 r=1/1 s4=1234/4");
        run(YES, -1, "1=1/1 c5=15/5 r=15/5 s7=1567/7");
        run(YES, 3, "2=2/2 V=24/4");
        run(YES, 3, "2=2/2 V=24/4 V=245/5");
        run(YES, 3, "2=2/2 s4=24/4 V=245/5");
        run(YES, 3, "4=4/4 U=24/2");
        run(YES, 3, "4=4/4 U=24/2 U=124/1");
        run(YES, 3, "2=2/2 s1=12/1 V=2/2 V=24/4 V=245/5 V=2456/6");
        run(YES, -1, "5=5/5 c2=25/2 e7=257/7 s0=01257/0");
        run(YES, -1, "5=5/5 c2=25/2 e7=257/7 V=257/7");
        run(YES, -1, "4=4/4 c1=14/1 e6=146/6 s7=1234567/7");
        run(YES, -1, "3=3/3 s5=345/5 e7=3457/7 s1=1237/1");
        run(YES, -1, "3=3/3 s5=345/5 e0=0345/0 s1=0123/1");
        run(YES, -1, "2=2/2 c4=24/4 p2467=2467/4 s6=2456/6");
        run(YES, -1, "p135=135/5 e1=135/1 x1=35/3");
        run(YES, -1, "p2467=2467/7 e4=2467/4 x4=267/2");
        run(YES, -1, "p357=357/7 e3=357/3 x3=57/5");
        run(YES, -1, "1=1/1 c5=15/5 c3=135/3 s4=1345/4 s2=123/2");
        run(YES, -1, "1=1/1 c2=12/2 c5=125/5 c4=1245/4 s6=12456/6 s3=1234/3");
        run(YES, -1, "2=2/2 c6=26/6 c4=246/4 s5=2456/5 V=2456/6 U=245/5 U=24/4 U=234/2");
        run(YES, -1, "1=1/1 V=12/2 c5=125/5 V=1256/6 s3=12345/3");
        run(YES, -1, "1=1/1 c6=16/6 c4=146/4 U=1346/3 s7=14567/7");
        run(YES, -1, "4=4/4 V=45/5 V=456/6 s2=234/2 U=1234/1 V=234/2 V=34/3 V=4/4");
        run(YES, -1, "6=6/6 c1=16/1 c3=136/3 U=1236/1 U=01236/0 V=1236/1 s5=3456/5");
        run(YES, -1, "2=2/2 c3=23/3 c5=235/5 c3=25/5 V=256/6 s0=012345/0");
        run(YES, -1, "p13=13/3 V=134/4 V=1345/5 V=13456/6 s0=012345/0");
        run(YES, -1, "0=0/0 c2=02/2 c4=024/4 c2=04/4 U=034/3 s6=0456/6");
        run(YES, -1, "7=7/7 c5=57/5 c5=7/7 U=67/6 s7=7/7");
        run(YES, -1, "t3=3/3 V=34/4 s1=1234/1");
        run(YES, -1, "5=5/5 a=01234567/7 s2=2345/2");
        run(YES, -1, "5=5/5 a=01234567/7 V=01234567/7");
        run(YES, -1, "5=5/5 a=01234567/7 U=0123456/6");
        run(YES, -1, "3=3/3 c5=35/5 a=01234567/7 s4=45/4");
        run(YES, -1, "d25=2345/5 V=23456/6 s0=012/0");
        run(YES, -1, "d52=2345/2 U=12345/1 V=2345/2 V=345/3 s7=567/7");
        run(YES, -1, "d25=2345/5 U=234/4 U=23/3 U=2/2 U=12/1");
        run(YES, 3, "1=1/1 V=12/2 V=124/4 c6=1246/6 U=12456/4 U=12456/2 U=12456/1 s7=67/7");
        run(YES, 3, "5=5/5 c1=15/1 V=125/2 V=1245/5 s4=124/4");
        run(YES, 3, "d15=1245/5 V=12456/6 U=1245/5 U=124/4 U=12/2");
        run(YES, 3, "p3=3/3 V=4/4 s1=124/1");
        run(YES, 3, "p3=3/3 u=2/2");
        run(YES, 3, "0=0/0 a=0124567/7 U=012456/6");
        run(YES, 3, "4=4/4 s2=24/2 V=4/4 V=45/5");
        run(NO, -1, "5=5/5 U=4/4 s2=2/2 V=3/3");
        run(NO, 3, "4=4/4 U=2/2 s1=1/1 V=2/2 V=4/4");
        run(YES, 3, "4=4/4 c1=14/1 s3=124/1 s2=12/2");
        run(YES, 3, "4=4/4 c1=14/1 s3=124/1 s6=12456/6");
        run(YES, 3, "4=4/4 c2=24/2 s3=24/2 s1=12/1");
        run(YES, 3, "4=4/4 c1=14/1 s3=124/1 U=0124/0");
        run(YES, 3, "4=4/4 s3=4/4 s1=124/1");
        run(YES, 3, "4=4/4 c5=45/5 c1=145/1 s3=1245/1 s0=01/0");
        run(YES, -1, "1=1/1 c3=13/3 c6=136/6 n5=13/1");
        run(YES, -1, "1=1/1 c4=14/4 c3=134/3 c6=1346/6 n5=134/1");
        run(YES, -1, "2=2/2 c1=12/1 c4=124/4 c6=1246/6 n5=124/1");
        run(YES, -1, "1=1/1 c3=13/3 m=35/5 s0=01235/0");
        run(YES, -1, "1=1/1 c3=13/3 m=35/5 s4=345/4");
        run(YES, -1, "1=1/1 c3=13/3 m=15/5 s0=012345/0");
        run(YES, -1, "1=1/1 m=3/3 s5=345/5");
        run(YES, -1, "1=1/1 m=3/3 s0=0123/0");
        run(YES, -1, "2=2/2 c1=12/1 m=34/3 s5=45/5");
        run(YES, -1, "m=/-1 4=4/4 c3=34/3 m=12/1 s3=23/3");
        run(YES, -1, "m=/-1 3=3/3 c5=35/5 m=13/3 s0=0123/0");
        run(YES, -1, "m=/-1 1=1/1 c5=15/5 m=3/3 s2=23/2");
        run(YES, -1, "m=/-1 2=2/2 c4=24/4 c1=124/1 m=2/2 s1=12/1");
        run(YES, -1, "1=1/1 s2=12/2 m=34/4 s0=01234/0");
        run(YES, -1, "1=1/1 s2=12/2 m=34/4 s5=45/5");
        run(YES, -1, "m=/-1 3=3/3 s4=34/4 m=12/2 s3=23/3");
        run(YES, -1, "m=/-1 3=3/3 s4=34/4 m=12/2 s0=012/0");
        run(YES, -1, "0=0/0 c2=02/2 m=04/4 s5=045/5");
        run(YES, -1, "3=3/3 c1=13/1 m=15/1 s0=015/0");
        run(YES, -1, "m=/-1 m=/-1 7=7/7 c4=47/4 m=5/5 s0=012345/0");
        run(YES, -1, "m=/-1 3=3/3 c5=35/5 m=37/7 s0=01234567/0");
        refused = -1;
        refused = -1;
        runClicks(YES, YES, "1=1 o3=3 o3=3 o5=5", 3);
        runClicks(YES, NO, "1=1 o3=3 o3=3 o5=5", 3);
        runClicks(YES, YES, "3=3 s5=345 s1=123 s2=23 s6=3456 1=1", 6);
        runClicks(YES, NO, "3=3 s5=345 s1=123 s2=23 s6=3456 1=1", 6);
        runClicks(YES, YES, "s4=01234 s6=0123456", 2);
        runClicks(YES, NO, "s4=01234 s6=0123456", 2);
        runClicks(YES, YES, "1=1 c3=13 s5=1345 s4=134 cs7=1347 c4=137 s6=1367", 7);
        runClicks(YES, NO, "1=1 c3=13 s5=1345 s4=134 cs7=1347 c4=137 s6=1367", 7);
        runClicks(YES, YES, "5=5 s3=345 s1=12345 s7=567", 4);
        runClicks(YES, NO, "5=5 s3=345 s1=12345 s7=567", 4);
        runClicks(YES, YES, "1=1 c4=14 c6=146 c4=16 s2=123456", 5);
        runClicks(YES, NO, "1=1 c4=14 c6=146 c4=16 s2=123456", 5);
        runClicks(NO, YES, "1=1 c3=3 s5=5 s4=4 cs7=7 c4=4 s6=6", 7);
        runClicks(NO, NO, "1=1 c3=3 s5=5 s4=4 cs7=7 c4=4 s6=6", 7);
        runClicks(NO, YES, "1=1 o3=3 o3=3 o5=5", 3);
        runClicks(NO, NO, "1=1 o3=3 o3=3 o5=5", 3);
        runClicks(YES, YES, "c2=2 c2= c4=4", 3);
        runClicks(YES, NO, "c2=2 c2=2 c4=24", 2);
        runClicks(NO, YES, "c2=2 c2= c4=4", 3);
        runClicks(NO, NO, "c2=2 c2=2 c4=4", 2);
        runClicks(YES, YES, "1=1 c6=16 c3=136 c1=36 s4=346", 5);
        runClicks(YES, YES, "6=6 c1=16 c3=136 c3=16 s4=1456", 5);
        runClicks(YES, YES, "5=5 c2=25 c7=257 c2=57 s4=457", 5);
        runClicks(YES, YES, "4=4 c6=46 c1=146 c4=16 s3=13456", 5);
        runClicks(YES, YES, "1=1 c5=15 s3=1345 c3=145 s0=01234", 5);
        runClicks(YES, YES, "1=1 p4=4 s6=456 s2=234", -1);
        runClicks(YES, YES, "1=1 p25=25 s7=2567", -1);
        runClicks(YES, YES, "1=1 p25=25 s3=2345", -1);
        runClicks(YES, YES, "d14=1234 s6=123456 s2=12", -1);
        runClicks(YES, YES, "d41=1234 s6=456 s2=234", -1);
        runClicks(YES, YES, "1=1 c4=14 d56=56 s7=567", -1);
        refused = 3;
        runClicks(YES, YES, "1=1 s5=1245 s4=124 c3=124", -1);
        runClicks(YES, YES, "1=1 3=1 s5=1245", -1);
        runClicks(YES, YES, "1=1 c5=15 3=15 s6=156", -1);
        runClicks(YES, YES, "1=1 s3=12 s5=1245", -1);
        refused = 7;
        runClicks(YES, YES, "1=1 7=1 n5=1 s3=123", -1);
        printf("%s 157 + 36\n", failures ? "FAIL" : "PASS");
    } return failures != 0; }
