// more CASE [ARGUMENT...]: one call per process, with public types only. Argument types are guesses from the names.
#import <Foundation/Foundation.h>
#import <dlfcn.h>

static void *lib(const char *name)
{
	return dlopen([NSString stringWithFormat:@"/System/Library/PrivateFrameworks/%s.framework/%s", name, name].UTF8String, RTLD_NOW);
}
static void show(const char *label, const void *object)
{
	if (!object) { printf("%s nil\n", label); return; }
	printf("%s present\n", label); fflush(stdout);
	CFStringRef type = CFCopyTypeIDDescription(CFGetTypeID(object));
	printf("%s %s %s: %s\n", label, object_getClassName((__bridge id)object), [(__bridge NSString *)type UTF8String], [[(__bridge id)object description] UTF8String]);
}
static void *text(const char *a) { return strcmp(a, "nil") ? (__bridge_retained void *)@(a) : NULL; }

int main(int argc, char **argv)
{
	@autoreleasepool {
		NSString *test = @(argv[1]);
		void *phone = lib("CorePhoneNumbers"), *photos = lib("PhotosFormats"), *filter = lib("CommunicationsFilter");
		if (!phone || !photos || !filter) { puts(dlerror()); return 2; }
		if ([test hasPrefix:@"phone"]) {
			void *(*create)(CFAllocatorRef, void *, void *) = dlsym(phone, "CFPhoneNumberCreate");
			void *(*string)(CFAllocatorRef, void *, long) = dlsym(phone, "CFPhoneNumberCreateString");
			void *number = create(NULL, text(argv[2]), text(argv[3]));
			show("number", number);
			if (!number) return 0;
			fflush(stdout);
			if ([test isEqual:@"phone"]) {
				show("formatted", ((void *(*)(void *))dlsym(phone, "CFPhoneNumberCopyFormattedRepresentation"))(number)); fflush(stdout);
				show("unformatted", ((void *(*)(void *))dlsym(phone, "CFPhoneNumberCopyUnformattedRepresentation"))(number)); fflush(stdout);
			} else if ([test isEqual:@"phone-style"]) {
				show(argv[4], string(NULL, number, atol(argv[4])));
			} else if ([test isEqual:@"phone-filter"]) {
				show("item", ((void *(*)(void *))dlsym(filter, "CMFItemCreateWithPhoneNumber"))(number));
			}
		} else if ([test isEqual:@"guess"]) {
			show("country", ((void *(*)(void *))dlsym(phone, "PNCopyBestGuessCountryCodeForNumber"))(text(argv[2])));
		} else if ([test isEqual:@"live-type"]) {
			show("type", ((void *(*)(void))dlsym(photos, "PFCurrentPlatformLivePhotoBundleType"))());
		} else if ([test isEqual:@"is-live"]) {
			printf("%d\n", ((BOOL (*)(void *))dlsym(photos, "PFIsLivePhotoBundleType"))(text(argv[2])));
		} else {
			NSURL *url = strcmp(argv[2], "nil") ? [NSURL fileURLWithPath:@(argv[2])] : nil;
			printf("%d\n", ((BOOL (*)(void *))dlsym(photos, argv[1]))((__bridge void *)url));
		}
	}
	return 0;
}
