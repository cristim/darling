// Prints which archive keys each public model setting adds or changes, for models this program builds itself.
#import <CoreData/CoreData.h>

static NSManagedObjectModel *build(NSString *setting) {
    NSEntityDescription *a = [[NSEntityDescription new] autorelease], *b = [[NSEntityDescription new] autorelease];
    a.name = @"A"; b.name = @"B";
    NSAttributeDescription *t = [[NSAttributeDescription new] autorelease];
    t.name = @"t"; t.attributeType = [setting hasPrefix: @"allowsExternal"] || [setting isEqual: @"base-binary"] ? NSBinaryDataAttributeType : NSStringAttributeType;
    NSRelationshipDescription *r = [[NSRelationshipDescription new] autorelease], *i = [[NSRelationshipDescription new] autorelease];
    r.name = @"r"; r.destinationEntity = b; i.name = @"i"; i.destinationEntity = a; i.maxCount = 1;
    r.inverseRelationship = i; i.inverseRelationship = r;
    if ([setting isEqual: @"ordered"]) r.ordered = YES;
    else if ([setting isEqual: @"uniquenessConstraints"]) ;
    else if (![setting hasPrefix: @"base"] && ![setting isEqual: @"compoundIndexes"]) [t setValue: @YES forKey: setting];
    a.properties = @[t, r]; b.properties = @[i];
    if ([setting isEqual: @"uniquenessConstraints"]) a.uniquenessConstraints = @[@[@"t"]];
    if ([setting isEqual: @"compoundIndexes"]) a.compoundIndexes = @[@[@"t"]];
    NSManagedObjectModel *m = [[NSManagedObjectModel new] autorelease]; m.entities = @[a, b];
    return m;
}
static NSString *show(id v, NSArray *objects) {
    // CFKeyedArchiverUID prints as {value = n}
    NSString *d = [v description]; NSRange q = [d rangeOfString: @"{value = "];
    if (q.length) { id o = objects[[[d substringFromIndex: NSMaxRange(q)] intValue]];
        if ([o isKindOfClass: [NSDictionary class]]) { NSMutableArray *k = [NSMutableArray array]; for (id x in o[@"NS.objects"]) [k addObject: show(x, objects)];
            return o[@"NS.objects"] ? [NSString stringWithFormat: @"[%@]", [k componentsJoinedByString: @","]] : @"<object>"; }
        return [NSString stringWithFormat: @"\"%@\"", o]; }
    return d;
}
// class.name.key -> value
static NSDictionary *keys(NSData *data) {
    NSDictionary *p = [NSPropertyListSerialization propertyListWithData: data options: 0 format: NULL error: NULL]; NSArray *o = p[@"$objects"];
    NSMutableDictionary *out = [NSMutableDictionary dictionary];
    for (id x in o) { if (![x isKindOfClass: [NSDictionary class]]) continue;
        NSString *n = x[@"NSPropertyName"] ? show(x[@"NSPropertyName"], o) : x[@"NSEntityName"] ? show(x[@"NSEntityName"], o) : nil; if (!n) continue;
        for (NSString *k in x) if (![k isEqual: @"$class"]) out[[NSString stringWithFormat: @"%@.%@", n, k]] = show(x[k], o); }
    return out;
}
static void diff(NSString *title, NSDictionary *from, NSDictionary *to) {
    printf("SETTING %s\n", title.UTF8String);
    NSMutableSet *all = [NSMutableSet setWithArray: from.allKeys]; [all addObjectsFromArray: to.allKeys];
    for (NSString *k in [all.allObjects sortedArrayUsingSelector: @selector(compare:)])
        if (!(from[k] == to[k] || [from[k] isEqual: to[k]])) printf("  %s: %s -> %s\n", k.UTF8String, from[k] ? [from[k] UTF8String] : "absent", to[k] ? [to[k] UTF8String] : "absent");
}
static NSData *archive(NSString *s) { return [NSKeyedArchiver archivedDataWithRootObject: build(s)]; }

