#import <Foundation/Foundation.h>
#import <QuartzCore/QuartzCore.h>
@protocol Marker
@end
@interface Plain : NSObject
@end
@implementation Plain
@end
@interface Coded : NSObject <NSCoding, Marker>
@end
@implementation Coded
- (void) encodeWithCoder: (NSCoder *) c {}
- (id) initWithCoder: (NSCoder *) c { return [super init]; }
@end
@interface Secure : NSObject <NSSecureCoding, Marker>
@end
@implementation Secure
+ (BOOL) supportsSecureCoding { return YES; }
- (void) encodeWithCoder: (NSCoder *) c {}
- (id) initWithCoder: (NSCoder *) c { return [super init]; }
@end
@interface Base : CALayer
@property (retain) Secure *secure;
@property (retain) Secure<Marker> *marked;
@property double progress, other, limited;
@property (retain) id kept;
@property (retain) Coded<Marker> *coded;
@property (assign) Class kind;
@property CGColorRef color;
@property double withDefault;
@property (copy) NSString *word;
@property char small;
@end
@implementation Base
@dynamic secure, marked, progress, other, limited, kept, coded, kind, color, withDefault, word, small;
+ (id) defaultValueForKey: (NSString *) k {
    if ([k isEqual: @"withDefault"]) return @7.5;
    if ([k isEqual: @"word"]) return @"default";
    return [super defaultValueForKey: k];
}
@end
static int asked, sets;
@interface Sub : Base
@end
@implementation Sub
- (double) progress { return MAX(0, [super progress]); }
- (void) setOther: (double) v { sets++; [super setOther: v]; }
- (void) setLimited: (double) v { sets++; }
- (void) setColor: (CGColorRef) c { sets++; [super setColor: c]; }
- (id<CAAction>) actionForKey: (NSString *) k { asked++; return (id) [NSNull null]; }
@end
@interface Watcher : NSObject { @public int seen; }
@end
@implementation Watcher
- (void) observeValueForKeyPath: (NSString *) k ofObject: (id) o change: (NSDictionary *) c context: (void *) x { seen++; }
@end
static void tryArchive(const char *name, Base *l, void (^show)(Base *)) {
    @try {
        NSData *d = [NSKeyedArchiver archivedDataWithRootObject: l];
        Base *b = [NSKeyedUnarchiver unarchiveObjectWithData: d];
        printf("%s: archived, copy %d\n", name, b != nil);
        show(b);
    } @catch (NSException *e) { printf("%s: raises %s\n", name, [[e name] UTF8String]); }
}
int main(void) {
    setvbuf(stdout, NULL, _IONBF, 0);
    @autoreleasepool {
        for (NSString *k in @[@"progress", @"other"]) {
            Sub *l = [Sub layer];
            Watcher *w = [[Watcher alloc] init];
            [l addObserver: w forKeyPath: k options: 0 context: NULL];
            asked = sets = 0;
            if ([k isEqual: @"progress"]) l.progress = 3; else l.other = 3;
            printf("%s by setter: seen %d asked %d sets %d\n", [k UTF8String], w->seen, asked, sets);
            w->seen = asked = sets = 0;
            [l setValue: @4 forKey: k];
            printf("%s by KVC: seen %d asked %d sets %d value %g\n", [k UTF8String], w->seen, asked, sets, [[l valueForKey: k] doubleValue]);
            [l removeObserver: w forKeyPath: k];
        }
        Sub *l = [Sub layer];
        l.progress = 3; l.other = 4;
        tryArchive("overridden accessors", l, ^(Base *b) { printf("  progress %g other %g\n", b.progress, b.other); });
        printf("presentation %g %g\n", [(Base *) [l presentationLayer] progress], [(Base *) [l presentationLayer] other]);
        sets = 0;
        @try { [l setValue: nil forKey: @"limited"]; printf("nil into overridden double: sets %d\n", sets); }
        @catch (NSException *e) { printf("nil into overridden double: %s sets %d\n", [[e name] UTF8String], sets); }
        @try { [l setValue: nil forKey: @"progress"]; printf("nil into double: %g\n", l.progress); }
        @catch (NSException *e) { printf("nil into double: %s\n", [[e name] UTF8String]); }
        CGColorRef red = CGColorCreateGenericRGB(1, 0, 0, 1);
        sets = 0;
        @try { [l setValue: (id) red forKey: @"color"]; printf("KVC into overridden color: sets %d kept %d\n", sets, l.color == red); }
        @catch (NSException *e) { printf("KVC into overridden color: %s\n", [[e name] UTF8String]); }
        Base *a = [Base layer];
        a.kept = [[Plain alloc] init];
        tryArchive("object without coding", a, ^(Base *b) { printf("  kept %s\n", [[[b.kept class] description] UTF8String]); });
        a = [Base layer]; a.kept = [[Coded alloc] init]; a.coded = [[Coded alloc] init];
        tryArchive("objects with coding", a, ^(Base *b) { printf("  id %d class<protocol> %d\n", b.kept != nil, b.coded != nil); });
        a = [Base layer]; a.kept = [[Secure alloc] init]; a.secure = [[Secure alloc] init]; a.marked = [[Secure alloc] init];
        tryArchive("secure objects", a, ^(Base *b) { printf("  id %s own class %d class<protocol> %d\n", [[[b.kept class] description] UTF8String], b.secure != nil, b.marked != nil); });
        a = [Base layer]; a.kept = @[@1, [[Plain alloc] init]];
        tryArchive("array with an object without coding", a, ^(Base *b) { printf("  %s\n", [[[b.kept class] description] UTF8String]); });
        a = [Base layer]; a.kept = @[@1, @"x"];
        tryArchive("array", a, ^(Base *b) { printf("  %d\n", [b.kept isEqual: @[@1, @"x"]]); });
        a = [Base layer]; a.word = nil; a.withDefault = 0;
        printf("nil over a default: %d\n", a.word == nil);
        tryArchive("nil over a default", a, ^(Base *b) { printf("  word nil %d number %g\n", b.word == nil, b.withDefault); });
        a.small = -5;
        printf("char -5: getter %d KVC %d\n", a.small, [[a valueForKey: @"small"] intValue]);
    }
    return 0;
}
