// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <AppKit/AppKit.h>
#import <darling-stub-class.h>

// Stub: the methods of this class are not known.
DARLING_STUB_CLASS(LUI2MultiWindowController)

// An image of that size, or of the size of the picture when the size is zero. Despite the name it is an NSImage.
__attribute__((visibility("default"))) NSImage *LUICreateImageOfSizeFromCGImage(CGImageRef image, CGSize size)
{
	if (!image || !CGImageGetWidth(image) || !CGImageGetHeight(image)) return nil;
	if (size.width == 0 && size.height == 0) size = CGSizeMake(CGImageGetWidth(image), CGImageGetHeight(image));
	return [[NSImage alloc] initWithCGImage:image size:NSSizeFromCGSize(size)];
}

// macOS returns a picture of the size of the screen. Darling has no lock screen and no picture for it.
__attribute__((visibility("default"))) CGImageRef LUICopyDesktopPictureForScreenLock(void)
{
	NSLog(@"LoginUIKit: LUICopyDesktopPictureForScreenLock is a stub");
	return NULL;
}
