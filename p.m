// Which properties of a CNContactFetchRequest survive a keyed archive? Public API only.
#import <Contacts/Contacts.h>
static void show(const char *t, CNContactFetchRequest *r) { printf("%s: %s mutable=%d unify=%d order=%ld keys=%s predicate=%s\n", t, NSStringFromClass([r class]).UTF8String, r.mutableObjects, r.unifyResults, (long)r.sortOrder, [r.keysToFetch componentsJoinedByString:@","].UTF8String, r.predicate ? "yes" : "no"); }
int main(void) { @autoreleasepool { setbuf(stdout, NULL);
	for (int i = 0; i < 2; i++) { @try {
	CNContactFetchRequest *r = [[CNContactFetchRequest alloc] initWithKeysToFetch:@[CNContactGivenNameKey]]; r.mutableObjects = YES; r.unifyResults = NO; r.sortOrder = CNContactSortOrderGivenName;
	if (i) r.predicate = [CNContact predicateForContactsWithIdentifiers:@[@"a", @"b"]];
	show("original", r); NSError *e = nil; NSData *a = [NSKeyedArchiver archivedDataWithRootObject:r requiringSecureCoding:YES error:&e]; printf("archive=%d %s\n", a != nil, e.domain.UTF8String); e = nil;
	CNContactFetchRequest *b = a ? [NSKeyedUnarchiver unarchivedObjectOfClass:CNContactFetchRequest.class fromData:a error:&e] : nil; show("decoded", b); printf("err=%s %ld\n", e.domain.UTF8String, (long)e.code);
	} @catch (NSException *x) { printf("raised %s\n", x.name.UTF8String); } }
	for (NSPredicate *p in @[[CNContact predicateForContactsMatchingName:@"A"], [CNContact predicateForContactsWithIdentifiers:@[@"a"]], [CNGroup predicateForGroupsWithIdentifiers:@[@"a"]]]) { NSError *e = nil; NSData *a = nil; @try { a = [NSKeyedArchiver archivedDataWithRootObject:p requiringSecureCoding:YES error:&e]; id b = a ? [NSKeyedUnarchiver unarchivedObjectOfClass:NSPredicate.class fromData:a error:&e] : nil; printf("predicate archive=%d decoded=%d equal=%d\n", a != nil, b != nil, [b isEqual:p]); } @catch (NSException *x) { printf("raised %s\n", x.name.UTF8String); } }
	puts("DONE"); } return 0; }
