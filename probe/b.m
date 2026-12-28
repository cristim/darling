#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <objc/runtime.h>
#include <stdio.h>
#include <string.h>

static int protection(const void *address)
{
	mach_vm_address_t start = (mach_vm_address_t)address;
	mach_vm_size_t size = 0;
	natural_t depth = 16;
	vm_region_submap_info_data_64_t info;
	mach_msg_type_number_t count = VM_REGION_SUBMAP_INFO_COUNT_64;
	if (mach_vm_region_recurse(mach_task_self(), &start, &size, &depth, (vm_region_recurse_info_t)&info, &count))
		return -1;
	return info.protection;
}

static void describe(id value)
{
	printf("PASS class %s, isString %d, isURL %d\n", class_getName(object_getClass(value)),
		[value isKindOfClass:[NSString class]], [value isKindOfClass:[NSURL class]]);
	NSString *text = [value isKindOfClass:[NSURL class]] ? [(NSURL *)value absoluteString] : value;
	if (![text isKindOfClass:[NSString class]]) return;
	printf("PASS length %lu, fileURL %d\n", (unsigned long)text.length,
		[value isKindOfClass:[NSURL class]] && [(NSURL *)value isFileURL]);
	NSArray *guesses = @[@"TUBlocklistURL", @"TUBlocklistURLKey", @"blocklistURL", @"BlocklistURL",
		@"x-apple.systempreferences:com.apple.FaceTime-Settings.extension",
		@"x-apple.systempreferences:com.apple.FaceTime-Settings.extension?blocked",
		@"x-apple.systempreferences:com.apple.preference.facetime",
		@"prefs:root=Phone&path=CALL_BLOCKING_AND_IDENTIFICATION", @"facetime://blocklist",
		@"x-apple.systempreferences:com.apple.FaceTime-Settings.extension?BlockedContacts",
		@"com.apple.TelephonyUtilities.blocklist", @"/var/mobile/Library/Preferences/com.apple.cmfsyncagent.plist"];
	for (NSString *guess in guesses)
		printf("PASS %s guess %lu\n", [text isEqual:guess] ? "equal" : "notequal", (unsigned long)[guesses indexOfObject:guess]);
}

int main(void)
{
	@autoreleasepool {
		setvbuf(stdout, NULL, _IONBF, 0);
		void *handle = dlopen("/System/Library/PrivateFrameworks/TelephonyUtilities.framework/TelephonyUtilities", RTLD_NOW);
		void *symbol = handle ? dlsym(handle, "TUBlocklistURL") : NULL;
		if (!symbol) { puts("FAIL no symbol"); return 1; }
		int p = protection(symbol);
		printf("PASS protection r%d w%d x%d\n", !!(p & VM_PROT_READ), !!(p & VM_PROT_WRITE), !!(p & VM_PROT_EXECUTE));
		@try {
			// Data is not executable. A function is called without arguments.
			id value = (p & VM_PROT_EXECUTE) ? ((id (*)(void))symbol)() : *(id __unsafe_unretained *)symbol;
			if (value) describe(value); else puts("PASS nil");
		} @catch (NSException *e) { puts("FAIL exception"); }
		void *cloud = dlopen("/System/Library/Frameworks/CloudKit.framework/CloudKit", RTLD_NOW);
		NSString *const *domain = cloud ? (NSString *const *)dlsym(cloud, "CKInternalErrorDomain") : NULL;
		printf("%s CKInternalErrorDomain equals its name\n", domain && [*domain isEqual:@"CKInternalErrorDomain"] ? "PASS" : "FAIL");
	}
	return 0;
}
