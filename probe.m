#import <CloudKit/CloudKit.h>
#import <objc/runtime.h>
static NSString *one(id a) { return [[[a description] stringByReplacingOccurrencesOfString:@"\n" withString:@""] stringByReplacingOccurrencesOfString:@"  " withString:@""]; }
static CKRecord *fresh(void) { return [[CKRecord alloc] initWithRecordType:@"T" recordID:[[CKRecordID alloc] initWithRecordName:@"n"]]; }
static void run(const char *name, id (^block)(void)) {
    @try { id r = block(); printf("%s: %s%s%s\n", name, one(r).UTF8String, r ? " | " : "", r ? object_getClassName(r) : ""); }
    @catch (NSException *e) { printf("%s: RAISES %s: %s\n", name, e.name.UTF8String, one(e.reason).UTF8String); }
}
static void owner(Class c, NSString *s) {
    SEL sel = NSSelectorFromString(s); Method m = class_getInstanceMethod(c, sel); Class o = c;
    while (class_getSuperclass(o) && class_getInstanceMethod(class_getSuperclass(o), sel) == m) o = class_getSuperclass(o);
    printf("%s %s: %s\n", class_getName(c), s.UTF8String, m ? class_getName(o) : "missing");
}
@interface Watcher : NSObject
@end
@implementation Watcher
- (void)observeValueForKeyPath:(NSString *)p ofObject:(id)o change:(NSDictionary *)c context:(void *)x { printf("  observed %s old=%s new=%s\n", p.UTF8String, one(c[NSKeyValueChangeOldKey]).UTF8String, one(c[NSKeyValueChangeNewKey]).UTF8String); }
@end
@interface MyRecord : CKRecord
@property (nonatomic, copy) NSString *mine;
@end
@implementation MyRecord
@end
#define SET(label, key, val) run("set " label, ^id { CKRecord *r = fresh(); [r setValue:(val) forKey:(key)]; return [NSString stringWithFormat:@"object=%@ changed=%@ all=%@", [(key) length] ? r[(key)] : nil, r.changedKeys, r.allKeys]; })
int main(void) {
    @autoreleasepool {
        for (Class c in @[ CKRecord.class, CKShare.class ])
            for (NSString *s in @[ @"setValue:forKey:", @"valueForKey:", @"setValue:forUndefinedKey:", @"valueForUndefinedKey:", @"setNilValueForKey:", @"setValue:forKeyPath:", @"valueForKeyPath:", @"setValuesForKeysWithDictionary:", @"dictionaryWithValuesForKeys:", @"validateValue:forKey:error:", @"mutableArrayValueForKey:", @"setObject:forKey:" ]) owner(c, s);
        printf("accessInstanceVariablesDirectly %d\n", [CKRecord accessInstanceVariablesDirectly]);
        SET("string", @"field", @"x"); SET("number", @"field", @5); SET("nil", @"field", nil); SET("NSNull", @"field", NSNull.null);
        SET("dictionary", @"field", @{}); SET("mixed array", @"field", (@[ @1, @"a" ])); SET("array", @"field", (@[ @1, @2 ])); SET("url", @"field", [NSURL URLWithString:@"a:b"]);
        SET("key with space", @"a b", @"x"); SET("empty key", @"", @"x"); SET("key with digit", @"1a", @"x"); SET("key with underscore", @"_a", @"x"); SET("key with dot", @"a.b", @"x");
        run("set nil key", ^id { [fresh() setValue:@"x" forKey:(id)nil]; return @"ok"; });
        for (NSString *k in @[ @"recordType", @"recordID", @"recordChangeTag", @"creationDate", @"modificationDate", @"creatorUserRecordID", @"parent", @"share", @"description", @"hash", @"changedKeys", @"allKeys", @"values", @"recordName", @"class", @"encryptedValues" ]) {
            run([@"get " stringByAppendingString:k].UTF8String, ^id { return [fresh() valueForKey:k]; });
            run([@"get object " stringByAppendingString:k].UTF8String, ^id { return [fresh() objectForKey:k]; });
            run([NSString stringWithFormat:@"set %@", k].UTF8String, ^id { CKRecord *r = fresh(); [r setValue:@"v" forKey:k]; return [NSString stringWithFormat:@"changed=%@ all=%@ then valueForKey=%@ type=%@ object=%@", r.changedKeys, r.allKeys, [r valueForKey:k], r.recordType, [r objectForKey:k]]; });
            run([NSString stringWithFormat:@"set object %@", k].UTF8String, ^id { CKRecord *r = fresh(); [r setObject:@"v" forKey:k]; return [NSString stringWithFormat:@"changed=%@ then valueForKey=%@", r.changedKeys, [r valueForKey:k]]; });
        }
        run("set parent reference", ^id { CKRecord *r = fresh(); CKReference *p = [[CKReference alloc] initWithRecordID:[[CKRecordID alloc] initWithRecordName:@"p"] action:CKReferenceActionNone]; [r setValue:p forKey:@"parent"]; return [NSString stringWithFormat:@"parent=%d object=%d changed=%@", r.parent != nil, r[@"parent"] != nil, r.changedKeys]; });
        run("get missing", ^id { return [fresh() valueForKey:@"field"]; });
        run("get invalid key", ^id { return [fresh() valueForKey:@"a b"]; });
        run("get empty key", ^id { return [fresh() valueForKey:@""]; });
        run("get nil key", ^id { return [fresh() valueForKey:(id)nil]; });
        run("get object nil key", ^id { return [fresh() objectForKey:(id)nil]; });
        run("get set value", ^id { CKRecord *r = fresh(); r[@"field"] = @"x"; return [r valueForKey:@"field"]; });
        run("get @count", ^id { return [fresh() valueForKey:@"@count"]; });
        run("keypath get", ^id { CKRecord *r = fresh(); r[@"field"] = @"xyz"; return [r valueForKeyPath:@"field.length"]; });
        run("keypath own", ^id { return [fresh() valueForKeyPath:@"recordID.recordName"]; });
        run("keypath set", ^id { CKRecord *r = fresh(); [r setValue:@"x" forKeyPath:@"field"]; return r[@"field"]; });
        run("setValuesForKeys", ^id { CKRecord *r = fresh(); [r setValuesForKeysWithDictionary:@{ @"a": @"1", @"b": NSNull.null }]; return [NSString stringWithFormat:@"%@ %@", r.allKeys, r.changedKeys]; });
        run("dictionaryWithValues", ^id { CKRecord *r = fresh(); r[@"a"] = @"1"; return [r dictionaryWithValuesForKeys:@[ @"a", @"b" ]]; });
        run("undefined set directly", ^id { CKRecord *r = fresh(); [r setValue:@"x" forUndefinedKey:@"field"]; return r[@"field"]; });
        run("undefined get directly", ^id { CKRecord *r = fresh(); r[@"field"] = @"x"; return [r valueForUndefinedKey:@"field"]; });
        run("subclass property", ^id { MyRecord *r = [[MyRecord alloc] initWithRecordType:@"T"]; [r setValue:@"x" forKey:@"mine"]; return [NSString stringWithFormat:@"property=%@ object=%@ get=%@", r.mine, r[@"mine"], [r valueForKey:@"mine"]]; });
        run("mutable copy", ^id { NSMutableString *s = [@"abc" mutableCopy]; CKRecord *r = fresh(); [r setValue:s forKey:@"field"]; [s appendString:@"d"]; return r[@"field"]; });
        run("share title", ^id { CKShare *s = [[CKShare alloc] initWithRootRecord:fresh()]; [s setValue:@"t" forKey:CKShareTitleKey]; return [NSString stringWithFormat:@"%@ get=%@", s[CKShareTitleKey], [s valueForKey:CKShareTitleKey]]; });
        run("share publicPermission", ^id { CKShare *s = [[CKShare alloc] initWithRootRecord:fresh()]; [s setValue:@(CKShareParticipantPermissionReadOnly) forKey:@"publicPermission"]; return [NSString stringWithFormat:@"%ld object=%@ get=%@", (long)s.publicPermission, s[@"publicPermission"], [s valueForKey:@"publicPermission"]]; });
        Watcher *w = [Watcher new];
        run("observe", ^id { CKRecord *r = fresh(); [r addObserver:w forKeyPath:@"field" options:NSKeyValueObservingOptionOld | NSKeyValueObservingOptionNew context:NULL]; puts("  setValue"); [r setValue:@"1" forKey:@"field"]; puts("  setObject"); [r setObject:@"2" forKey:@"field"]; puts("  subscript"); r[@"field"] = @"3"; [r removeObserver:w forKeyPath:@"field"]; return @"end"; });
    }
}
