// filter CASE [ARGUMENT...]: one call of a CommunicationsFilter name that apps import, per process. Argument types are guesses from the names.
#import <Foundation/Foundation.h>
#import <dlfcn.h>

static void show(const char *label, const void *object)
{
	if (!object) { printf("%s nil\n", label); return; }
	printf("%s present\n", label); fflush(stdout);
	CFTypeID type = CFGetTypeID(object);
	CFStringRef name = CFCopyTypeIDDescription(type);
	printf("%s class %s, CF type %s, %s\n", label, object_getClassName((__bridge id)object), [(__bridge NSString *)name UTF8String], [[(__bridge id)object description] UTF8String]);
}

int main(int argc, char **argv)
{
	@autoreleasepool {
		void *handle = dlopen("/System/Library/PrivateFrameworks/CommunicationsFilter.framework/CommunicationsFilter", RTLD_NOW);
		if (!handle) { puts(dlerror()); return 2; }
		NSString *test = @(argv[1]);
		if ([test isEqual:@"data"]) {
			void **symbol = dlsym(handle, "CMFSyncAgentBlockListUpdated");
			printf("symbol %d first word %s\n", symbol != NULL, symbol && *symbol ? "not zero" : "zero"); fflush(stdout);
			show("value", *symbol);
			return 0;
		}
		void *(*create)(void *, void *, void *) = (void *(*)(void *, void *, void *))dlsym(handle, argv[1]);
		void *first = strcmp(argv[2], "nil") ? (__bridge_retained void *)@(argv[2]) : NULL;
		void *second = argc > 3 && strcmp(argv[3], "nil") ? (__bridge_retained void *)@(argv[3]) : NULL;
		void *item = create(first, second, NULL);
		show("item", item);
		void *again = create(first, second, NULL);
		if (item && again) printf("equal to a second one %d, same object %d\n", CFEqual(item, again), item == again);
		if (item && argc > 4 && !strcmp(argv[4], "add")) {
			fflush(stdout);
			void *(*add)(void *, void *, void *) = (void *(*)(void *, void *, void *))dlsym(handle, "CMFBlockListAddItemForAllServices");
			unsigned long result = (unsigned long)add(item, NULL, NULL);
			printf("add returned, low byte %lu\n", result & 0xff);
		}
	}
	return 0;
}
