#import <Foundation/Foundation.h>
#import <dlfcn.h>
int main(void)
{
	@autoreleasepool {
		for (NSString *path in @[@"/System/Library/Frameworks/WidgetKit.framework/WidgetKit", @"/System/iOSSupport/System/Library/Frameworks/WidgetKit.framework/WidgetKit"]) {
			void *handle = dlopen(path.UTF8String, RTLD_NOW);
			printf("%s %s\n", path.UTF8String, handle ? "loaded" : dlerror());
			for (NSString *name in @[@"WGWidgetUserInfoKeyKind", @"WGWidgetUserInfoKeyFamily"]) {
				void *symbol = handle ? dlsym(handle, name.UTF8String) : NULL;
				NSString *value = symbol ? (__bridge NSString *)*(void **)symbol : nil;
				printf("key %s = %s\n", name.UTF8String, value ? value.UTF8String : "MISSING");
			}
		}
	}
	return 0;
}
