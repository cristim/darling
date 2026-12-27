// Dynamic properties of a CALayer subclass: types, defaults, copies, notifications, actions. Public API; numbers and our own names only.
#import <AppKit/AppKit.h>
#import <QuartzCore/QuartzCore.h>
#import <objc/runtime.h>
#include <stdio.h>
typedef struct { int a; double b; } Pair;
static int trace, quiet;
@interface Dyn : CALayer
@property char c; @property unsigned char uc; @property short s; @property unsigned short us; @property int i; @property unsigned int ui; @property long l; @property unsigned long ul; @property long long ll; @property float f; @property double d; @property BOOL b; @property (nonatomic) bool cb;
@property CGPoint point; @property CGSize size; @property CGRect rect; @property CATransform3D t3; @property CGAffineTransform affine; @property NSRange range; @property Pair pair;
@property (retain) id kept; @property (copy) id copied; @property (assign) id assigned; @property CGColorRef color; @property void *pointer; @property SEL sel; @property Class cls; @property const char *text;
@property (getter=isOn, setter=turnOn:) BOOL on; @property (readonly) double fixed; @property double needy; @property double defaulted; @property (copy) NSString *word; @property double overridden;
@end
@implementation Dyn
@dynamic c,uc,s,us,i,ui,l,ul,ll,f,d,b,cb,point,size,rect,t3,affine,range,pair,kept,copied,assigned,color,pointer,sel,cls,text,on,fixed,needy,defaulted,word,overridden;
+ (BOOL)needsDisplayForKey:(NSString *)k { if ([k isEqualToString:@"needy"]) return YES; return [super needsDisplayForKey:k]; }
+ (id)defaultValueForKey:(NSString *)k { if ([k isEqualToString:@"defaulted"]) return @7.5; if ([k isEqualToString:@"word"]) return @"four"; if ([k isEqualToString:@"rect"]) return [NSValue valueWithRect:NSMakeRect(1,2,3,4)]; return [super defaultValueForKey:k]; }
- (id<CAAction>)actionForKey:(NSString *)k { if (trace) printf("  actionForKey %s, value now %.2f\n", k.UTF8String, [[self valueForKey:@"d"] doubleValue]); return [super actionForKey:k]; }
- (void)willChangeValueForKey:(NSString *)k { if (trace) printf("  will %s\n", k.UTF8String); [super willChangeValueForKey:k]; }
- (void)didChangeValueForKey:(NSString *)k { if (trace) printf("  did %s\n", k.UTF8String); [super didChangeValueForKey:k]; }
- (void)setValue:(id)v forKey:(NSString *)k { if (trace) printf("  setValue:forKey: %s\n", k.UTF8String); [super setValue:v forKey:k]; }
- (id)valueForUndefinedKey:(NSString *)k { if (trace) printf("  valueForUndefinedKey: %s\n", k.UTF8String); return [super valueForUndefinedKey:k]; }
@end
@interface Watch : NSObject @end
@implementation Watch - (void)observeValueForKeyPath:(NSString *)k ofObject:(id)o change:(NSDictionary *)c context:(void *)x { printf("  observed %s: old %d new %d\n", k.UTF8String, c[NSKeyValueChangeOldKey] != nil, c[NSKeyValueChangeNewKey] != nil); } @end
@interface Key : NSObject <NSCopying> { @public int copies; } @end static int made; @implementation Key - (id)copyWithZone:(NSZone *)z { made++; return [Key new]; } @end
#define TRY(n, ...) @try { __VA_ARGS__; } @catch (NSException *e) { printf("%-22s raised %s\n", n, e.name.UTF8String); }
#define NUM(p, v) TRY(#p, { double was = l.p; l.p = v; id k = [l valueForKey:@#p]; printf("%-22s unset %.3f set %.3f kvc %.3f type %s\n", #p, was, (double)l.p, [k doubleValue], [k isKindOfClass:[NSNumber class]] ? [k objCType] : "-"); })
int main(void) { @autoreleasepool {
  setvbuf(stdout,NULL,_IOLBF,0); [NSApplication sharedApplication]; Dyn *l = [Dyn layer];
  printf("instance has method %d, responds %d, class method list has it %d\n", class_getInstanceMethod([Dyn class],@selector(d)) != NULL, [l respondsToSelector:@selector(d)], [Dyn instancesRespondToSelector:@selector(setD:)]);
  NUM(c,5) NUM(uc,200) NUM(s,-300) NUM(us,60000) NUM(i,-70000) NUM(ui,4e9) NUM(l,-5e9) NUM(ul,5e9) NUM(ll,-6e9) NUM(f,1.25f) NUM(d,2.5) NUM(b,1) NUM(cb,1)
  TRY("on", printf("on %d", l.isOn); l.on = YES; printf(" -> %d kvc %d\n", l.isOn, [[l valueForKey:@"on"] boolValue]))
  TRY("point", CGPoint p = l.point; printf("point %.1f %.1f", p.x,p.y); l.point = CGPointMake(3,4); p = l.point; printf(" -> %.1f %.1f kvc %s\n", p.x,p.y,[[l valueForKey:@"point"] objCType]))
  TRY("size", l.size = CGSizeMake(3,4); CGSize p = l.size; printf("size -> %.1f %.1f\n", p.width,p.height))
  TRY("rect", CGRect p = l.rect; printf("rect default %.1f %.1f %.1f %.1f", p.origin.x,p.origin.y,p.size.width,p.size.height); l.rect = CGRectMake(5,6,7,8); p = l.rect; printf(" -> %.1f %.1f %.1f %.1f\n", p.origin.x,p.origin.y,p.size.width,p.size.height))
  TRY("t3", CATransform3D t = l.t3; printf("t3 unset m11 %.1f m44 %.1f", t.m11, t.m44); l.t3 = CATransform3DMakeScale(2,3,4); t = l.t3; printf(" -> %.1f %.1f %.1f %.1f\n", t.m11,t.m22,t.m33,t.m44))
  TRY("affine", CGAffineTransform t = l.affine; printf("affine unset a %.1f d %.1f\n", t.a, t.d); l.affine = CGAffineTransformMakeScale(2,3); t = l.affine; printf("affine -> %.1f %.1f\n", t.a, t.d))
  TRY("range", l.range = NSMakeRange(3,4); printf("range -> %lu %lu\n", (unsigned long)l.range.location, (unsigned long)l.range.length))
  TRY("pair", Pair q = {3,4.5}; l.pair = q; q = l.pair; printf("pair -> %d %.1f\n", q.a, q.b))
  Key *k = [Key new]; NSUInteger r0 = k.retainCount; TRY("kept", l.kept = k; printf("kept same %d retained +%ld copies %d\n", l.kept == k, (long)(k.retainCount - r0), made))
  made = 0; TRY("copied", l.copied = k; printf("copied same %d copies %d\n", l.copied == k, made)) r0 = k.retainCount; TRY("assigned", l.assigned = k; printf("assigned same %d retained +%ld\n", l.assigned == k, (long)(k.retainCount - r0)))
  CGColorRef co = CGColorCreateSRGB(1,0,0,1); TRY("color", l.color = co; printf("color same %d count %ld, kvc same %d\n", l.color == co, (long)CFGetRetainCount(co), [l valueForKey:@"color"] == (id)co); l.color = NULL; printf("color cleared %d\n", l.color == NULL))
  TRY("pointer", l.pointer = (void *)&l; printf("pointer same %d\n", l.pointer == (void *)&l)) TRY("sel", l.sel = @selector(display); printf("sel same %d\n", l.sel == @selector(display))) TRY("cls", l.cls = [Key class]; printf("cls same %d\n", l.cls == [Key class])) TRY("text", l.text = "abc"; printf("text set %d\n", l.text != NULL))
  TRY("fixed", printf("fixed %.1f responds to setter %d\n", l.fixed, [l respondsToSelector:NSSelectorFromString(@"setFixed:")]); [l setValue:@3 forKey:@"fixed"]; printf("fixed by kvc %.1f\n", l.fixed))
  printf("defaulted %.2f word length %lu kvc %d\n", l.defaulted, (unsigned long)l.word.length, [l valueForKey:@"defaulted"] != nil); l.defaulted = 1; TRY("nil", [l setValue:nil forKey:@"defaulted"]; printf("after nil by kvc %.2f\n", l.defaulted)) l.word = nil; printf("word after nil: %d\n", l.word == nil);
  printf("kvc of unset number: %d, unset object %d\n", [[Dyn layer] valueForKey:@"d"] != nil, [[Dyn layer] valueForKey:@"kept"] != nil); TRY("string into number", [l setValue:@"12" forKey:@"d"]; printf("string into number: %.1f\n", l.d))
  l.d = 2; Dyn *m = [[Dyn alloc] initWithLayer:l]; printf("copy: d %.1f point %.1f kept same %d word nil %d defaulted %.1f\n", m.d, m.point.x, m.kept == l.kept, m.word == nil, m.defaulted); l.d = 9; printf("copy after change %.1f\n", m.d);
  [l setValue:@5 forKey:@"undeclared"]; m = [[Dyn alloc] initWithLayer:l]; printf("undeclared copied %d\n", [m valueForKey:@"undeclared"] != nil);
  NSData *data = [NSKeyedArchiver archivedDataWithRootObject:l requiringSecureCoding:NO error:NULL]; TRY("archive", NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingFromData:data error:NULL]; u.requiresSecureCoding = NO; Dyn *a = [u decodeObjectForKey:NSKeyedArchiveRootObjectKey]; printf("archived: is Dyn %d d %.1f\n", [a isKindOfClass:[Dyn class]], a.d))
  l = [Dyn layer]; l.needy = 0; printf("needy set to its value: %d\n", l.needsDisplay); l.needy = 1; printf("needy changed: %d\n", l.needsDisplay); l = [Dyn layer]; [l setValue:@3 forKey:@"needy"]; printf("needy by kvc: %d\n", l.needsDisplay); l = [Dyn layer]; l.d = 4; printf("other: %d\n", l.needsDisplay);
  trace = 1; printf("set d\n"); l.d = 5; printf("set d again\n"); l.d = 5; printf("kvc set d\n"); [l setValue:@6 forKey:@"d"]; printf("read\n"); (void)l.d; printf("kvc read\n"); (void)[l valueForKey:@"d"]; printf("set object\n"); l.kept = @1; trace = 0;
  Watch *w = [Watch new]; [l addObserver:w forKeyPath:@"d" options:NSKeyValueObservingOptionNew|NSKeyValueObservingOptionOld context:NULL]; printf("observed set\n"); l.d = 8; printf("observed kvc\n"); [l setValue:@9 forKey:@"d"]; [l removeObserver:w forKeyPath:@"d"];
  NSWindow *win = [[NSWindow alloc] initWithContentRect:NSMakeRect(0,0,200,200) styleMask:NSWindowStyleMaskBorderless backing:NSBackingStoreBuffered defer:NO]; NSView *v = [[NSView alloc] initWithFrame:NSMakeRect(0,0,200,200)]; CALayer *root = [CALayer layer]; v.layer = root; v.wantsLayer = YES; win.contentView = v; [win orderFront:nil]; [root addSublayer:l]; [CATransaction flush];
  trace = 1; printf("in a window: set d\n"); l.d = 10; printf("same value\n"); l.d = 10; trace = 0; printf("animations %lu for d %d\n", (unsigned long)l.animationKeys.count, [l animationForKey:@"d"] != nil); l.kept = @2; l.on = NO; printf("for kept %d for on %d\n", [l animationForKey:@"kept"] != nil, [l animationForKey:@"on"] != nil);
  printf("LASTLINE\n");
} return 0; }
