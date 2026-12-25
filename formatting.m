// Prints the public constants and the default configuration of UITextFormattingViewController, found at run time
// because the SDK marks them unavailable to Mac Catalyst; and the superclasses of UIKit's backdrop layer.
#import <UIKit/UIKit.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <stdio.h>
#define get(o, s, T) ((T (*)(id, SEL))objc_msgSend)(o, sel_registerName(s))
int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		for (Class c = objc_getClass("UICABackdropLayer"); c; c = class_getSuperclass(c))
			printf("%s ", class_getName(c));
		printf("\n");
		char line[256];
		while (fgets(line, sizeof line, stdin)) {
			line[strcspn(line, "\n")] = 0;
			NSString *const __unsafe_unretained *p = (NSString *const __unsafe_unretained *)dlsym(RTLD_DEFAULT, line);
			printf("%s = %s\n", line, p ? [*p description].UTF8String : "MISSING");
		}
		id c = [NSClassFromString(@"UITextFormattingViewControllerConfiguration") new];
		for (id g in get(c, "groups", NSArray *)) {
			printf("group");
			for (id e in get(g, "components", NSArray *))
				printf(" %s/%ld", get(e, "componentKey", NSString *).UTF8String, (long)get(e, "preferredSize", NSInteger));
			printf("\n");
		}
		printf("font picker configuration %s\n", get(c, "fontPickerConfiguration", id) ? "set" : "nil");
		for (NSString *n in @[@"Component", @"ComponentGroup", @"Configuration"]) {
			Class k = NSClassFromString([@"UITextFormattingViewController" stringByAppendingString:n]);
			id o = [k new], d = [NSKeyedArchiver archivedDataWithRootObject:o requiringSecureCoding:YES error:NULL];
			id r = d ? [NSKeyedUnarchiver unarchivedObjectOfClass:k fromData:d error:NULL] : nil;
			printf("%s copy same %d equal %d archives %d round trip equal %d\n", class_getName(k), [o copy] == o,
				[[o copy] isEqual:o], d != nil, [r isEqual:o]);
		}
	}
	return 0;
}
