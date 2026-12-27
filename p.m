// Placeholder order of formatted addresses. Prints one letter per part of our own, separators, and booleans; no text of the system.
#import <Contacts/Contacts.h>
static NSDictionary *parts(void) {
    return @{@"S": @"qstreetq", @"L": @"qsublocq", @"C": @"qcityq", @"A": @"qsubadmq", @"T": @"qstateq", @"P": @"q12345q", @"K": @"qcountryq", @"2": @"qsecondq"};
}
static NSString *order(NSString *s) {
    if (!s) return @"nil";
    NSMutableString *m = [NSMutableString stringWithString:s];
    for (NSString *k in parts()) {
        [m replaceOccurrencesOfString:parts()[k] withString:[NSString stringWithFormat:@"\x01%@", k] options:0 range:NSMakeRange(0, m.length)];
        [m replaceOccurrencesOfString:[parts()[k] uppercaseString] withString:[NSString stringWithFormat:@"\x01%@^", k] options:0 range:NSMakeRange(0, m.length)];
    }
    NSMutableString *o = [NSMutableString string];
    for (NSUInteger i = 0; i < m.length; i++) {
        unichar c = [m characterAtIndex:i];
        if (c == 1) { [o appendFormat:@"%C", [m characterAtIndex:++i]]; if (i + 1 < m.length && [m characterAtIndex:i + 1] == '^') { [o appendString:@"^"]; i++; } }
        else if (c == '\n') [o appendString:@"/"];
        else if (c == ' ') [o appendString:@"_"];
        else if (c == ',' || c == '-') [o appendFormat:@"%C", c];
        else [o appendString:@"?"];
    }
    return o;
}
static CNMutablePostalAddress *make(NSString *which, NSString *iso) {
    CNMutablePostalAddress *a = [CNMutablePostalAddress new];
    NSDictionary *p = parts();
    if ([which containsString:@"S"]) a.street = p[@"S"];
    if ([which containsString:@"2"]) a.street = [NSString stringWithFormat:@"%@\n%@", p[@"S"], p[@"2"]];
    if ([which containsString:@"L"]) a.subLocality = p[@"L"];
    if ([which containsString:@"C"]) a.city = p[@"C"];
    if ([which containsString:@"A"]) a.subAdministrativeArea = p[@"A"];
    if ([which containsString:@"T"]) a.state = p[@"T"];
    if ([which containsString:@"P"]) a.postalCode = p[@"P"];
    if ([which containsString:@"K"]) a.country = p[@"K"];
    a.ISOCountryCode = iso ?: @"";
    return a;
}
int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    NSArray *codes = @[@"", @"us", @"US", @"ca", @"gb", @"ie", @"au", @"nz", @"de", @"at", @"ch", @"fr", @"it", @"es", @"pt", @"nl", @"be", @"se", @"dk", @"pl", @"ro", @"ru", @"jp", @"cn", @"kr", @"tw", @"in", @"br", @"mx", @"zz"];
    for (NSString *c in codes)
        printf("full %s: %s\n", c.UTF8String, order([CNPostalAddressFormatter stringFromPostalAddress:make(@"SLCATPK", c) style:CNPostalAddressFormatterStyleMailingAddress]).UTF8String);
    for (NSString *c in @[@"us", @"de", @"gb", @"jp"])
        for (NSString *w in @[@"", @"C", @"T", @"P", @"K", @"CT", @"CP", @"TP", @"SK", @"2CTP", @"LC", @"SCTPK"])
            printf("some %s %s: %s\n", c.UTF8String, w.UTF8String, order([CNPostalAddressFormatter stringFromPostalAddress:make(w, c) style:0]).UTF8String);
    // Does a country name alone choose the format?
    CNMutablePostalAddress *named = make(@"SCTP", nil); named.country = @"Germany";
    NSString *n = [CNPostalAddressFormatter stringFromPostalAddress:named style:0];
    printf("name only: postal before city %d\n", [n rangeOfString:@"q12345q"].location < [n rangeOfString:@"qcityq"].location);
    CNMutablePostalAddress *b = make(@"SCTPK", @"us"); b.city = @"  "; b.state = @" qstateq ";
    printf("blank city: %s\n", order([CNPostalAddressFormatter stringFromPostalAddress:b style:0]).UTF8String);
    b = make(@"SCTPK", @"us"); b.street = @"qstreetq\n\nqsecondq\n";
    printf("empty line: %s\n", order([CNPostalAddressFormatter stringFromPostalAddress:b style:0]).UTF8String);
    // The formatter object.
    CNPostalAddressFormatter *f = [CNPostalAddressFormatter new];
    CNMutablePostalAddress *a = make(@"SLCATPK", @"us");
    printf("formatter %d style %ld same %d\n", [f isKindOfClass:NSFormatter.class], (long)f.style, [[f stringFromPostalAddress:a] isEqual:[CNPostalAddressFormatter stringFromPostalAddress:a style:0]]);
    printf("forObject same %d other nil %d null nil %d\n", [[f stringForObjectValue:a] isEqual:[f stringFromPostalAddress:a]], [f stringForObjectValue:@"x"] == nil, [f stringForObjectValue:nil] == nil);
    f.style = 7; printf("style kept %d string nil %d\n", f.style == 7, [f stringFromPostalAddress:a] == nil);
    CNPostalAddressFormatter *copy = [f copy]; printf("copy style %ld same object %d\n", (long)copy.style, copy == f);
    NSData *d = [NSKeyedArchiver archivedDataWithRootObject:f requiringSecureCoding:NO error:NULL];
    CNPostalAddressFormatter *u = d ? [NSKeyedUnarchiver unarchivedObjectOfClass:CNPostalAddressFormatter.class fromData:d error:NULL] : nil;
    printf("archive %d back %d style %ld secure %d\n", d != nil, u != nil, (long)u.style, [CNPostalAddressFormatter respondsToSelector:@selector(supportsSecureCoding)] && [(id)CNPostalAddressFormatter.class supportsSecureCoding]);
    // Attributes.
    for (NSString *w in @[@"SLCATPK", @"2CTP"]) {
        NSAttributedString *s = [CNPostalAddressFormatter attributedStringFromPostalAddress:make(w, @"us") style:0 withDefaultAttributes:@{@"own": @1}];
        NSDictionary *keys = @{CNPostalAddressStreetKey: @"S", CNPostalAddressSubLocalityKey: @"L", CNPostalAddressCityKey: @"C", CNPostalAddressSubAdministrativeAreaKey: @"A", CNPostalAddressStateKey: @"T", CNPostalAddressPostalCodeKey: @"P", CNPostalAddressCountryKey: @"K", CNPostalAddressISOCountryCodeKey: @"I"};
        [s enumerateAttributesInRange:NSMakeRange(0, s.length) options:0 usingBlock:^(NSDictionary *at, NSRange r, BOOL *stop) {
            NSString *k = at[CNPostalAddressPropertyAttribute], *l = at[CNPostalAddressLocalizedPropertyNameAttribute];
            printf("run %s: text %s own %d attrs %lu name is localizedStringForKey %d\n", k ? [(keys[k] ?: @"other") UTF8String] : "-", order([s.string substringWithRange:r]).UTF8String, at[@"own"] != nil, at.count, l && [l isEqual:[CNPostalAddress localizedStringForKey:k]]);
        }];
        printf("same text %d\n", [s.string isEqual:[CNPostalAddressFormatter stringFromPostalAddress:make(w, @"us") style:0]]);
    }
    NSAttributedString *e = [CNPostalAddressFormatter attributedStringFromPostalAddress:make(@"", @"us") style:0 withDefaultAttributes:@{}];
    printf("empty attributed nil %d length %lu\n", e == nil, e.length);
    @try { NSString *z = [CNPostalAddressFormatter stringFromPostalAddress:(id)nil style:0]; printf("nil address: nil %d length %lu\n", z == nil, z.length); } @catch (NSException *x) { printf("nil address raises, NSInvalidArgumentException %d\n", [x.name isEqual:NSInvalidArgumentException]); }
    printf("done\n");
} return 0; }
