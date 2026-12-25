// CFLAGS: -framework Foundation
/*
This file is part of Darling.

Copyright (C) 2026 Lubos Dolezel

Darling is free software: you can redistribute it and/or modify
it under the terms of the GNU General Public License as published by
the Free Software Foundation, either version 3 of the License, or
(at your option) any later version.

Darling is distributed in the hope that it will be useful,
but WITHOUT ANY WARRANTY; without even the implied warranty of
MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
GNU General Public License for more details.

You should have received a copy of the GNU General Public License
along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/
/* The constants, components, groups and configuration of UITextFormattingViewController, as on macOS 26.7.3.  All is
 * looked up at run time: UIKit is an iOSSupport framework, and the SDK marks these unavailable to Mac Catalyst. */
#import <Foundation/Foundation.h>
#import <objc/message.h>
#import <objc/runtime.h>
#include <dlfcn.h>
#include <stdio.h>

static int failures;
#define CHECK(condition) do { if (!(condition)) { printf("FAIL line %d: %s\n", __LINE__, #condition); failures++; } } while (0)

static Class class(NSString *suffix)
{
	return NSClassFromString([@"UITextFormattingViewController" stringByAppendingString:suffix]);
}

static NSString *key(NSString *name)
{
	return name == nil ? nil : [NSString stringWithFormat:@"UITextFormattingViewController%@Component", name];
}

static id component(NSString *name, NSInteger size)
{
	return ((id (*)(id, SEL, id, NSInteger))objc_msgSend)([class(@"Component") alloc],
		NSSelectorFromString(@"initWithComponentKey:preferredSize:"), key(name), size);
}

static id group(NSArray *components)
{
	return ((id (*)(id, SEL, id))objc_msgSend)([class(@"ComponentGroup") alloc],
		NSSelectorFromString(@"initWithComponents:"), components);
}

static id coded(id object)
{
	NSData *data = [NSKeyedArchiver archivedDataWithRootObject:object requiringSecureCoding:YES error:NULL];
	return data != nil ? [NSKeyedUnarchiver unarchivedObjectOfClass:[object class] fromData:data error:NULL] : nil;
}

int main(void)
{
	@autoreleasepool {
		if (!dlopen("/System/iOSSupport/System/Library/Frameworks/UIKit.framework/UIKit", RTLD_NOW | RTLD_GLOBAL)) {
			printf("FAIL: dlopen: %s\n", dlerror());
			return 1;
		}
		for (NSString *name in @[@"FormattingStyles", @"FontAttributes", @"FontPicker", @"FontSize", @"FontPointSize",
		                         @"TextAlignment", @"TextAlignmentAndJustification", @"TextIndentation", @"LineHeight",
		                         @"ListStyles", @"TextColor", @"Highlight", @"HighlightPicker"]) {
			NSString **value = (NSString **)dlsym(RTLD_DEFAULT, [[key(name) stringByAppendingString:@"Key"] UTF8String]);
			if (value == NULL || ![*value isEqualToString:key(name)]) {
				printf("FAIL: %s: %s\n", [name UTF8String], value != NULL ? [*value UTF8String] : "no symbol");
				failures++;
			}
		}

		id a = component(@"FontSize", 2), b = component(@"FontSize", 2), c = [a copy], d = coded(a);
		printf("same values: equal %d hash %d\n", [a isEqual:b], [a hash] == [b hash]);
		printf("self: equal %d\n", [a isEqual:a]);
		printf("copy: same %d equal %d hash %d key %s size %s\n", a == c, [a isEqual:c], [a hash] == [c hash],
			[[c valueForKey:@"componentKey"] UTF8String], [[[c valueForKey:@"preferredSize"] description] UTF8String]);
		printf("coded: %s equal %d key %s size %s\n", object_getClassName(d), [a isEqual:d],
			[[d valueForKey:@"componentKey"] UTF8String], [[[d valueForKey:@"preferredSize"] description] UTF8String]);
		printf("other size equal %d other key equal %d\n", [a isEqual:component(@"FontSize", 3)], [a isEqual:component(@"FontPicker", 2)]);
		printf("nil key: equal %d; other size %d\n", [[class(@"Component") new] isEqual:[class(@"Component") new]],
			[component(nil, 2) isEqual:component(nil, 3)]);
		NSMutableString *mutable = [@"abc" mutableCopy];
		id e = ((id (*)(id, SEL, id, NSInteger))objc_msgSend)([class(@"Component") alloc], NSSelectorFromString(@"initWithComponentKey:preferredSize:"), mutable, 1);
		id f = ((id (*)(id, SEL, id, NSInteger))objc_msgSend)([class(@"Component") alloc], NSSelectorFromString(@"initWithComponentKey:preferredSize:"), @"abc", 1);
		printf("literal and mutable key: equal %d\n", [e isEqual:f]);
		id g = group(@[a]), h = group(@[a]), k = [g copy], l = coded(g);
		printf("group: same components equal %d copy same %d equal %d count %lu; coded %s count %lu\n", [g isEqual:h], g == k, [g isEqual:k],
			[[k valueForKey:@"components"] count], object_getClassName(l), [[l valueForKey:@"components"] count]);
		printf("copy shares component %d\n", [[k valueForKey:@"components"] firstObject] == a);
		id n = ((id (*)(id, SEL, id))objc_msgSend)([class(@"Configuration") alloc], NSSelectorFromString(@"initWithGroups:"), @[g]);
		id q = ((id (*)(id, SEL, id))objc_msgSend)([class(@"Configuration") alloc], NSSelectorFromString(@"initWithGroups:"), @[g]);
		id o = [n copy];
		printf("configuration: same groups equal %d copy same %d equal %d shares group %d coded groups %lu\n", [n isEqual:q], n == o, [n isEqual:o],
			[[o valueForKey:@"groups"] firstObject] == g, [[coded(n) valueForKey:@"groups"] count]);
		[n setValue:[[NSClassFromString(@"UIFontPickerViewControllerConfiguration") alloc] init] forKey:@"fontPickerConfiguration"];
		printf("coded font picker configuration %s\n", object_getClassName([coded(n) valueForKey:@"fontPickerConfiguration"]));
	}
	printf(failures == 0 ? "PASS\n" : "%d checks failed\n", failures);
	return failures != 0;
}
