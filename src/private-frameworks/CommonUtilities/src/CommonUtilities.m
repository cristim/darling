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
	if ([[name pathExtension] isEqualToString:@"framework"]) {
		NSString *binary = [[name lastPathComponent] stringByDeletingPathExtension];
		return [name isAbsolutePath] ? dlopen([[name stringByAppendingPathComponent:binary] fileSystemRepresentation], RTLD_LAZY) : NULL;
	}
	for (NSString *directory in @[@"Frameworks", @"PrivateFrameworks"]) {
		NSString *path = [NSString stringWithFormat:@"/System/Library/%@/%@.framework/%@", directory, name, name];
		void *framework = dlopen([path fileSystemRepresentation], RTLD_LAZY);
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
