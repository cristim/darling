// Prints identifier, direct and transitive supertypes and tags of the UTType constants whose values
// public sources do not give in full. Public API only.
#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>
#include <dlfcn.h>
#include <stdio.h>

int main(void)
{
	static const char *const names[] = { "UTTypeAHAP", "UTTypeGeoJSON", "UTTypeLinkPresentationMetadata",
		"UTTypeDNG", "UTTypeEXR", "UTTypeHEICS", "UTTypeJPEGXL", "UTTypeCSS", "UTTypeTarArchive" };
	@autoreleasepool {
		dlopen("/System/Library/Frameworks/UniformTypeIdentifiers.framework/UniformTypeIdentifiers", RTLD_NOW);
		for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
			void *symbol = dlsym(RTLD_DEFAULT, names[i]);
			UTType *type = symbol ? *(UTType **) symbol : nil;
			printf("%s identifier=%s\n", names[i], type ? type.identifier.UTF8String : "(none)");
			if (type)
				printf("  supertypes=%s\n  tags=%s\n",
					[[type.supertypes.allObjects valueForKey: @"identifier"] componentsJoinedByString: @","].UTF8String,
					type.tags.description.UTF8String);
		}
	}
	return 0;
}
