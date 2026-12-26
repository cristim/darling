// For each name that apps import: is it code or data, which text does a string constant hold, and what is the superclass of a class?
// Uses dlsym, the protection of the page, and the public Objective-C runtime. No code is read.
#import <Foundation/Foundation.h>
#import <dlfcn.h>
#import <mach/mach.h>
#import <mach/mach_vm.h>
#import <objc/runtime.h>

static vm_prot_t protection(const void *p)
{
	mach_vm_address_t address = (mach_vm_address_t)p;
	mach_vm_size_t size = 0;
	natural_t depth = 64;
	vm_region_submap_info_data_64_t info;
	mach_msg_type_number_t count = VM_REGION_SUBMAP_INFO_COUNT_64;
	if (mach_vm_region_recurse(mach_task_self(), &address, &size, &depth, (vm_region_recurse_info_t)&info, &count) != KERN_SUCCESS
		|| address > (mach_vm_address_t)p) return 0;
	return info.protection;
}

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IOLBF, 0);
	@autoreleasepool {
		void *handle = dlopen(argv[2], RTLD_NOW);
		if (!handle) { puts(dlerror()); return 1; }
		puts("loaded");
		NSString *list = [NSString stringWithContentsOfFile:[@(argv[1]) stringByAppendingString:@".txt"] encoding:NSUTF8StringEncoding error:NULL];
		for (NSString *line in [list componentsSeparatedByString:@"\n"]) {
			if (![line hasPrefix:@"_"]) continue;
			NSString *name = [line substringFromIndex:1];
			if ([name hasPrefix:@"OBJC_CLASS_$_"]) {
				NSString *className = [name substringFromIndex:13];
				Class class = NSClassFromString(className);
				Class parent = class ? class_getSuperclass(class) : Nil;
				printf("class\t%s", className.UTF8String);
				if (!class) printf("\tMISSING");
				for (; parent; parent = class_getSuperclass(parent)) printf("\t%s", class_getName(parent));
				printf("\n");
				continue;
			}
			void *symbol = dlsym(handle, name.UTF8String);
			if (!symbol) { printf("missing\t%s\n", name.UTF8String); continue; }
			if (protection(symbol) & VM_PROT_EXECUTE) { printf("function\t%s\n", name.UTF8String); continue; }
			if ([name containsString:@"ViewLength"]) { printf("length\t%s\t%.17g\n", name.UTF8String, *(const CGFloat *)symbol); continue; }
			if ([name containsString:@"ViewSize"]) { const CGSize *size = symbol; printf("size\t%s\t%.17g x %.17g\n", name.UTF8String, size->width, size->height); continue; }
			const void *pointer = *(const void *const *)symbol;
			// Only the names of notifications and keys are read as objects.
			BOOL text = [name hasSuffix:@"Notification"] || [name hasSuffix:@"Key"] || [name hasPrefix:@"APSEnvironment"] || [name hasSuffix:@"StoreIdentifier"] || [name hasSuffix:@"Extension"] || [name hasSuffix:@"BundleType"];
			if (text && pointer && protection(pointer)) {
				id object = (__bridge id)pointer;
				if ([object isKindOfClass:NSString.class]) { printf("string\t%s\t%s\n", name.UTF8String, [object UTF8String]); continue; }
			}
			printf("data\t%s\n", name.UTF8String);
		}
	}
	return 0;
}
