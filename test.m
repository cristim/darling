// What the public API of INObject and INObjectResolutionResult does on macOS.
#import <Foundation/Foundation.h>
#import <Intents/Intents.h>
#include <stdio.h>
#define P(e) do { @try { printf("%-90s %s\n", #e, [[NSString stringWithFormat:@"%@", (e)] UTF8String]); } @catch (NSException *x) { printf("%-90s THROWS %s: %s\n", #e, x.name.UTF8String, x.reason.UTF8String); } } while (0)
#define B(e) P(@((BOOL)(e)))
@interface Topic : INObject
@property (copy) NSString *extra;
@end
@implementation Topic
+ (BOOL)supportsSecureCoding { return YES; }
@end
@interface TopicResult : INObjectResolutionResult
@end
@implementation TopicResult
@end
static id coded(id o, Class c) {
    NSError *e = nil; NSData *d = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:&e];
    if (!d) { printf("archive error %s\n", e.description.UTF8String); return nil; }
    id r = [NSKeyedUnarchiver unarchivedObjectOfClass:c fromData:d error:&e];
    if (!r) printf("unarchive error %s\n", e.description.UTF8String);
    return r;
}
int main(void) { @autoreleasepool {
    INImage *img = [INImage imageNamed:@"pic"];
    INObject *o = [[INObject alloc] initWithIdentifier:@"id" displayString:@"Name" pronunciationHint:@"neim"];
    INObject *same = [[INObject alloc] initWithIdentifier:@"id" displayString:@"Name" pronunciationHint:@"neim"];
    INObject *two = [[INObject alloc] initWithIdentifier:@"id" displayString:@"Name"];
    INObject *sub = [[INObject alloc] initWithIdentifier:@"id" displayString:@"Name" subtitleString:@"Sub" displayImage:img];
    INObject *full = [[INObject alloc] initWithIdentifier:@"id" displayString:@"Name" pronunciationHint:@"neim" subtitleString:@"Sub" displayImage:img];
    P(o.identifier); P(o.displayString); P(o.pronunciationHint); P(o.subtitleString); P(o.displayImage); P(o.alternativeSpeakableMatches);
    P(two.pronunciationHint); P(sub.pronunciationHint); P(sub.subtitleString); B(sub.displayImage == img); B([sub.displayImage isEqual:img]); P(full.pronunciationHint); P(full.subtitleString);
    P(o.spokenPhrase); P(o.vocabularyIdentifier); P(two.vocabularyIdentifier); P([(id<INSpeakable>)o alternativeSpeakableMatches]);
    B([INObject conformsToProtocol:@protocol(INSpeakable)]); B([INObject conformsToProtocol:@protocol(NSCopying)]); B([INObject conformsToProtocol:@protocol(NSSecureCoding)]); B([INObject supportsSecureCoding]);
    B([o isEqual:same]); B(o.hash == same.hash); B([o isEqual:two]); B([o isEqual:full]); B([o isEqual:@"id"]); B([o isEqual:nil]);
    for (NSString *f in @[@"identifier", @"display", @"hint"]) {
        INObject *x = [[INObject alloc] initWithIdentifier:[f isEqual:@"identifier"] ? @"x" : @"id" displayString:[f isEqual:@"display"] ? @"x" : @"Name" pronunciationHint:[f isEqual:@"hint"] ? @"x" : @"neim"];
        printf("differs in %s: equal %d\n", f.UTF8String, [o isEqual:x]);
    }
    INObject *m = [[INObject alloc] initWithIdentifier:@"id" displayString:@"Name" pronunciationHint:@"neim"];
    m.subtitleString = @"Sub"; B([o isEqual:m]); B(o.hash == m.hash); m.subtitleString = nil; m.displayImage = img; B([o isEqual:m]); m.displayImage = nil; B([o isEqual:m]);
    m.alternativeSpeakableMatches = @[[[INSpeakableString alloc] initWithSpokenPhrase:@"alt"]]; B([o isEqual:m]); P(m.alternativeSpeakableMatches.firstObject.spokenPhrase);
    m.alternativeSpeakableMatches = @[]; P(m.alternativeSpeakableMatches); B([o isEqual:m]);
    // mutable strings: copied or retained?
    NSMutableString *s = [@"mut" mutableCopy]; INObject *k = [[INObject alloc] initWithIdentifier:s displayString:s pronunciationHint:s]; k.subtitleString = s; [s appendString:@"!"];
    P(k.identifier); P(k.displayString); P(k.pronunciationHint); P(k.subtitleString);
    NSMutableArray *a = [@[[[INSpeakableString alloc] initWithSpokenPhrase:@"a"]] mutableCopy]; k.alternativeSpeakableMatches = a; [a removeAllObjects]; P(@(k.alternativeSpeakableMatches.count));
    full.alternativeSpeakableMatches = @[[[INSpeakableString alloc] initWithSpokenPhrase:@"alt"]];
    INObject *c = [full copy]; B(c == full); P(c.class); B([c isEqual:full]); P(c.identifier); P(c.displayString); P(c.pronunciationHint); P(c.subtitleString); B(c.displayImage == full.displayImage); B(c.displayImage != nil); P(@(c.alternativeSpeakableMatches.count));
    c.subtitleString = @"other"; P(full.subtitleString);
    INObject *d = coded(full, INObject.class); B([d isEqual:full]); P(d.identifier); P(d.displayString); P(d.pronunciationHint); P(d.subtitleString); B(d.displayImage != nil); B([d.displayImage isEqual:img]); P(d.alternativeSpeakableMatches.firstObject.spokenPhrase);
    INObject *n = [[INObject alloc] initWithIdentifier:nil displayString:@"" pronunciationHint:nil]; P(n.identifier); P(n.displayString); P(n.spokenPhrase); P(n.vocabularyIdentifier); INObject *dn = coded(n, INObject.class); P(dn.identifier); P(dn.displayString); B([dn isEqual:n]);
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnonnull"
    P([[INObject alloc] initWithIdentifier:@"id" displayString:nil].displayString);
#pragma clang diagnostic pop
    // subclasses, as Xcode generates for the custom types of an intent definition
    Topic *t = [[Topic alloc] initWithIdentifier:@"t" displayString:@"Topic"]; t.extra = @"e"; t.subtitleString = @"Sub";
    P(t.class); Topic *tc = [t copy]; P(tc.class); P(tc.identifier); P(tc.subtitleString); P(tc.extra); Topic *td = coded(t, Topic.class); P(td.class); P(td.identifier); P(td.displayString); P(td.extra);
    INObject *plain = [[INObject alloc] initWithIdentifier:@"t" displayString:@"Topic"]; plain.subtitleString = @"Sub"; B([t isEqual:plain]); B([plain isEqual:t]); B([t isEqual:tc]);
    B([[INSpeakableString alloc] initWithSpokenPhrase:@"a"].hash == [[INSpeakableString alloc] initWithSpokenPhrase:@"a"].hash); B([[[INSpeakableString alloc] initWithSpokenPhrase:@"a"] isEqual:[[INSpeakableString alloc] initWithSpokenPhrase:@"a"]]); B([[INImage imageNamed:@"p"] isEqual:[INImage imageNamed:@"p"]]); B([[INImage imageNamed:@"p"] isEqual:[INImage imageNamed:@"q"]]);
    // results
    INObjectResolutionResult *r1 = [INObjectResolutionResult successWithResolvedObject:o], *r2 = [INObjectResolutionResult successWithResolvedObject:same], *r3 = [INObjectResolutionResult confirmationRequiredWithObjectToConfirm:o], *r4 = [INObjectResolutionResult disambiguationWithObjectsToDisambiguate:@[o, full]];
    P(r1.class); P(r3.class); P(r4.class); P([INObjectResolutionResult needsValue].class); P([INObjectResolutionResult notRequired].class); P([INObjectResolutionResult unsupported].class);
    B([r1 isEqual:r2]); B(r1.hash == r2.hash); B([r1 isEqual:r3]); B([r1 isEqual:[INObjectResolutionResult successWithResolvedObject:two]]); B([[INObjectResolutionResult needsValue] isEqual:[INObjectResolutionResult needsValue]]); B([[INObjectResolutionResult needsValue] isEqual:[INObjectResolutionResult notRequired]]);
    P([INObjectResolutionResult confirmationRequiredWithObjectToConfirm:nil].class); P([INObjectResolutionResult disambiguationWithObjectsToDisambiguate:@[]].class);
    P([TopicResult successWithResolvedObject:t].class); P([TopicResult confirmationRequiredWithObjectToConfirm:t].class); P([TopicResult disambiguationWithObjectsToDisambiguate:@[t]].class); P([TopicResult needsValue].class); P([TopicResult unsupported].class);
    P(INObjectResolutionResult.superclass); P(INObject.superclass);
    P(full.description); P(r1.description); P(r4.description);
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wnonnull"
    P([INObjectResolutionResult successWithResolvedObject:nil].class);
#pragma clang diagnostic pop
} return 0; }