static NSDictionary *compiled(NSString *attr, NSString *rel, NSString *extra) {
    NSString *d = [NSTemporaryDirectory() stringByAppendingPathComponent: [[NSUUID UUID] UUIDString]], *src = [d stringByAppendingPathComponent: @"M.xcdatamodel"], *out = [d stringByAppendingPathComponent: @"M.mom"];
    [[NSFileManager defaultManager] createDirectoryAtPath: src withIntermediateDirectories: YES attributes: nil error: NULL];
    [[NSString stringWithFormat: @"<?xml version=\"1.0\" encoding=\"UTF-8\" standalone=\"yes\"?>\n<model type=\"com.apple.IDECoreDataModeler.DataModel\" documentVersion=\"1.0\" lastSavedToolsVersion=\"22758\" systemVersion=\"23F79\" minimumToolsVersion=\"Automatic\" sourceLanguage=\"Objective-C\" userDefinedModelVersionIdentifier=\"\">"
        "<entity name=\"A\" representedClassName=\"NSManagedObject\"><attribute name=\"t\" optional=\"YES\" %@/><relationship name=\"r\" optional=\"YES\" toMany=\"YES\" deletionRule=\"Nullify\" destinationEntity=\"B\" inverseName=\"i\" inverseEntity=\"B\" %@/>%@</entity>"
        "<entity name=\"B\" representedClassName=\"NSManagedObject\"><relationship name=\"i\" optional=\"YES\" maxCount=\"1\" deletionRule=\"Nullify\" destinationEntity=\"A\" inverseName=\"r\" inverseEntity=\"A\"/></entity></model>", attr, rel, extra]
        writeToFile: [src stringByAppendingPathComponent: @"contents"] atomically: YES encoding: NSUTF8StringEncoding error: NULL];
    int rc = system([NSString stringWithFormat: @"xcrun momc '%@' '%@' 2>&1", src, out].UTF8String);
    NSData *data = [NSData dataWithContentsOfFile: out]; if (rc || !data) { printf("momc rc=%d data=%d\n", rc, data != nil); return @{}; }
    return keys(data);
}

int main(void) { @autoreleasepool {
    setvbuf(stdout, NULL, _IONBF, 0);
    NSDictionary *base = keys(archive(@"base")), *binary = keys(archive(@"base-binary"));
    diff(@"base", @{}, base);
    for (NSString *s in @[@"ordered", @"indexed", @"indexedBySpotlight", @"storedInExternalRecord", @"allowsExternalBinaryDataStorage", @"allowsCloudEncryption", @"preservesValueInHistoryOnDeletion", @"uniquenessConstraints", @"compoundIndexes"])
        @try { diff(s, [s hasPrefix: @"allowsExternal"] ? binary : base, keys(archive(s))); } @catch (NSException *e) { printf("SETTING %s raised %s\n", s.UTF8String, e.reason.UTF8String); }
    NSString *str = @"attributeType=\"String\"", *bin = @"attributeType=\"Binary\"";
    NSDictionary *c = compiled(str, @"", @""); diff(@"compiled base", @{}, c);
    diff(@"compiled ordered", c, compiled(str, @"ordered=\"YES\"", @""));
    diff(@"compiled indexed", c, compiled([str stringByAppendingString: @" indexed=\"YES\""], @"", @""));
    diff(@"compiled spotlight", c, compiled([str stringByAppendingString: @" spotlightIndexingEnabled=\"YES\""], @"", @""));
    diff(@"compiled external record", c, compiled([str stringByAppendingString: @" storedInTruthFile=\"YES\""], @"", @""));
    diff(@"compiled external binary", compiled(bin, @"", @""), compiled([bin stringByAppendingString: @" allowsExternalBinaryDataStorage=\"YES\""], @"", @""));
    diff(@"compiled cloud encryption", c, compiled([str stringByAppendingString: @" allowsCloudEncryption=\"YES\""], @"", @""));
    diff(@"compiled history", c, compiled([str stringByAppendingString: @" preserveAfterDeletion=\"YES\""], @"", @""));
    diff(@"compiled unique", c, compiled(str, @"", @"<uniquenessConstraints><uniquenessConstraint><constraint value=\"t\"/></uniquenessConstraint></uniquenessConstraints>"));
    return 0;
} }
