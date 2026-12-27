#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <dlfcn.h>
int main(void) {
	const char *libs[] = {"HomeAccessoryControlUI", "HomeUI", "Home", NULL};
	for (int i = 0; libs[i]; i++) {
		NSString *p = [NSString stringWithFormat:@"/System/iOSSupport/System/Library/PrivateFrameworks/%s.framework/%s", libs[i], libs[i]];
		printf("dlopen %s %s\n", libs[i], dlopen(p.UTF8String, RTLD_NOW) ? "yes" : "no");
	}
	const char *cls[] = {"HomeAccessoryControlUI.AccessoryControlViewController", "HomeUI.DashboardContext", "HomeUI.AccessoryControlsHelper",
		"HomeUI.DashboardPresentationManager", "HomeUI.ActionSetAccessoryPickerViewController", "HomeUI.DataModelAccessoryControlViewController", NULL};
	for (int i = 0; cls[i]; i++) {
		Class c = objc_getClass(cls[i]);
		printf("class %s", cls[i]);
		for (; c; c = class_getSuperclass(c)) printf(" < %s", class_getName(c));
		printf("\n");
	}
	return 0;
}
