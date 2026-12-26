#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
static SEL get, set;
static int asked; static CGRect rect;
@interface Layout : UICollectionViewFlowLayout @end
@implementation Layout
- (NSArray *)layoutAttributesForElementsInRect:(CGRect)r { asked++; rect = r; return [super layoutAttributesForElementsInRect:r]; }
@end
@interface Source : NSObject <UICollectionViewDataSource> @end
@implementation Source
- (NSInteger)collectionView:(UICollectionView *)v numberOfItemsInSection:(NSInteger)s { return 100; }
- (UICollectionViewCell *)collectionView:(UICollectionView *)v cellForItemAtIndexPath:(NSIndexPath *)p { return [v dequeueReusableCellWithReuseIdentifier:@"c" forIndexPath:p]; }
@end
static CGRect visible(id v) { SEL s = sel_registerName("_visibleBounds"); return ((CGRect (*)(id, SEL))[v methodForSelector:s])(v, s); }
static void show(const char *what, UICollectionView *v)
{
	SEL can = sel_registerName("_canDeriveVisibleBoundsFromContainingScrollView"); printf("P   before layout: visible bounds %s, can derive %d\n", NSStringFromCGRect(visible(v)).UTF8String, ((BOOL (*)(id, SEL))objc_msgSend)(v, can));
	[v layoutIfNeeded]; NSArray *p = [[v indexPathsForVisibleItems] sortedArrayUsingSelector:@selector(compare:)];
	printf("P %s: %lu visible, %ld to %ld, %d questions, last rect %s, bounds %s\n", what, (unsigned long)p.count, p.count ? (long)((NSIndexPath *)p.firstObject).item : -1, p.count ? (long)((NSIndexPath *)p.lastObject).item : -1, asked, NSStringFromCGRect(rect).UTF8String, NSStringFromCGRect(v.bounds).UTF8String); asked = 0;
}
static BOOL value(id v) { return ((BOOL (*)(id, SEL))objc_msgSend)(v, get); }
static void change(id v, BOOL on) { if ([v respondsToSelector:set]) ((void (*)(id, SEL, BOOL))objc_msgSend)(v, set, on); }
static UIWindow *w; static UIScrollView *deepest;
static void nested(const char *name, BOOL on, BOOL extra, BOOL window)
{
	UIScrollView *outer = [[UIScrollView alloc] initWithFrame:CGRectMake(0, 0, 100, 200)]; outer.contentSize = CGSizeMake(100, 5000);
	Layout *l = [Layout new]; l.itemSize = CGSizeMake(100, 50); l.minimumLineSpacing = 0; l.minimumInteritemSpacing = 0;
	UICollectionView *v = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 100, 5000) collectionViewLayout:l]; static Source *s; s = s ?: [Source new]; v.dataSource = s; [v registerClass:UICollectionViewCell.class forCellWithReuseIdentifier:@"c"];
	change(v, on); UIView *parent = outer; if (extra) { parent = [[UIView alloc] initWithFrame:CGRectMake(0, 0, 100, 5000)]; [outer addSubview:parent]; } [parent addSubview:v];
	if (window) [w.rootViewController.view addSubview:outer];
	char t[200]; snprintf(t, sizeof t, "%s value %d", name, value(v)); show(t, v);
	outer.contentOffset = CGPointMake(0, 1000); snprintf(t, sizeof t, "%s scrolled, untouched", name); show(t, v);
	[v setNeedsLayout]; snprintf(t, sizeof t, "%s scrolled, needs layout", name); show(t, v);
	change(v, !on); snprintf(t, sizeof t, "%s switched to %d", name, value(v)); show(t, v); [v setNeedsLayout]; snprintf(t, sizeof t, "%s switched, needs layout", name); show(t, v);
	if (on) { change(v, YES); v.frame = CGRectMake(0, 300, 100, 5000); outer.contentOffset = CGPointZero; snprintf(t, sizeof t, "%s back on, 300 lower", name); show(t, v); outer.contentOffset = CGPointMake(0, 1000); [w layoutIfNeeded]; snprintf(t, sizeof t, "%s 300 lower, scrolled by 1000", name); show(t, v); outer.clipsToBounds = NO; [v setNeedsLayout]; snprintf(t, sizeof t, "%s not clipped", name); show(t, v); }
	[outer removeFromSuperview];
}
static void variant(int k)
{
	static const char *names[] = { "plain", "inner scrolling off", "inner scrolling off, set last", "inner in a table view", "inner in a collection view", "inner scrolling off, only vertical outer", "inner scrolling off, inner 200 high" };
	UIScrollView *outer; CGRect f = CGRectMake(0, 0, 100, 200); if (k == 3) outer = [[UITableView alloc] initWithFrame:f]; else if (k == 4) outer = [[UICollectionView alloc] initWithFrame:f collectionViewLayout:[Layout new]]; else outer = [[UIScrollView alloc] initWithFrame:f];
	outer.contentInsetAdjustmentBehavior = UIScrollViewContentInsetAdjustmentNever; [w.rootViewController.view addSubview:outer]; outer.contentSize = CGSizeMake(100, 5000);
	Layout *l = [Layout new]; l.itemSize = CGSizeMake(100, 50); l.minimumLineSpacing = 0; l.minimumInteritemSpacing = 0;
	UICollectionView *v = [[UICollectionView alloc] initWithFrame:CGRectMake(0, 0, 100, k == 6 ? 200 : 5000) collectionViewLayout:l]; static Source *s; s = s ?: [Source new]; v.dataSource = s; [v registerClass:UICollectionViewCell.class forCellWithReuseIdentifier:@"c"];
	if (k != 2) change(v, YES); if (k) v.scrollEnabled = NO; if (k == 5) { outer.alwaysBounceHorizontal = NO; outer.showsHorizontalScrollIndicator = NO; }
	[outer addSubview:v]; if (k == 2) change(v, YES);
	char t[200]; snprintf(t, sizeof t, "%s: first", names[k]); show(t, v);
	outer.contentOffset = CGPointMake(0, 1000); snprintf(t, sizeof t, "%s: scrolled", names[k]); show(t, v); [v setNeedsLayout]; snprintf(t, sizeof t, "%s: scrolled, needs layout", names[k]); show(t, v);
	change(v, NO); snprintf(t, sizeof t, "%s: off", names[k]); show(t, v); [v setNeedsLayout]; snprintf(t, sizeof t, "%s: off, needs layout", names[k]); show(t, v);
	[outer removeFromSuperview];
}
@interface App : UIResponder <UIApplicationDelegate> @property (strong) UIWindow *window; @end
@implementation App
- (BOOL)application:(UIApplication *)a didFinishLaunchingWithOptions:(NSDictionary *)o
{
	w = self.window = [[UIWindow alloc] initWithFrame:CGRectMake(0, 0, 400, 300)]; w.rootViewController = [UIViewController new]; [w makeKeyAndVisible];
	dispatch_after(dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC), dispatch_get_main_queue(), ^{
		@try { for (int k = 0; k < 7; k++) variant(k); } @catch (NSException *e) { printf("P raised %s %s\n", e.name.UTF8String, e.reason.UTF8String); }
		printf("P done\n"); exit(0); });
	return YES;
}
@end
int main(int argc, char **argv) { @autoreleasepool {
	setvbuf(stdout, NULL, _IONBF, 0); get = sel_registerName("_shouldDeriveVisibleBoundsFromContainingScrollView"); set = sel_registerName("_setShouldDeriveVisibleBoundsFromContainingScrollView:");
	for (Class c in @[UIView.class, UIScrollView.class, UITableView.class, UICollectionView.class]) { Method m = class_getInstanceMethod(c, get), n = class_getInstanceMethod(c, set); printf("P %s: get %s, set %s\n", class_getName(c), m ? method_getTypeEncoding(m) : "none", n ? method_getTypeEncoding(n) : "none"); }
	unsigned count; Method *m = class_copyMethodList(UICollectionView.class, &count); for (unsigned i = 0; i < count; i++) if (strcasestr(sel_getName(method_getName(m[i])), "visibleBounds")) printf("P method %s %s\n", sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i])); free(m);
	return UIApplicationMain(argc, argv, nil, @"App"); } }
