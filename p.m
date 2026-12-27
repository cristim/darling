// CNContactStore with its requests, groups, containers and predicates.
//
// Documented: https://developer.apple.com/documentation/contacts/cncontactstore
// The first part needs no access to contacts and passes unchanged on macOS. The second part adds, changes and deletes contacts
// of its own, so it runs only where the program has access already: on Darling, or on a Mac where somebody granted it.
// Checks marked "Darling" are choices of Darling's store that were not measured on macOS; they are left out on a Mac.
//
// Build: clang -fobjc-arc -framework Foundation -framework Contacts contacts_store.m
#import <Contacts/Contacts.h>
#include <stdio.h>
#include <unistd.h>

static int failures;
#define CHECK(...) do { if (!(__VA_ARGS__)) { failures++; printf("FAIL line %d: %s\n", __LINE__, #__VA_ARGS__); } } while (0)
#define FAILS(expected, ...) do { NSError *error = nil; if (__VA_ARGS__) { failures++; printf("FAIL line %d: no error\n", __LINE__); } \
	else if (![error.domain isEqual:CNErrorDomain] || error.code != (expected)) { failures++; printf("FAIL line %d: %s\n", __LINE__, error.description.UTF8String); } } while (0)

static BOOL onDarling(void) { return access("/Volumes/SystemRoot", F_OK) == 0; }

static id roundTrip(id object, Class cls)
{
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:object requiringSecureCoding:YES error:NULL];
	return data ? [NSKeyedUnarchiver unarchivedObjectOfClass:cls fromData:data error:NULL] : nil;
}

static void testValues(void)
{
	CNContactFetchRequest *request = [[CNContactFetchRequest alloc] initWithKeysToFetch:@[CNContactGivenNameKey]];
	CHECK(request.unifyResults && !request.mutableObjects && request.sortOrder == CNContactSortOrderNone && request.predicate == nil);
	CHECK([request.keysToFetch isEqual:@[CNContactGivenNameKey]]);
	CNMutableGroup *group = [CNMutableGroup new];
	CHECK([group.name isEqual:@""] && [group.identifier hasSuffix:@":ABGroup"] && group.identifier.length == 44);
	group.name = @"Climbers";
	CNGroup *copy = [group copy];
	CHECK(![copy isKindOfClass:CNMutableGroup.class] && [copy isEqual:group] && [[copy mutableCopy] isKindOfClass:CNMutableGroup.class]);
	CHECK([roundTrip(copy, CNGroup.class) isEqual:copy]);
	CNMutableContact *contact = [CNMutableContact new];
	contact.givenName = @"Ann";
	// Only a store evaluates it.
	CHECK([@[contact] filteredArrayUsingPredicate:[CNContact predicateForContactsMatchingName:@"Ann"]].count == 0);
}

static CNContactStore *store;
static NSArray *keys;

static BOOL save(void (^fill)(CNSaveRequest *request), NSError **error)
{
	CNSaveRequest *request = [CNSaveRequest new];
	fill(request);
	return [store executeSaveRequest:request error:error];
}

static NSUInteger count(NSPredicate *predicate)
{
	NSError *error = nil;
	NSArray *found = [store unifiedContactsMatchingPredicate:predicate keysToFetch:keys error:&error];
	if (found == nil)
		printf("  %s\n", error.description.UTF8String);
	return found ? found.count : NSNotFound;
}

