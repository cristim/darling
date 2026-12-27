#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#include <stdio.h>
static const char *d(id v) { return v == nil ? "nil" : [[[v description] stringByReplacingOccurrencesOfString: @"\n" withString: @" "] UTF8String]; }
static void get(id o, NSString *what, NSString *path) {
    @try { id v = [o valueForKeyPath: path]; printf("GET %s %s: %s (%s)\n", [what UTF8String], [path UTF8String], d(v), v ? [NSStringFromClass([v superclass]) UTF8String] : "-"); }
    @catch (NSException *e) { printf("GET %s %s: raises %s\n", [what UTF8String], [path UTF8String], [e.name UTF8String]); }
}
static void set(id o, NSString *what, NSString *path, id value) {
    @try { [o setValue: value forKeyPath: path]; printf("SET %s %s = %s ok\n", [what UTF8String], [path UTF8String], d(value)); }
    @catch (NSException *e) { printf("SET %s %s = %s: raises %s\n", [what UTF8String], [path UTF8String], d(value), [e.name UTF8String]); }
}
static CAEmitterCell *cell(NSString *name, float rate) { CAEmitterCell *c = [CAEmitterCell emitterCell]; c.name = name; c.birthRate = rate; return c; }
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    CAEmitterCell *root = cell(@"root", 1), *a = cell(@"fire", 2), *b = cell(@"smoke", 3), *c = cell(@"fire", 4), *n = cell(@"deep", 5);
    b.emitterCells = @[n];
    root.emitterCells = @[a, b, c];
    for (NSString *p in @[@"emitterCells.fire.birthRate", @"emitterCells.smoke.emitterCells.deep.birthRate", @"emitterCells.none", @"emitterCells.none.birthRate", @"emitterCells.birthRate", @"emitterCells.@count", @"emitterCells.fire.name", @"emitterCells.fire.bogus", @"name.length"]) get(root, @"root", p);
    printf("same first %d\n", [root valueForKeyPath: @"emitterCells.fire"] == a);
    set(root, @"root", @"emitterCells.fire.birthRate", @20);
    printf("a %g c %g\n", a.birthRate, c.birthRate);
    set(root, @"root", @"emitterCells.smoke.emitterCells.deep.birthRate", @50); printf("n %g\n", n.birthRate);
    set(root, @"root", @"emitterCells.none.birthRate", @1); set(root, @"root", @"emitterCells.none", b);
    CAEmitterCell *r = cell(@"water", 9); set(root, @"root", @"emitterCells.fire", r);
    printf("replaced %lu first is new %d\n", (unsigned long) root.emitterCells.count, root.emitterCells.firstObject == r);
    set(root, @"root", @"emitterCells.water", nil); printf("after nil count %lu\n", (unsigned long) root.emitterCells.count);
    CAEmitterCell *e = cell(@"e", 1);
    get(e, @"empty", @"emitterCells.fire.birthRate"); set(e, @"empty", @"emitterCells.fire.birthRate", @1); get(e, @"empty", @"emitterCells.birthRate");
    for (NSString *p in @[@"contentsRect", @"contentsRect.origin", @"contentsRect.origin.x", @"contentsRect.origin.y", @"contentsRect.size", @"contentsRect.size.width", @"contentsRect.size.height", @"contentsRect.bogus", @"contentsRect.size.bogus", @"color.red", @"position.x", @"transform.scale", @"bounds.size.width"]) get(e, @"rect", p);
    set(e, @"rect", @"contentsRect.origin.x", @0.25); set(e, @"rect", @"contentsRect.size.height", @0.5); printf("rect %s\n", [NSStringFromRect(e.contentsRect) UTF8String]);
    set(e, @"rect", @"contentsRect.origin", [NSValue valueWithPoint: NSMakePoint(.1, .2)]); set(e, @"rect", @"contentsRect.size", [NSValue valueWithSize: NSMakeSize(.3, .4)]); printf("rect %s\n", [NSStringFromRect(e.contentsRect) UTF8String]);
    set(e, @"rect", @"contentsRect.origin.x", nil); printf("rect %s\n", [NSStringFromRect(e.contentsRect) UTF8String]);
    set(e, @"rect", @"contentsRect.bogus", @1); set(e, @"rect", @"contentsRect.size.bogus", @1);
    e.style = @{@"foo": @{@"bar": @7}}; get(e, @"style", @"style.foo.bar"); get(e, @"style", @"foo.bar");
    [e setValue: @{@"k": @3} forKey: @"extra"]; get(e, @"extra", @"extra.k");
    [e setValue: @[a, b] forKey: @"others"]; get(e, @"others", @"others.smoke.birthRate"); get(e, @"others", @"others.birthRate");
    [e setValue: [NSMutableDictionary dictionaryWithObject: @1 forKey: @"k"] forKey: @"md"]; set(e, @"extra", @"md.k", @8); get(e, @"extra", @"md.k");
    [e setValue: @[a, @"text", b] forKey: @"mixed"]; get(e, @"mixed", @"mixed.smoke.birthRate"); get(e, @"mixed", @"mixed.fire.birthRate");
} return 0; }
