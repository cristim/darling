// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <UniformTypeIdentifiers/UniformTypeIdentifiers.h>

#define EXPORT __attribute__((visibility("default")))

EXPORT UTType *PFCurrentPlatformLivePhotoBundleType(void)
{
	return [UTType typeWithIdentifier:@"com.apple.private.live-photo-bundle"];
}

EXPORT BOOL PFIsLivePhotoBundleType(UTType *type)
{
	for (NSString *identifier in @[@"com.apple.private.live-photo-bundle", @"com.apple.live-photo-bundle"]) {
		UTType *bundle = [UTType typeWithIdentifier:identifier];
		if (bundle && [type conformsToType:bundle]) return YES;
	}
	return NO;
}

// A library is a directory with one of two extensions that has a directory for its database.
EXPORT BOOL PFIsPotentialPhotoLibraryAtURL(NSURL *url)
{
	NSString *path = url.isFileURL ? url.path : nil;
	BOOL isDirectory = NO;

	if (![@[@"photoslibrary", @"photolibrary"] containsObject:path.pathExtension ?: @""]) return NO;
	return [[NSFileManager defaultManager] fileExistsAtPath:[path stringByAppendingPathComponent:@"database"] isDirectory:&isDirectory]
		&& isDirectory;
}

// The trash of the user and everything in it. Looks at the path only: macOS also says yes when nothing is there.
EXPORT BOOL PFIsLibraryURLInTrash(NSURL *url)
{
	NSString *trash = [NSHomeDirectory() stringByAppendingPathComponent:@".Trash"];
	NSString *path = url.isFileURL ? url.path.stringByStandardizingPath : nil;
	return [path isEqualToString:trash] || [path hasPrefix:[trash stringByAppendingString:@"/"]];
}

// The arguments of these functions are not known.
#define STUB_FUNCTION(name) \
	EXPORT void *name(void) \
	{ \
		NSLog(@"%s is not implemented", #name); \
		return NULL; \
	}

STUB_FUNCTION(PFVideoAVCFObjectBuilderCreateWithVideoAsset)
STUB_FUNCTION(PFVideoAVCFObjectBuilderCopyAVCFAsset)
STUB_FUNCTION(PFVideoAVCFObjectBuilderCreatePlayerItem)
STUB_FUNCTION(PFVideoAVCFObjectBuilderCreateExportSessionWithExportPreset)
