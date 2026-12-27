// Key paths that go through named sublayers and named emitter cells. Public API only.
#import <Cocoa/Cocoa.h>
#import <QuartzCore/QuartzCore.h>
static NSString *d(id o) { return o ? [[NSString stringWithFormat: @"%@", o] stringByReplacingOccurrencesOfString: @"\n" withString: @" "] : @"nil"; }
#define G(o, p) @try { printf("get %s %s: %s\n", #o, [p UTF8String], [d([o valueForKeyPath: p]) UTF8String]); } @catch (NSException *q) { printf("get %s %s raises %s\n", #o, [p UTF8String], [q.name UTF8String]); }
#define S(o, p, v) @try { [o setValue: v forKeyPath: p]; printf("set %s %s ok\n", #o, [p UTF8String]); } @catch (NSException *q) { printf("set %s %s raises %s\n", #o, [p UTF8String], [q.name UTF8String]); }
#define K(o, k) @try { printf("key %s %s: %s\n", #o, [k UTF8String], [d([o valueForKey: k]) UTF8String]); } @catch (NSException *q) { printf("key %s %s raises %s\n", #o, [k UTF8String], [q.name UTF8String]); }
int main(void) { @autoreleasepool { setvbuf(stdout, NULL, _IONBF, 0);
	CALayer *l = [CALayer layer], *a = [CALayer layer], *b = [CALayer layer], *a2 = [CALayer layer], *c = [CALayer layer], *m = [CALayer layer];
	a.name = @"a"; b.name = @"b"; a2.name = @"a"; c.name = @"c"; a.opacity = .5; b.opacity = .25; a2.opacity = .75; [b addSublayer: c]; l.sublayers = @[a, b, a2]; m.name = @"m"; l.mask = m;
	G(l, @"sublayers.a.opacity"); S(l, @"sublayers.a.opacity", @.125); printf("a %g a2 %g\n", a.opacity, a2.opacity);
	G(l, @"sublayers.none"); G(l, @"sublayers.none.opacity"); S(l, @"sublayers.none.opacity", @1);
	G(l, @"sublayers.opacity"); S(l, @"sublayers.opacity", @.5); printf("after sublayers.opacity: a %g b %g\n", a.opacity, b.opacity);
	S(l, @"sublayers.b.sublayers.c.position.x", @7); printf("c position %g\n", c.position.x); G(l, @"sublayers.b.sublayers.c.position.x"); S(l, @"sublayers.a.transform.scale", @2); printf("a scale %g\n", a.transform.m11);
	G(l, @"sublayers.@count"); G(l, @"mask.name"); S(l, @"mask.position.y", @3); printf("mask y %g\n", m.position.y);
	NSArray *subs = l.sublayers; K(subs, @"a"); K(subs, @"name"); K(subs, @"none"); G(subs, @"b.opacity"); printf("plain array: "); NSArray *plain = @[a, b]; K(plain, @"a"); G(plain, @"b.opacity");
	NSArray *copy = [subs copy]; K(copy, @"a");
	CALayer *n = [CALayer layer]; n.name = @"opacity"; [l addSublayer: n]; G(l, @"sublayers.opacity");
	[l setValue: @[a] forKey: @"mine"]; G(l, @"mine.a"); G([CALayer layer], @"sublayers.a.opacity"); S([CALayer layer], @"sublayers.a.opacity", @1);
	a.filters = nil; CIFilter *blur = [CIFilter filterWithName: @"CIGaussianBlur"]; blur.name = @"blur"; [blur setDefaults]; a.filters = @[blur]; G(a, @"filters.blur.inputRadius"); S(a, @"filters.blur.inputRadius", @4); G(a, @"filters.blur.inputRadius"); printf("own filter %s\n", [d([blur valueForKey: @"inputRadius"]) UTF8String]);
	CAEmitterLayer *e = [CAEmitterLayer layer]; CAEmitterCell *f = [CAEmitterCell emitterCell], *g = [CAEmitterCell emitterCell]; f.name = @"fire"; g.name = @"fire"; f.birthRate = 1; g.birthRate = 2; e.emitterCells = @[f, g];
	G(e, @"emitterCells.fire.birthRate"); S(e, @"emitterCells.fire.birthRate", @5); printf("fire %g %g\n", f.birthRate, g.birthRate); G(e, @"emitterCells.birthRate"); G(e, @"emitterCells.@count"); K(e.emitterCells, @"fire"); K(e.emitterCells, @"name"); G(e, @"emitterCells.fire.contentsRect.size.width"); S(e, @"emitterCells.fire.contentsRect.size.width", @.5); printf("width %g\n", f.contentsRect.size.width);
	CABasicAnimation *anim = [CABasicAnimation animationWithKeyPath: @"sublayers.a.opacity"]; anim.toValue = @1; [l addAnimation: anim forKey: @"x"]; printf("animation added %d\n", [l animationForKey: @"x"] != nil);
	printf("classes: sublayers mutable %d, equal %d\n", [subs isKindOfClass: NSMutableArray.class], [subs isEqual: @[a, b, a2]]);
	printf("DONE\n"); return 0; } }