static void testStore(void)
{
	store = [CNContactStore new];
	keys = @[CNContactGivenNameKey, CNContactFamilyNameKey, CNContactPhoneNumbersKey, CNContactEmailAddressesKey];
	NSString *family = [@"Zz" stringByAppendingString:[NSUUID.UUID.UUIDString substringToIndex:8]];
	__block int changes = 0;
	[NSNotificationCenter.defaultCenter addObserverForName:CNContactStoreDidChangeNotification object:nil queue:nil usingBlock:^(NSNotification *note) { changes++; }];

	CNMutableContact *ann = [CNMutableContact new], *bob = [CNMutableContact new];
	ann.givenName = @"Ann"; ann.familyName = family; ann.jobTitle = @"Guide";
	ann.phoneNumbers = @[[CNLabeledValue labeledValueWithLabel:CNLabelHome value:[CNPhoneNumber phoneNumberWithStringValue:@"+1 (555) 010-0999"]]];
	ann.emailAddresses = @[[CNLabeledValue labeledValueWithLabel:CNLabelWork value:[family stringByAppendingString:@"@example.com"]]];
	bob.givenName = @"Bob"; bob.familyName = family;
	CNMutableGroup *group = [CNMutableGroup new], *inner = [CNMutableGroup new];
	group.name = @"Climbers"; inner.name = @"Beginners";
	NSError *error = nil;
	CHECK(save(^(CNSaveRequest *r) { [r addContact:bob toContainerWithIdentifier:nil]; [r addContact:ann toContainerWithIdentifier:store.defaultContainerIdentifier];
		[r addGroup:group toContainerWithIdentifier:nil]; [r addGroup:inner toContainerWithIdentifier:nil]; [r addMember:ann toGroup:group]; [r addSubgroup:inner toGroup:group]; }, &error));
	if (error) printf("  %s\n", error.description.UTF8String);

	CNContact *found = [[CNContactStore new] unifiedContactWithIdentifier:ann.identifier keysToFetch:keys error:&error];
	CHECK([found.givenName isEqual:@"Ann"] && ![found isKindOfClass:CNMutableContact.class] && [found.phoneNumbers isEqual:ann.phoneNumbers]);
	CHECK(![found isKeyAvailable:CNContactJobTitleKey]);
	NSString *raised = nil;
	@try { (void)found.jobTitle; } @catch (NSException *e) { raised = e.name; }
	CHECK([raised isEqual:CNContactPropertyNotFetchedExceptionName]);
	found = [store unifiedContactWithIdentifier:ann.identifier keysToFetch:@[[CNContactFormatter descriptorForRequiredKeysForStyle:CNContactFormatterStyleFullName]] error:NULL];
	CHECK([[CNContactFormatter stringFromContact:found style:CNContactFormatterStyleFullName] isEqual:[@"Ann " stringByAppendingString:family]]);

	CHECK(count([CNContact predicateForContactsMatchingName:family]) == 2 && count([CNContact predicateForContactsMatchingName:family.lowercaseString]) == 2);
	CHECK(count([CNContact predicateForContactsWithIdentifiers:@[ann.identifier, @"nobody"]]) == 1);
	CHECK(count([CNContact predicateForContactsMatchingEmailAddress:[family stringByAppendingString:@"@example.com"]]) == 1);
	CHECK(count([CNContact predicateForContactsMatchingPhoneNumber:[CNPhoneNumber phoneNumberWithStringValue:@"+1 (555) 010-0999"]]) >= 1);
	CHECK(count([CNContact predicateForContactsInGroupWithIdentifier:group.identifier]) == 1);
	CHECK([[store groupsMatchingPredicate:[CNGroup predicateForSubgroupsInGroupWithIdentifier:group.identifier] error:NULL] isEqual:@[inner]]);
	CHECK([[[store containersMatchingPredicate:[CNContainer predicateForContainerOfContactWithIdentifier:ann.identifier] error:NULL].firstObject identifier] isEqual:store.defaultContainerIdentifier]);

	CNContactFetchRequest *request = [[CNContactFetchRequest alloc] initWithKeysToFetch:keys];
	request.predicate = [CNContact predicateForContactsMatchingName:family];
	request.sortOrder = CNContactSortOrderGivenName;
	request.mutableObjects = YES;
	NSMutableArray *names = [NSMutableArray array];
	CHECK([store enumerateContactsWithFetchRequest:request error:NULL usingBlock:^(CNContact *c, BOOL *stop) { [names addObject:c.givenName]; CHECK([c isKindOfClass:CNMutableContact.class]); }]);
	CHECK([names isEqual:@[@"Ann", @"Bob"]]);
	__block int calls = 0;
	CHECK([store enumerateContactsWithFetchRequest:request error:NULL usingBlock:^(CNContact *c, BOOL *stop) { calls++; *stop = YES; }] && calls == 1);

	// Updating a contact with some of its keys leaves the others alone.
	CNMutableContact *part = [[store unifiedContactWithIdentifier:ann.identifier keysToFetch:@[CNContactGivenNameKey] error:NULL] mutableCopy];
	part.givenName = @"Anna";
	CHECK(save(^(CNSaveRequest *r) { [r updateContact:part]; }, NULL));
	found = [store unifiedContactWithIdentifier:ann.identifier keysToFetch:@[CNContactGivenNameKey, CNContactFamilyNameKey, CNContactJobTitleKey] error:NULL];
	CHECK([found.givenName isEqual:@"Anna"] && [found.familyName isEqual:family] && [found.jobTitle isEqual:@"Guide"]);

	FAILS(CNErrorCodeRecordDoesNotExist, [store unifiedContactWithIdentifier:@"nobody" keysToFetch:keys error:&error]);
	if (onDarling())
	{
		FAILS(CNErrorCodeInsertedRecordAlreadyExists, save(^(CNSaveRequest *r) { [r addContact:ann toContainerWithIdentifier:nil]; }, &error));
		FAILS(CNErrorCodeRecordDoesNotExist, save(^(CNSaveRequest *r) { [r updateContact:[CNMutableContact new]]; }, &error));
		FAILS(CNErrorCodeParentRecordDoesNotExist, save(^(CNSaveRequest *r) { [r addContact:[CNMutableContact new] toContainerWithIdentifier:@"nowhere"]; }, &error));
		FAILS(CNErrorCodeContainmentCycle, save(^(CNSaveRequest *r) { [r addSubgroup:group toGroup:inner]; }, &error));
		FAILS(CNErrorCodePredicateInvalid, [store unifiedContactsMatchingPredicate:[NSPredicate predicateWithValue:YES] keysToFetch:keys error:&error]);
		// A request that fails changes nothing.
		CNMutableContact *carl = [CNMutableContact new];
		carl.familyName = family;
		CHECK(!save(^(CNSaveRequest *r) { [r addContact:carl toContainerWithIdentifier:nil]; [r addContact:ann toContainerWithIdentifier:nil]; }, NULL));
		CHECK(count([CNContact predicateForContactsMatchingName:family]) == 2);
		CHECK(count([CNContact predicateForContactsMatchingName:[@"ann " stringByAppendingString:[family substringToIndex:6]]]) == 1);
		CHECK(count([CNContact predicateForContactsMatchingName:[family substringFromIndex:1]]) == 0);
	}

	CHECK(save(^(CNSaveRequest *r) { [r deleteContact:part]; [r deleteContact:bob]; [r deleteGroup:inner]; [r deleteGroup:group]; }, NULL));
	CHECK(count([CNContact predicateForContactsMatchingName:family]) == 0);
	CHECK([store groupsMatchingPredicate:[CNGroup predicateForGroupsWithIdentifiers:@[group.identifier, inner.identifier]] error:NULL].count == 0);
	for (int i = 0; i < 50 && changes == 0; i++)
		[NSRunLoop.currentRunLoop runUntilDate:[NSDate dateWithTimeIntervalSinceNow:0.1]];
	CHECK(changes > 0);
}

int main(void)
{
	@autoreleasepool
	{
		testValues();
		if (onDarling() || [CNContactStore authorizationStatusForEntityType:CNEntityTypeContacts] == CNAuthorizationStatusAuthorized)
			testStore();
		else
			puts("no access to contacts: the store is not tested");
		puts(failures ? "FAIL" : "PASS");
	}
	return failures != 0;
}
