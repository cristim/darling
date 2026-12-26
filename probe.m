#import <CloudKit/CloudKit.h>
static CKRecord *fresh(void) { return [[CKRecord alloc] initWithRecordType:@"T" recordID:[[CKRecordID alloc] initWithRecordName:@"n"]]; }
static NSString *one(id a) { return [[[a description] componentsSeparatedByCharactersInSet:NSCharacterSet.newlineCharacterSet] componentsJoinedByString:@""]; }
static void name(CKRecord *(^make)(void), NSString *k) {
    NSString *set = @"ok", *get;
    @try { [make() setObject:@"v" forKey:k]; } @catch (NSException *e) { set = e.reason; }
    @try { id v = [make() valueForKey:k]; get = v ? NSStringFromClass([v class]) : @"nil"; } @catch (NSException *e) { get = e.reason; }
    printf("%s: set %s, get %s\n", k.UTF8String, one(set).UTF8String, get.UTF8String);
}
int main(void) {
    @autoreleasepool {
        puts("== record");
        for (NSString *k in @[ @"recordType", @"recordID", @"recordChangeTag", @"creationDate", @"modificationDate", @"creatorUserRecordID", @"lastModifiedUserRecordID", @"changedKeys", @"allKeys", @"allTokens", @"parent", @"share", @"zoneID", @"RecordID", @"recordid", @"createdAt", @"createdBy", @"modifiedAt", @"modifiedBy", @"recordName", @"etag", @"permission", @"encryptedValues", @"debugDescription", @"self", @"superclass", @"___parent", @"___share", @"___x" ]) name(^{ return fresh(); }, k);
        puts("== share");
        for (NSString *k in @[ @"publicPermission", @"URL", @"participants", @"owner", @"currentUserParticipant", @"recordType", @"changedKeys", @"parent", @"cloudkit.title", @"cloudkit.other", CKRecordParentKey, CKRecordShareKey ]) name(^{ return (CKRecord *)[[CKShare alloc] initWithRootRecord:fresh()]; }, k);
        @try { CKRecord *r = fresh(); r[@"a"] = @1; [r setNilValueForKey:@"a"]; printf("setNilValueForKey: %s %s\n", one(r[@"a"]).UTF8String, one(r.changedKeys).UTF8String); } @catch (NSException *e) { printf("setNilValueForKey raises %s: %s\n", e.name.UTF8String, one(e.reason).UTF8String); }
        CKRecord *r = fresh(); [r setParentReferenceFromRecordID:[[CKRecordID alloc] initWithRecordName:@"p"]];
        printf("with a parent: valueForKey %s, object %s, parent key %s, changed %s, all %s\n", one([r valueForKey:@"parent"]).UTF8String, one(r[@"parent"]).UTF8String, one([r valueForKey:CKRecordParentKey]).UTF8String, one(r.changedKeys).UTF8String, one(r.allKeys).UTF8String);
        @try { fresh()[@"recordID"] = nil; puts("reserved, nil: ok"); } @catch (NSException *e) { printf("reserved, nil: %s\n", e.reason.UTF8String); }
    }
}
