#import <Foundation/Foundation.h>
static NSString *separateWords(NSString *name)
{
    NSMutableString *words = [NSMutableString string];
    for (NSUInteger i = 0; i < [name length]; i++) {
        unichar c = [name characterAtIndex:i];
        if (i > 0 && c >= 'A' && c <= 'Z' && [[NSCharacterSet lowercaseLetterCharacterSet] characterIsMember:[name characterAtIndex:i - 1]])
            [words appendString:@" "];
        [words appendFormat:@"%C", c];
    }
    return words;
}

// The name to show for a label or a property. The wording is ours and comes from the identifier itself: the label
// _$!<WorkFAX>!$_ is shown as "work fax", the property JobTitle as "Job Title". Any other name stays as it is.
NSString *ABLocalizedPropertyOrLabel(NSString *name)
{
    NSArray *labels = [@"Anniversary Assistant Brother Child Father Friend Home HomeFAX HomePage Main Manager Mobile Mother Other "
        "OtherFAX Pager Parent Partner School Sister Spouse Unknown Work WorkFAX" componentsSeparatedByString:@" "];
    NSArray *properties = [@"ABDate ABDepartment AIMInstant FacebookInstant GaduGaduInstant GoogleTalkInstant GroupName HomePage "
        "ICQInstant InstantMessage JabberInstant JobTitle MaidenName MSNInstant QQInstant SkypeInstant YahooInstant"
        componentsSeparatedByString:@" "];
    if ([name hasPrefix:@"_$!<"] && [name hasSuffix:@">!$_"] && [name length] > 8) {
        NSString *label = [name substringWithRange:NSMakeRange(4, [name length] - 8)];
        if ([label isEqualToString:@"iPhone"])
            return label;
        return [labels containsObject:label] ? [separateWords(label) lowercaseString] : name;
    }
    if (name && [name length] == 0)
        return @"no label";
    if (![properties containsObject:name])
        return name;
    if ([name hasPrefix:@"AB"])
        name = [name substringFromIndex:2];
    if ([name hasSuffix:@"Instant"])
        name = [name substringToIndex:[name length] - 7];
    return separateWords(name);
}

int main(void) { @autoreleasepool {
 NSArray *in = [@"_$!<Home>!$_ _$!<HomeFAX>!$_ _$!<HomePage>!$_ _$!<OtherFAX>!$_ _$!<WorkFAX>!$_ _$!<iPhone>!$_ _$!<FooBar>!$_ _$!<>!$_ _$!<Home JobTitle ABDate ABDepartment AIMInstant GaduGaduInstant GoogleTalkInstant GroupName HomePage ICQInstant InstantMessage MSNInstant QQInstant MaidenName YahooInstant Organization Title URLs custom ABFoo" componentsSeparatedByString:@" "];
 for (NSString *n in in) printf("OL %s -> [%s]\n", n.UTF8String, [ABLocalizedPropertyOrLabel(n) UTF8String]);
 printf("OL empty [%s] nil %d\n", [ABLocalizedPropertyOrLabel(@"") UTF8String], ABLocalizedPropertyOrLabel(nil) == nil); } }
