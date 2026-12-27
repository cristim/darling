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
		NSArray *texts = @[ @"mailto:A.B@Example.COM", @"MAILTO:a@example.com", @"tel:4155550123", @"tel:(415) 555-0123", @"tel:", @"TEL:+14155550123", @" a@example.com ", @"Ä@example.com", @"token:abc", @"token:abc/tel:+14155550123", @"token:abc/mailto:a@example.com/mailto:b@example.com", @"self-token:abc/mailto:a@example.com", @"device:1234/mailto:a@example.com", @"group:12", @"pseud:abc", @"mailto:", @"14155550123", @"0301234567", @"030 1234567", @"4915112345678", @"+4915112345678", @"0114915112345678", @"4155550123,,99", @"#31#4155550123", @"1800FLOWERS", @"12345", @"/", @"abc/def" ];
		static const char *const functions[] = { "IDSCopyIDForPhoneNumber", "IDSCopyIDForEmailAddress", "IDSCopyRawAddressForDestination" };
		NSMutableArray *cases = [NSMutableArray array];
		for (int f = 0; f < 3; f++) { for (NSString *t in texts) [cases addObject:^{ void *h = load("IDS"); id (*c)(id) = dlsym(h, functions[f]); show([NSString stringWithFormat:@"%s(%@)", functions[f], t].UTF8String, c(t)); }]; [cases addObject:^{ void *h = load("IDS"); id (*c)(id) = dlsym(h, functions[f]); show([NSString stringWithFormat:@"%s(nil)", functions[f]].UTF8String, c(nil)); }]; }
		if (!strcmp(argv[1], "list")) { printf("%lu\n", (unsigned long)cases.count); return 0; }
		((void (^)(void))cases[atoi(argv[1])])();
	}
	return 0;
}
