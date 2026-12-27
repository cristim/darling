#import <AppKit/AppKit.h>
#include <stdio.h>
@interface Item : NSCollectionViewItem @end
@implementation Item
- (void) loadView { self.view = [[[NSView alloc] initWithFrame: NSMakeRect(0,0,10,10)] autorelease]; }
@end
static int calls, deselects, selects;
@interface Del : NSObject <NSCollectionViewDelegate> @end
@implementation Del
- (void) collectionView: (NSCollectionView *) v didSelectItemsAtIndexPaths: (NSSet *) p { selects++; }
- (void) collectionView: (NSCollectionView *) v didDeselectItemsAtIndexPaths: (NSSet *) p { deselects++; }
@end
static NSCollectionView *makeView(void) {
    NSWindow *w = [[NSWindow alloc] initWithContentRect: NSMakeRect(0,0,300,300) styleMask: NSWindowStyleMaskBorderless backing: NSBackingStoreBuffered defer: NO];
    NSScrollView *s = [[NSScrollView alloc] initWithFrame: NSMakeRect(0,0,300,300)];
    NSCollectionView *v = [[NSCollectionView alloc] initWithFrame: NSMakeRect(0,0,300,300)];
    NSCollectionViewFlowLayout *l = [NSCollectionViewFlowLayout new];
    l.itemSize = NSMakeSize(80,30);
    v.collectionViewLayout = l;
    [v registerClass: [Item class] forItemWithIdentifier: @"item"];
    v.selectable = YES; v.allowsMultipleSelection = YES;
    v.delegate = [Del new];
    s.documentView = v; [w.contentView addSubview: s];
    return v;
}
static id snap(NSArray *sections, NSArray *items) {
    id s = [NSClassFromString(@"NSDiffableDataSourceSnapshot") new];
    int i = 0;
    for (id sec in sections) { [s appendSectionsWithIdentifiers: @[sec]]; [s appendItemsWithIdentifiers: items[i++] intoSectionWithIdentifier: sec]; }
    return s;
}
static NSString *sel(NSCollectionView *v) {
    NSMutableArray *a = [NSMutableArray array];
    for (NSIndexPath *p in [v.selectionIndexPaths.allObjects sortedArrayUsingSelector: @selector(compare:)]) [a addObject: [NSString stringWithFormat: @"%ld.%ld", (long)p.section, (long)p.item]];
    return [a componentsJoinedByString: @","];
}
#define TRY(label, ...) @try { __VA_ARGS__; } @catch (NSException *e) { printf(label " threw %s\n", e.name.UTF8String); }
int main(void) {
    [NSApplication sharedApplication];
    NSCollectionView *v = makeView();
    __block BOOL giveNil = NO;
    NSCollectionViewDiffableDataSource *d = [[NSCollectionViewDiffableDataSource alloc] initWithCollectionView: v itemProvider: ^NSCollectionViewItem *(NSCollectionView *cv, NSIndexPath *p, id ident) {
        calls++; if (giveNil) return nil; return [cv makeItemWithIdentifier: @"item" forIndexPath: p];
    }];
    printf("isDataSource %d conforms %d\n", v.dataSource == (id)d, [d conformsToProtocol: @protocol(NSCollectionViewDataSource)]);
    printf("responds sections %d supp %d provider nil %d\n", [d respondsToSelector: @selector(numberOfSectionsInCollectionView:)], [d respondsToSelector: @selector(collectionView:viewForSupplementaryElementOfKind:atIndexPath:)], d.supplementaryViewProvider == nil);
    id s0 = [d snapshot];
    printf("initial snapshot nil %d sections %ld view sections %ld\n", s0 == nil, (long)[s0 numberOfSections], (long)v.numberOfSections);
    id s = snap(@[@"A", @"B"], @[@[@"a", @"b", @"c"], @[@"d"]]);
    TRY("apply", [d applySnapshot: s animatingDifferences: NO]);
    printf("after apply view sections %ld items %ld calls %d\n", (long)v.numberOfSections, (long)[v numberOfItemsInSection: 0], calls);
    [v layoutSubtreeIfNeeded];
    printf("after layout calls %d visible %lu\n", calls, (unsigned long)v.visibleItems.count);
    printf("snapshot copy distinct %d %d\n", [d snapshot] != s, [d snapshot] != [d snapshot]);
    [s appendItemsWithIdentifiers: @[@"late"]];
    printf("mutating applied affects %d\n", [[d snapshot] numberOfItems] != 4);
    printf("ident 0.1 b %d path d %ld.%ld\n", [[d itemIdentifierForIndexPath: [NSIndexPath indexPathForItem: 1 inSection: 0]] isEqual: @"b"], (long)[[d indexPathForItemIdentifier: @"d"] section], (long)[[d indexPathForItemIdentifier: @"d"] item]);
    TRY("oob", printf("oob item nil %d section nil %d unknown nil %d\n", [d itemIdentifierForIndexPath: [NSIndexPath indexPathForItem: 9 inSection: 0]] == nil, [d itemIdentifierForIndexPath: [NSIndexPath indexPathForItem: 0 inSection: 9]] == nil, [d indexPathForItemIdentifier: @"zz"] == nil));
    TRY("nilpath", printf("nil path nil %d\n", [d itemIdentifierForIndexPath: nil] == nil));
    TRY("dsunknown", printf("ds count unknown section %ld\n", (long)[(id)d collectionView: v numberOfItemsInSection: 9]));
    for (int anim = 0; anim < 2; anim++) {
        printf("-- anim %d\n", anim);
        [d applySnapshot: snap(@[@"A", @"B"], @[@[@"a", @"b", @"c"], @[@"d"]]) animatingDifferences: NO];
        [v layoutSubtreeIfNeeded];
        v.selectionIndexPaths = [NSSet set];
        [v selectItemsAtIndexPaths: [NSSet setWithObject: [NSIndexPath indexPathForItem: 1 inSection: 0]] scrollPosition: 0];
        NSCollectionViewItem *ib = [v itemAtIndexPath: [NSIndexPath indexPathForItem: 1 inSection: 0]];
        calls = selects = deselects = 0;
        [d applySnapshot: snap(@[@"A", @"B"], @[@[@"a", @"b", @"c"], @[@"d"]]) animatingDifferences: anim];
        [v layoutSubtreeIfNeeded];
        printf("same: sel [%s] calls %d sameitem %d\n", sel(v).UTF8String, calls, [v itemAtIndexPath: [NSIndexPath indexPathForItem: 1 inSection: 0]] == ib);
        calls = 0;
        [d applySnapshot: snap(@[@"A", @"B"], @[@[@"new", @"a", @"b", @"c"], @[@"d"]]) animatingDifferences: anim];
        [v layoutSubtreeIfNeeded];
        [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1]];
        printf("insert before: sel [%s] calls %d sameitem %d selects %d deselects %d\n", sel(v).UTF8String, calls, [v itemAtIndexPath: [NSIndexPath indexPathForItem: 2 inSection: 0]] == ib, selects, deselects);
        [d applySnapshot: snap(@[@"B", @"A"], @[@[@"d", @"b"], @[@"new", @"a", @"c"]]) animatingDifferences: anim];
        [v layoutSubtreeIfNeeded];
        [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1]];
        printf("moved to other section: sel [%s]\n", sel(v).UTF8String);
        [v selectItemsAtIndexPaths: [NSSet setWithObject: [NSIndexPath indexPathForItem: 0 inSection: 0]] scrollPosition: 0];
        [d applySnapshot: snap(@[@"B", @"A"], @[@[@"b"], @[@"new", @"a", @"c"]]) animatingDifferences: anim];
        [v layoutSubtreeIfNeeded];
        [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1]];
        printf("delete selected: sel [%s] deselects %d items %ld\n", sel(v).UTF8String, deselects, (long)[v numberOfItemsInSection: 0]);
        id r = [d snapshot]; [r reloadItemsWithIdentifiers: @[@"b"]]; calls = 0;
        [d applySnapshot: r animatingDifferences: anim];
        [v layoutSubtreeIfNeeded];
        printf("reload b: calls %d sel [%s]\n", calls, sel(v).UTF8String);
    }
    TRY("applynil", [d applySnapshot: nil animatingDifferences: NO]; printf("applynil items %ld\n", (long)[[d snapshot] numberOfItems]));
    giveNil = YES;
    TRY("nilitem", [d applySnapshot: snap(@[@"N"], @[@[@"n"]]) animatingDifferences: NO]; [v layoutSubtreeIfNeeded]; printf("nil item accepted\n"));
    giveNil = NO;
    NSCollectionView *v2 = makeView();
    NSCollectionViewDiffableDataSource *d2 = [[NSCollectionViewDiffableDataSource alloc] initWithCollectionView: v2 itemProvider: ^NSCollectionViewItem *(NSCollectionView *cv, NSIndexPath *p, id ident) { return [cv makeItemWithIdentifier: @"item" forIndexPath: p]; }];
    dispatch_semaphore_t sem = dispatch_semaphore_create(0);
    dispatch_async(dispatch_get_global_queue(0, 0), ^{ [d2 applySnapshot: snap(@[@"A"], @[@[@"a"]]) animatingDifferences: NO]; dispatch_semaphore_signal(sem); });
    long t = dispatch_semaphore_wait(sem, dispatch_time(DISPATCH_TIME_NOW, 3 * NSEC_PER_SEC));
    printf("background apply returns with main blocked %d\n", t == 0);
    [[NSRunLoop currentRunLoop] runUntilDate: [NSDate dateWithTimeIntervalSinceNow: 1]];
    printf("background applied items %ld view %ld\n", (long)[[d2 snapshot] numberOfItems], (long)[v2 numberOfSections]);
    return 0;
}
