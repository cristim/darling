// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#include <dlfcn.h>

#define EXPORT extern __attribute__((visibility("default")))
#pragma clang diagnostic ignored "-Wextern-initializer"

// The name of a framework, such as GameKit, or the path of its bundle
static void *openFramework(NSString *name)
{
	if (![name length]) return NULL;
	NSArray *bundles = @[[NSString stringWithFormat:@"/System/Library/Frameworks/%@.framework", name],
		[NSString stringWithFormat:@"/System/Library/PrivateFrameworks/%@.framework", name]];
	// lastPathComponent first: it ignores a slash at the end.
	if ([[[name lastPathComponent] pathExtension] isEqualToString:@"framework"]) {
		if (![name isAbsolutePath]) return NULL;
		bundles = @[name];
	}
	for (NSString *bundle in bundles) {
		// For Mac Catalyst, dlopen would also find a framework that is only in /System/iOSSupport. macOS does not.
		if (![[NSFileManager defaultManager] fileExistsAtPath:bundle]) continue;
		NSString *binary = [[bundle lastPathComponent] stringByDeletingPathExtension];
		void *framework = dlopen([[bundle stringByAppendingPathComponent:binary] fileSystemRepresentation], RTLD_LAZY);
		if (framework) return framework;
	}
	return NULL;
}

// A class that is loaded already is found with any framework name.
EXPORT Class CUTWeakLinkClass(NSString *name, NSString *framework)
{
	openFramework(framework);
	return name ? NSClassFromString(name) : Nil;
}

EXPORT void *CUTWeakLinkSymbol(const char *name, NSString *framework)
{
	void *handle = openFramework(framework);
	return handle && name ? dlsym(handle, name) : NULL;
}
