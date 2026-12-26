// Calls functions that apps import, by name and with public types, one case per process. calls list | calls N
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <objc/runtime.h>

static void *load(const char *n) { void *h = dlopen([NSString stringWithFormat:@"/System/Library/PrivateFrameworks/%s.framework/%s", n, n].UTF8String, RTLD_NOW); if (!h) puts(dlerror()); return h; }
static void show(const char *what, id o) { printf("%s -> %s <%s>\n", what, o ? [[o description] UTF8String] : "nil", o ? class_getName(object_getClass(o)) : "-"); }

int main(int argc, char **argv)
{
	@autoreleasepool {
		setvbuf(stdout, NULL, _IOLBF, 0);
		NSArray *texts = @[ @"+14155550123", @"4155550123", @"(415) 555-0123", @"911", @"tel:+14155550123", @"mailto:a@example.com", @"a@example.com", @"A.B@Example.COM", @"mailto:+14155550123", @"", @"x", @"urn:biz:123", @"token:abc/mailto:a@example.com", @"device:1234", @"+442079460958", @"a b@example.com" ];
		static const char *const functions[] = { "IDSCopyIDForPhoneNumber", "IDSCopyIDForEmailAddress", "IDSCopyRawAddressForDestination" };
		NSMutableArray *cases = [NSMutableArray array];
		for (int f = 0; f < 3; f++) { for (NSString *t in texts) [cases addObject:^{ void *h = load("IDS"); id (*c)(id) = dlsym(h, functions[f]); show([NSString stringWithFormat:@"%s(%@)", functions[f], t].UTF8String, c(t)); }]; [cases addObject:^{ void *h = load("IDS"); id (*c)(id) = dlsym(h, functions[f]); show([NSString stringWithFormat:@"%s(nil)", functions[f]].UTF8String, c(nil)); }]; }
		for (NSString *t in @[ @"+14155550123", @"4155550123", @"+442079460958" ]) [cases addObject:^{
			void *h = load("IDS"), *n = load("CorePhoneNumbers"); id (*make)(CFAllocatorRef, id, id) = dlsym(n, "CFPhoneNumberCreate"); id (*c)(id) = dlsym(h, functions[0]);
			show([NSString stringWithFormat:@"IDSCopyIDForPhoneNumber(phone number object %@ in us)", t].UTF8String, c(make(NULL, t, @"us"))); }];
		for (NSString *f in @[ @"IDSCopyForDevice", @"IDSCopyIDForAccount" ]) [cases addObject:^{ void *h = load("IDS"); id (*c)(id) = dlsym(h, f.UTF8String); show([f stringByAppendingString:@"(nil)"].UTF8String, c(nil)); }];
		[cases addObject:^{ void *h = load("BiomeLibrary"); id (*c)(void) = dlsym(h, "BiomeLibrary"); id a = c(); printf("BiomeLibrary() -> <%s>, same object again %d, nil %d\n", a ? class_getName(object_getClass(a)) : "-", a == c(), a == nil); }];
		for (NSString *t in @[ @"com.apple.Music", @"com.apple.TV", @"com.apple.finder", @"org.example.missing", @"" ]) [cases addObject:^{
			void *h = load("ApplicationFirewall"); long (*c)(id, void *, void *) = dlsym(h, "AFGetAppStateByBundleID"); long out[4] = { -7, -7, -7, -7 };
			long r = c(t, out, out + 2); printf("AFGetAppStateByBundleID(%s, out, out2) -> %ld (int %d), out %ld out2 %ld\n", t.UTF8String, r, (int)r, out[0], out[2]); }];
		if (!strcmp(argv[1], "list")) { printf("%lu\n", (unsigned long)cases.count); return 0; }
		((void (^)(void))cases[atoi(argv[1])])();
	}
	return 0;
}
