#import <AddressBook/AddressBook.h>
#import <Contacts/Contacts.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <spawn.h>
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>

typedef CNContact *(^Convert)(ABPerson *);

static void say(const char *what, BOOL yes) { printf("%s: %s\n", what, yes ? "yes" : "no"); }

static BOOL inherits(Class cls, Class base)
{
	for (; cls; cls = class_getSuperclass(cls))
		if (cls == base) return YES;
	return NO;
}

#define ASK(what, ...) do { @try { say(what, (__VA_ARGS__)); } @catch (id e) { printf("%s: raised\n", what); } } while (0)

static ABPerson *makePerson(BOOL company)
{
	ABPerson *person = [[ABPerson alloc] init];
	ABMutableMultiValue *phones = [[ABMutableMultiValue alloc] init];
	[phones addValue:@"555 0100" withLabel:CNLabelWork];
	[phones addValue:@"555 0101" withLabel:CNLabelHome];
	ABMutableMultiValue *mail = [[ABMutableMultiValue alloc] init];
	[mail addValue:@"ada@example.com" withLabel:CNLabelHome];
	[mail addValue:@"ada@example.org" withLabel:CNLabelWork];
	[person setValue:@"Ada" forProperty:kABFirstNameProperty];
	[person setValue:@"Byron" forProperty:kABMiddleNameProperty];
	[person setValue:@"King" forProperty:kABLastNameProperty];
	[person setValue:@"Analytical Engines" forProperty:kABOrganizationProperty];
	[person setValue:phones forProperty:kABPhoneProperty];
	[person setValue:mail forProperty:kABEmailProperty];
	if (company)
		[person setValue:@(kABShowAsCompany) forProperty:kABPersonFlags];
	return person;
}

static void convert(Convert block, BOOL company)
{
	printf("-- company flag %s\n", company ? "set" : "not set");
	ABPerson *person = makePerson(company);
	say("person made", person != nil);
	CNContact *c = block(person);
	say("result nil", c == nil);
	if (!c) return;
	BOOL isContact = [c isKindOfClass:[CNContact class]];
	say("result is CNContact", isContact);
	if (!isContact) return;
	ASK("given equal", [c.givenName isEqualToString:@"Ada"]);
	ASK("middle equal", [c.middleName isEqualToString:@"Byron"]);
	ASK("family equal", [c.familyName isEqualToString:@"King"]);
	ASK("organization equal", [c.organizationName isEqualToString:@"Analytical Engines"]);
	ASK("two phones", c.phoneNumbers.count == 2);
	ASK("phone values equal", [[c.phoneNumbers valueForKeyPath:@"value.stringValue"] isEqual:@[@"555 0100", @"555 0101"]]);
	ASK("phone labels equal", [[c.phoneNumbers valueForKey:@"label"] isEqual:@[CNLabelWork, CNLabelHome]]);
	ASK("two mails", c.emailAddresses.count == 2);
	ASK("mail values equal", [[c.emailAddresses valueForKey:@"value"] isEqual:@[@"ada@example.com", @"ada@example.org"]]);
	ASK("mail labels equal", [[c.emailAddresses valueForKey:@"label"] isEqual:@[CNLabelHome, CNLabelWork]]);
	ASK("type is organization", c.contactType == CNContactTypeOrganization);
	ASK("identifier equals uniqueId", [c.identifier isEqualToString:person.uniqueId]);
}

extern char **environ;

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		void *handle = dlopen("/System/Library/Frameworks/ContactsUI.framework/ContactsUI", RTLD_NOW);
		void **symbol = handle ? dlsym(handle, "sCNUIConvertABPersonToCNContact") : NULL;
		if (!symbol || !*symbol) { puts("value: none"); return 1; }
		id value = (__bridge id)*symbol;
		Class cls = object_getClass(value);
		BOOL global = cls == NSClassFromString(@"__NSGlobalBlock__");
		BOOL block = inherits(cls, NSClassFromString(@"NSBlock"));
		if (argc == 1) {
			say("global block", global);
			say("block", block);
			if (!block) { say("string", inherits(cls, [NSString class])); return 0; }
			for (const char *mode = "bdc"; *mode; mode++) {
				char arg[2] = { *mode, 0 };
				char *args[] = { argv[0], arg, NULL };
				pid_t pid;
				int status = 0;
				if (posix_spawn(&pid, argv[0], NULL, NULL, args, environ) || waitpid(pid, &status, 0) != pid) { puts("child: not run"); continue; }
				if (WIFSIGNALED(status)) printf("child %s: signal %d\n", arg, WTERMSIG(status));
			}
			return 0;
		}
		if (!block) return 1;
		alarm(25);
		@try {
			if (argv[1][0] == 'c') {
				puts("-- nil argument");
				CNContact *c = ((Convert)value)(nil);
				say("result nil", c == nil);
				if (c) say("result is CNContact", [c isKindOfClass:[CNContact class]]);
			} else {
				convert((Convert)value, argv[1][0] == 'd');
			}
		} @catch (id e) {
			puts("call: raised");
		}
	}
	return 0;
}
