#import <UIKit/UIKit.h>
#include <stdio.h>
static NSMutableArray *sLog;
@interface V : UIView @property (copy) NSString *n; @property CGSize s; @end
@implementation V
- (void)setNeedsLayout { [sLog addObject:[NSString stringWithFormat:@"%@.layout", self.n]]; [super setNeedsLayout]; }
- (void)setNeedsUpdateConstraints { [sLog addObject:[NSString stringWithFormat:@"%@.constraints", self.n]]; [super setNeedsUpdateConstraints]; }
- (void)invalidateIntrinsicContentSize { [sLog addObject:[NSString stringWithFormat:@"%@.size", self.n]]; [super invalidateIntrinsicContentSize]; }
- (void)setNeedsDisplay { [sLog addObject:[NSString stringWithFormat:@"%@.display", self.n]]; [super setNeedsDisplay]; }
- (CGSize)intrinsicContentSize { return self.s; }
- (void)layoutSubviews { [sLog addObject:[NSString stringWithFormat:@"%@.layoutSubviews", self.n]]; [super layoutSubviews]; }
@end
static V *mk(NSString *n) { V *v = [[V alloc] initWithFrame:CGRectMake(0, 0, 100, 100)]; v.n = n; v.s = CGSizeMake(10, 10); return v; }
static void step(const char *w, V *root, void (^b)(void)) { [root layoutIfNeeded]; [sLog removeAllObjects]; b(); NSString *a = [sLog componentsJoinedByString:@" "]; BOOL need = root.layer.needsLayout; [sLog removeAllObjects]; [root layoutIfNeeded]; printf("%s: [%s] root layer needs %d; then [%s]\n", w, a.UTF8String, need, [sLog componentsJoinedByString:@" "].UTF8String); }
int main(void) { @autoreleasepool {
    sLog = [NSMutableArray new];
    V *alone = mk(@"alone"); step("alone setNeedsUpdateConstraints", alone, ^{ [alone setNeedsUpdateConstraints]; }); step("alone invalidate", alone, ^{ [alone invalidateIntrinsicContentSize]; });
    V *r = mk(@"r"), *p = mk(@"p"), *c = mk(@"c"); [r addSubview:p]; [p addSubview:c];
    step("no constraints: c setNeedsUpdateConstraints", r, ^{ [c setNeedsUpdateConstraints]; }); step("no constraints: c invalidate", r, ^{ [c invalidateIntrinsicContentSize]; });
    c.translatesAutoresizingMaskIntoConstraints = NO; NSLayoutConstraint *a = [c.leadingAnchor constraintEqualToAnchor:p.leadingAnchor constant:3], *b = [c.topAnchor constraintEqualToAnchor:p.topAnchor];
    step("activate two", r, ^{ a.active = YES; b.active = YES; });
    step("c setNeedsUpdateConstraints", r, ^{ [c setNeedsUpdateConstraints]; });
    step("c invalidate same size", r, ^{ [c invalidateIntrinsicContentSize]; });
    step("c invalidate other size", r, ^{ c.s = CGSizeMake(20, 30); [c invalidateIntrinsicContentSize]; }); printf("c width %g\n", c.frame.size.width);
    step("constant", r, ^{ a.constant = 7; });
    step("hugging", r, ^{ [c setContentHuggingPriority:900 forAxis:UILayoutConstraintAxisHorizontal]; });
    step("compression", r, ^{ [c setContentCompressionResistancePriority:900 forAxis:UILayoutConstraintAxisHorizontal]; });
    step("translates p NO", r, ^{ p.translatesAutoresizingMaskIntoConstraints = NO; });
    step("add guide", r, ^{ [p addLayoutGuide:[UILayoutGuide new]]; });
    step("deactivate", r, ^{ a.active = NO; });
    step("alone after constraints exist: setNeedsUpdateConstraints", alone, ^{ [alone setNeedsUpdateConstraints]; }); step("alone after constraints exist: invalidate", alone, ^{ [alone invalidateIntrinsicContentSize]; });
} }
