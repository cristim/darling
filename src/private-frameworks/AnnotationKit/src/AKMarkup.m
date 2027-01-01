/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

// The control of toolbar type 12 marks the selected text. Which view is meant is decided at the click,
// from the window the control is in then: an application may take the control from one controller and
// show the document with another. All wording, the colours and the choices are Darling's own (GUESS).
// Test: tests/src/pdfkit_markup.m

#import "AKInternal.h"

// What PDFKit's view does for the control.
@interface NSView (DarlingMarkup)
- (BOOL)_darlingCanMarkSelection;
- (BOOL)_darlingMarkSelectionWithType:(NSString *)type color:(NSColor *)color;
@end

typedef struct {
	NSString *title, *type;
	CGFloat red, green, blue;
} AKMarkChoice;

// The first is what the button does before anything was chosen. A nil title is a separator.
static const AKMarkChoice kChoices[] = {
	{ @"Mark in yellow", @"Highlight", 1.0, 0.85, 0.2 },
	{ @"Mark in green", @"Highlight", 0.55, 0.9, 0.45 },
	{ @"Mark in blue", @"Highlight", 0.55, 0.75, 1.0 },
	{ @"Mark in pink", @"Highlight", 1.0, 0.6, 0.75 },
	{ @"Mark in purple", @"Highlight", 0.8, 0.65, 1.0 },
	{ nil },
	{ @"Underline the words", @"Underline", 0.85, 0.1, 0.1 },
	{ @"Strike through the words", @"StrikeOut", 0.85, 0.1, 0.1 },
};

// A PDFView that PDFKit told a controller of, held weakly.
@interface AKViewReference : NSObject
{
@public
	id _view;
}
@end

@implementation AKViewReference
- (void)dealloc
{
	objc_storeWeak(&_view, nil);
	[super dealloc];
}
@end

// Of all controllers; main thread only.
static NSMutableArray *views(void)
{
	static NSMutableArray *list;
	if (list == nil)
		list = [[NSMutableArray alloc] init];
	return list;
}

@implementation AKController (Markup)

// Darling's own, for PDFKit.
- (void)_darlingAddPDFView:(NSView *)view
{
	NSMutableArray *list = views();
	for (NSUInteger i = [list count]; i-- > 0; ) {
		id known = objc_loadWeak(&((AKViewReference *)[list objectAtIndex:i])->_view);
		if (known == view)
			return;
		if (known == nil)
			[list removeObjectAtIndex:i];
	}
	AKViewReference *reference = [[[AKViewReference alloc] init] autorelease];
	objc_storeWeak(&reference->_view, view);
	[list addObject:reference];
}

@end

// One per control, kept by the control and its menu, which may outlive it.
@interface AKMarkupTarget : NSObject
{
@public
	id _control; // weak
	NSUInteger _choice;
}
@end

@implementation AKMarkupTarget

- (void)dealloc
{
	objc_storeWeak(&_control, nil);
	[super dealloc];
}

// The view with a selection to mark in the control's window. The one with the keyboard is the only one
// that counts, if one has it.
- (NSView *)viewToMark
{
	NSWindow *window = [(NSView *)objc_loadWeak(&_control) window];
	if (window == nil)
		return nil;
	NSResponder *first = [window firstResponder];
	NSView *found = nil;
	for (AKViewReference *reference in views()) {
		NSView *view = objc_loadWeak(&reference->_view);
		if ([view window] != window || [view isHiddenOrHasHiddenAncestor])
			continue;
		if ([first isKindOfClass:[NSView class]] && [(NSView *)first isDescendantOf:view])
			return [view _darlingCanMarkSelection] ? view : nil;
		if (found == nil && [view _darlingCanMarkSelection])
			found = view;
	}
	return found;
}

- (void)mark
{
	const AKMarkChoice *choice = &kChoices[_choice];
	NSColor *color = [NSColor colorWithDeviceRed:choice->red green:choice->green blue:choice->blue alpha:1];
	if (![[self viewToMark] _darlingMarkSelectionWithType:choice->type color:color])
		NSBeep();
}

- (void)toolClicked:(id)sender
{
	// The second segment only opens the menu. After a choice from it Darling's cell sends the control's
	// action too, with that segment; the choice was acted on already.
	if ([sender isKindOfClass:[NSSegmentedControl class]] && [sender selectedSegment] == 1)
		return;
	[self mark];
}

- (void)markChosen:(NSMenuItem *)item
{
	_choice = [[item representedObject] unsignedIntegerValue];
	[self mark];
}

- (BOOL)validateMenuItem:(NSMenuItem *)item
{
	return [self viewToMark] != nil;
}

@end

void AKConnectMarkupControl(NSSegmentedControl *control, NSInteger tag)
{
	static char key;
	AKMarkupTarget *target = [[[AKMarkupTarget alloc] init] autorelease];
	objc_storeWeak(&target->_control, control);
	NSMenu *menu = [[[NSMenu alloc] initWithTitle:@""] autorelease];
	for (NSUInteger i = 0; i < sizeof(kChoices) / sizeof(kChoices[0]); i++) {
		if (kChoices[i].title == nil) {
			[menu addItem:[NSMenuItem separatorItem]];
			continue;
		}
		NSMenuItem *item = [menu addItemWithTitle:kChoices[i].title action:@selector(markChosen:) keyEquivalent:@""];
		[item setTarget:target];
		[item setTag:tag];
		[item setRepresentedObject:[NSNumber numberWithUnsignedInteger:i]];
	}

	objc_setAssociatedObject(control, &key, target, OBJC_ASSOCIATION_RETAIN);
	objc_setAssociatedObject(menu, &key, target, OBJC_ASSOCIATION_RETAIN);
	[control setMenu:menu forSegment:1];
	[control setTarget:target];
	[control setAction:@selector(toolClicked:)];
}
