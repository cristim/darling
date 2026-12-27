// Name order, delimiters and sorting of CNContactFormatter and CNContact.
#import <Contacts/Contacts.h>
#define S(x) ([[NSString stringWithFormat:@"%@", (x)] UTF8String])
static CNMutableContact *make(NSDictionary *v) { CNMutableContact *x = [CNMutableContact new]; [x setValuesForKeysWithDictionary:v]; return x; }
int main(void) { @autoreleasepool {
    printf("locale=%s\n", S(NSLocale.currentLocale.localeIdentifier));
    NSArray *cases = @[@{@"givenName": @"민준", @"familyName": @"김"}, @{@"givenName": @"小明", @"familyName": @"王"}, @{@"givenName": @"小明", @"middleName": @"中", @"familyName": @"王"},
        @{@"givenName": @"Ann", @"familyName": @"王"}, @{@"givenName": @"小明", @"familyName": @"Lee"}, @{@"givenName": @"タロウ", @"familyName": @"ヤマダ"}, @{@"givenName": @"たろう", @"familyName": @"やまだ"},
        @{@"namePrefix": @"Dr.", @"givenName": @"小明", @"familyName": @"王", @"nameSuffix": @"Jr."}, @{@"namePrefix": @"博士", @"givenName": @"Ann", @"familyName": @"Lee"}, @{@"namePrefix": @"Dr."}, @{@"nameSuffix": @"Jr."}, @{@"middleName": @"Bea"},
        @{@"familyName": @"王", @"nickname": @"x"}, @{@"namePrefix": @"Dr.", @"organizationName": @"Acme"}, @{@"nickname": @"Annie", @"organizationName": @"Acme"},
        @{@"givenName": @"   ", @"organizationName": @"Acme"}, @{@"previousFamilyName": @"Old"}, @{@"contactType": @1, @"organizationName": @"", @"nickname": @"n"}, @{@"phoneticGivenName": @"みん"}, @{@"phoneticOrganizationName": @"ak", @"phoneticGivenName": @"an", @"contactType": @1}, @{@"organizationName": @"東京", @"contactType": @1}, @{@"givenName": @"Иван", @"familyName": @"Петров"}, @{@"givenName": @"Nguyễn", @"familyName": @"Văn"}];
    for (NSDictionary *v in cases) { CNMutableContact *x = make(v);
        printf("%s | full=[%s] phonetic=[%s] order=%ld delimiter=[%s]\n", S([[[v allKeys] sortedArrayUsingSelector:@selector(compare:)] componentsJoinedByString:@","]), S([CNContactFormatter stringFromContact:x style:0]), S([CNContactFormatter stringFromContact:x style:1]), (long)[CNContactFormatter nameOrderForContact:x], S([CNContactFormatter delimiterForContact:x])); }
    NSAttributedString *a = [CNContactFormatter attributedStringFromContact:make(@{@"organizationName": @"Acme"}) style:0 defaultAttributes:nil]; printf("attr org=%s\n", S([a.description stringByReplacingOccurrencesOfString:@"\n" withString:@" "]));
    a = [CNContactFormatter attributedStringFromContact:make(@{@"nickname": @"Annie"}) style:0 defaultAttributes:nil]; printf("attr nick=%s\n", S([a.description stringByReplacingOccurrencesOfString:@"\n" withString:@" "]));
    printf("attr empty=%s\n", S([CNContactFormatter attributedStringFromContact:make(@{}) style:0 defaultAttributes:nil]));
    NSArray *people = @[make(@{@"givenName": @"ann", @"familyName": @"Zed"}), make(@{@"givenName": @"Bob", @"familyName": @"abel"}), make(@{@"organizationName": @"Mid"}), make(@{@"nickname": @"Nick"}), make(@{@"givenName": @"Cy"}), make(@{@"familyName": @"Dow"}), make(@{@"givenName": @"Al", @"familyName": @"Abel"}), make(@{}), make(@{@"givenName": @"Zoe", @"familyName": @"Aaa", @"organizationName": @"Bbb", @"contactType": @1}), make(@{@"givenName": @"Eve", @"familyName": @"10"}), make(@{@"givenName": @"Eva", @"familyName": @"9"}), make(@{@"givenName": @"Q", @"familyName": @"Zzz", @"phoneticFamilyName": @"aab"})];
    for (int o = 0; o < 4; o++) { NSArray *r = [people sortedArrayUsingComparator:[CNContact comparatorForNameSortOrder:o]]; NSMutableArray *n = [NSMutableArray new]; for (CNContact *c in r) [n addObject:[CNContactFormatter stringFromContact:c style:0] ?: @"(none)"]; printf("order %d: %s\n", o, S([n componentsJoinedByString:@" < "])); }
    puts("--- values");
    CNMutableContact *m = make(@{@"givenName": @"Ann"}); m.imageData = [NSData dataWithBytes:"abc" length:3]; printf("thumbnail=%s\n", S(m.thumbnailImageData)); m.imageData = nil; printf("available=%d\n", m.imageDataAvailable);
    for (id bad in @[@5, @[]]) @try { [m setValue:bad forKey:@"givenName"]; printf("givenName took %s: %s\n", S([bad class]), S(m.givenName)); } @catch (NSException *e) { printf("givenName %s raised %s\n", S([bad class]), S(e.name)); }
    for (id bad in @[@"x", @[@"x"]]) @try { [m setValue:bad forKey:@"phoneNumbers"]; printf("phoneNumbers took %s\n", S([bad class])); } @catch (NSException *e) { printf("phoneNumbers %s raised %s\n", S([bad class]), S(e.name)); }
    CNMutableContact *z = [CNMutableContact new]; NSMutableString *t = [@"Ann" mutableCopy]; z.givenName = t; [t appendString:@"X"]; printf("copied=%s\n", S(z.givenName));
    z.givenName = @""; CNContact *z0 = [z copy]; z.givenName = nil; printf("empty equals nil=%d\n", [z isEqual:z0]);
    NSMutableArray *arr = [NSMutableArray arrayWithObject:[CNLabeledValue labeledValueWithLabel:nil value:@"a@b"]]; z.emailAddresses = (id)arr; [arr removeAllObjects]; printf("array copied=%lu\n", (unsigned long)z.emailAddresses.count);
    printf("isEqual other class=%d kvc on immutable:", [z isEqual:@"x"]); @try { [[CNContact new] setValue:@"x" forKey:@"givenName"]; puts("accepted"); } @catch (NSException *e) { printf("%s\n", S(e.name)); }
    id d = [CNContactFormatter descriptorForRequiredKeysForStyle:0]; printf("descriptor secure=%d copy=%d equal=%d\n", [[d class] supportsSecureCoding], [d copy] != nil, [d isEqual:[CNContactFormatter descriptorForRequiredKeysForStyle:0]]);
    puts("DONE");
} return 0; }
