// Public AppKit API only: does an ordinary NSLayoutGuide keep a size of at least zero?
#import <AppKit/AppKit.h>
#define R(r) [NSStringFromRect(r) UTF8String]
static NSLayoutGuide *inset(NSView *v, CGFloat t, CGFloat l, CGFloat b, CGFloat r)
{
    NSLayoutGuide *g = [NSLayoutGuide new]; [v addLayoutGuide: g];
    [NSLayoutConstraint activateConstraints: @[[g.topAnchor constraintEqualToAnchor: v.topAnchor constant: t], [g.leftAnchor constraintEqualToAnchor: v.leftAnchor constant: l],
        [v.bottomAnchor constraintEqualToAnchor: g.bottomAnchor constant: b], [v.rightAnchor constraintEqualToAnchor: g.rightAnchor constant: r]]];
    return g;
}
int main(void)
{
    @autoreleasepool {
        setvbuf(stdout, NULL, _IONBF, 0); dup2(1, 2);
        [NSApplication sharedApplication];
        NSView *p = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 300, 200)];
        NSView *z = [[NSView alloc] initWithFrame: NSZeroRect]; [p addSubview: z];
        NSLayoutGuide *g = inset(z, 10, 20, 30, 40); [p layoutSubtreeIfNeeded];
        printf("G1 autoresizing view=%s guide=%s\n", R(z.frame), R(g.frame));
        NSView *f = [NSView new]; f.translatesAutoresizingMaskIntoConstraints = NO; [p addSubview: f];
        [f.leftAnchor constraintEqualToAnchor: p.leftAnchor].active = YES; [f.topAnchor constraintEqualToAnchor: p.topAnchor].active = YES;
        g = inset(f, 10, 20, 30, 40);
        printf("G2 fitting=%s\n", [NSStringFromSize(f.fittingSize) UTF8String]);
        [p layoutSubtreeIfNeeded]; printf("G2 floating view=%s guide=%s\n", R(f.frame), R(g.frame));
        // Two guides in a row, the first without a width: which way does the free width go?
        NSView *h = [[NSView alloc] initWithFrame: NSMakeRect(0, 0, 100, 50)]; [p addSubview: h];
        NSLayoutGuide *a = [NSLayoutGuide new], *b = [NSLayoutGuide new]; [h addLayoutGuide: a]; [h addLayoutGuide: b];
        [NSLayoutConstraint activateConstraints: @[[a.leftAnchor constraintEqualToAnchor: h.leftAnchor], [b.leftAnchor constraintEqualToAnchor: a.rightAnchor],
            [b.rightAnchor constraintEqualToAnchor: h.rightAnchor], [b.widthAnchor constraintEqualToConstant: 140], [a.topAnchor constraintEqualToAnchor: h.topAnchor], [a.bottomAnchor constraintEqualToAnchor: h.bottomAnchor]]];
        [p layoutSubtreeIfNeeded]; printf("G3 row a=%s b=%s\n", R(a.frame), R(b.frame));
        // A guide with only an origin.
        NSLayoutGuide *o = [NSLayoutGuide new]; [h addLayoutGuide: o];
        [o.leftAnchor constraintEqualToAnchor: h.leftAnchor constant: 5].active = YES; [o.topAnchor constraintEqualToAnchor: h.topAnchor constant: 5].active = YES;
        [p layoutSubtreeIfNeeded]; printf("G4 origin only=%s ambiguous=%d\n", R(o.frame), o.hasAmbiguousLayout);
        NSLayoutGuide *n = [NSLayoutGuide new]; [h addLayoutGuide: n]; [p layoutSubtreeIfNeeded]; printf("G5 free=%s\n", R(n.frame));
        // Only a right edge: a negative size would show here.
        NSLayoutGuide *e = [NSLayoutGuide new]; [h addLayoutGuide: e]; [e.rightAnchor constraintEqualToAnchor: h.rightAnchor].active = YES; [e.leftAnchor constraintLessThanOrEqualToAnchor: h.rightAnchor constant: 30].active = YES;
        [p layoutSubtreeIfNeeded]; printf("G6 right only=%s\n", R(e.frame));
    }
    return 0;
}
