/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Developers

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

// QLSeamlessDocumentOpener is not in Apple's public headers, so it has no header here.
#import <Foundation/Foundation.h>
#import <AppKit/AppKit.h>
#import <darling-stub-forwarding.h>

// The instance variable is declared in the interface: the 32-bit Objective-C runtime (i386, which Darling builds QuickLookUI for)
// has no instance variables in an @implementation block.
@interface QLSeamlessDocumentOpener : NSObject
{
@private
	NSURL *_url;
	BOOL _openingDocument;
	BOOL _loadingDocument;
	BOOL _adjustsWindowPosition;
}
+ (id)seamlessDocumentOpenerForURL:(NSURL *)url;
+ (BOOL)isSeamlesslyOpeningDocuments;
- (void)showWindow:(NSWindow *)window contentFrame:(NSRect)frame withBlock:(void (^)(void))block;
- (void)beginDocumentOpening;
- (void)beginDocumentLoading;
- (void)endDocumentOpening;
- (void)setAutomaticallyAdjustWindowPosition:(BOOL)flag;
- (NSDictionary *)displayState;
@end

static NSInteger gSeamlessOpenDepth = 0;

@implementation QLSeamlessDocumentOpener

// Observed on macOS 26.1: the class method exists and returns a non-nil opener for a file, a
// directory and an empty .xcodeproj. Xcode calls it at launch from -[NSApplication finishLaunching].
// The URL is only kept.
+ (id)seamlessDocumentOpenerForURL:(NSURL *)url
{
	QLSeamlessDocumentOpener *opener = [[[self alloc] init] autorelease];
	opener->_url = [url copy];
	return opener;
}

// Observed on macOS 26.1: class method returning BOOL (types B16@0:8), NO at rest; not an instance
// method. Active depth tracking around -showWindow:contentFrame:withBlock: is inferred from that
// method's existing guessed implementation.
+ (BOOL)isSeamlesslyOpeningDocuments
{
	return __atomic_load_n(&gSeamlessOpenDepth, __ATOMIC_ACQUIRE) > 0;
}

// GUESS: both the signature and the behaviour are inferred from the selector name and from Xcode
// calling it (observed as an unimplemented stub) before its workspace window appears; the macOS
// implementation was not inspected. Darling has no seamless open animation, so make the window key and
// front, then run the block as the completion. contentFrame is ignored: Xcode already sets the
// window frame, and what the frame means here is itself a guess.
- (void)showWindow:(NSWindow *)window contentFrame:(NSRect)frame withBlock:(void (^)(void))block
{
	__atomic_add_fetch(&gSeamlessOpenDepth, 1, __ATOMIC_ACQ_REL);
	@try {
		if (window != nil) {
			[window makeKeyAndOrderFront: nil];
		}
		if (block != NULL) {
			block();
		}
	} @finally {
		__atomic_sub_fetch(&gSeamlessOpenDepth, 1, __ATOMIC_ACQ_REL);
	}
}

// GUESS, all five: macOS Preview sends these (seen as unimplemented stubs, in this order: begin opening, set, begin loading,
// end opening, display state); nothing was measured on macOS, so names are all that is known of the signatures. The
// state is only kept: Darling has no seamless opening animation that would read it.
- (void)beginDocumentOpening
{
	_openingDocument = YES;
}

- (void)beginDocumentLoading
{
	_loadingDocument = YES;
}

- (void)endDocumentOpening
{
	_openingDocument = NO;
	_loadingDocument = NO;
}

- (void)setAutomaticallyAdjustWindowPosition:(BOOL)flag
{
	_adjustsWindowPosition = flag;
}

// GUESS: a dictionary, because QuickLook exports keys named QLSeamlessOpeningDisplayState...Key. It is empty: there is no
// state of an opening animation to report (no screen frame, scroll position or page).
- (NSDictionary *)displayState
{
	return [NSDictionary dictionary];
}

- (void)dealloc
{
	[_url release];
	[super dealloc];
}

// Observed on macOS 26.1: instances respond to none of openDocument:, openDocumentAtURL:, open,
// open:, openURL: or openerForDocument:. The rest of the interface was not enumerated, so every
// other selector is answered with nil.
- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
	return [super methodSignatureForSelector: aSelector] ?: DarlingStubMethodSignature(aSelector);
}

- (void)forwardInvocation:(NSInvocation *)anInvocation
{
	DarlingStubForwardInvocation(self, anInvocation);
}

+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector
{
	return [super methodSignatureForSelector: aSelector] ?: DarlingStubMethodSignature(aSelector);
}

+ (void)forwardInvocation:(NSInvocation *)anInvocation
{
	DarlingStubForwardInvocation(self, anInvocation);
}

@end
