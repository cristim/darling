#import <CloudKit/CloudKit.h>
static void t(const char *n, void (^b)(void)) { @try { b(); printf("%s: ok\n", n); } @catch (NSException *e) { printf("%s: %s: %s\n", n, e.name.UTF8String, e.reason.UTF8String); } }
int main(void) { @autoreleasepool {
    CKRecord *r = [[CKRecord alloc] initWithRecordType:@"T"]; CKShare *s = [[CKShare alloc] initWithRootRecord:r];
    t("reserved, invalid value", ^{ [r setObject:(id)NSNull.null forKey:@"recordType"]; });
    t("invalid key and value", ^{ [r setObject:(id)NSNull.null forKey:@"a b"]; });
    for (NSString *k in @[ @"cloudkit.other", @"cloudkit.", @"a.b", @"a b", @"other.title", @"1a" ]) { t([@"share " stringByAppendingString:k].UTF8String, ^{ s[k] = @"x"; }); t([@"record " stringByAppendingString:k].UTF8String, ^{ r[k] = @"x"; }); }
} }
