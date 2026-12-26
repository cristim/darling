/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

#import <SharedWithYou/SWCollaborationView.h>

@interface SWCollaborationView () <NSPopoverDelegate>
@end

@implementation SWCollaborationView {
	NSItemProvider *_itemProvider;
	NSButton *_button;
	NSView *_contentView;
	BOOL _showsManageButton;
	NSPopover *_popover;
	NSMutableArray<void (^)(void)> *_dismissHandlers;
}

@synthesize menuFormRepresentation = _menuFormRepresentation;

- (instancetype)initWithItemProvider: (NSItemProvider *)itemProvider
{
	if ((self = [self initWithFrame: NSZeroRect]))
		_itemProvider = itemProvider;
	return self;
}

- (instancetype)initWithFrame: (NSRect)frame
{
	if ((self = [super initWithFrame: frame])) {
		_showsManageButton = YES;
		_headerTitle = @"";
		_headerSubtitle = @"";
		_manageButtonTitle = @"";
		_headerImage = [NSImage new];
		_dismissHandlers = [NSMutableArray new];
		_button = [NSButton buttonWithTitle: @"" target: self action: @selector(_togglePopover:)];
		_button.bezelStyle = NSBezelStyleTexturedRounded;
		_button.image = [NSImage imageWithSystemSymbolName: @"person.crop.circle" accessibilityDescription: nil];
		_button.imagePosition = NSImageLeft;
		_button.frame = self.bounds;
		_button.autoresizingMask = NSViewWidthSizable | NSViewHeightSizable;
		[self addSubview: _button];
	}
	return self;
}

- (void)setActiveParticipantCount: (NSUInteger)count
{
	_activeParticipantCount = count;
	_button.title = count > 0 ? [NSString stringWithFormat: @"%lu", (unsigned long)count] : @"";
}

- (void)setContentView: (NSView *)view
{
	_contentView = view;
	[self _updatePopover];
}

- (void)setShowManageButton: (BOOL)show
{
	_showsManageButton = show;
	[self _updatePopover];
}

- (void)setHeaderImage: (NSImage *)image
{
	_headerImage = image;
	[self _updatePopover];
}

- (void)setHeaderTitle: (NSString *)title
{
	_headerTitle = [title copy];
	[self _updatePopover];
}

- (void)setHeaderSubtitle: (NSString *)subtitle
{
	_headerSubtitle = [subtitle copy];
	[self _updatePopover];
}

- (void)setManageButtonTitle: (NSString *)title
{
	_manageButtonTitle = [title copy];
	[self _updatePopover];
}

- (NSMenuItem *)menuFormRepresentation
{
	if (!_menuFormRepresentation) {
		_menuFormRepresentation = [[NSMenuItem alloc] initWithTitle: @"Collaboration" action: @selector(_togglePopover:) keyEquivalent: @""];
		_menuFormRepresentation.target = self;
	}
	return _menuFormRepresentation;
}

- (NSSharingService *)_manageService
{
	NSSharingService *service = [NSSharingService sharingServiceNamed: NSSharingServiceNameCloudSharing];
	return [service canPerformWithItems: @[_itemProvider]] ? service : nil;
}

- (void)_manage: (id)sender
{
	NSSharingService *service = [self _manageService];
	service.delegate = (id<NSSharingServiceDelegate>)(self.cloudSharingServiceDelegate ?: self.cloudSharingDelegate);
	[service performWithItems: @[_itemProvider]];
}

- (NSView *)_popoverView
{
	NSStackView *text = [NSStackView stackViewWithViews: @[
		[NSTextField labelWithString: _headerTitle],
		[NSTextField labelWithString: _headerSubtitle],
	]];
	text.orientation = NSUserInterfaceLayoutOrientationVertical;
	text.alignment = NSLayoutAttributeLeading;

	NSStackView *header = [NSStackView stackViewWithViews: @[[NSImageView imageViewWithImage: _headerImage], text]];
	NSStackView *stack = [NSStackView stackViewWithViews: @[header]];
	stack.orientation = NSUserInterfaceLayoutOrientationVertical;
	stack.alignment = NSLayoutAttributeLeading;
	stack.edgeInsets = NSEdgeInsetsMake(12, 12, 12, 12);
	if (_contentView)
		[stack addArrangedSubview: _contentView];
	if (_showsManageButton) {
		NSButton *manage = [NSButton buttonWithTitle: _manageButtonTitle target: self action: @selector(_manage:)];
		manage.enabled = [self _manageService] != nil;
		[stack addArrangedSubview: manage];
	}
	return stack;
}

- (void)_updatePopover
{
	if (!_popover)
		return;
	_popover.contentViewController.view = [self _popoverView];
	_popover.contentSize = _popover.contentViewController.view.fittingSize;
}

- (void)_togglePopover: (id)sender
{
	if (_popover) {
		[_popover performClose: sender];
		return;
	}
	id<SWCollaborationViewDelegate> delegate = self.delegate;
	if (!self.window)
		return;
	if ([delegate respondsToSelector: @selector(collaborationViewShouldPresentPopover:)] && ![delegate collaborationViewShouldPresentPopover: self])
		return;
	if ([delegate respondsToSelector: @selector(collaborationViewWillPresentPopover:)])
		[delegate collaborationViewWillPresentPopover: self];

	_popover = [NSPopover new];
	_popover.behavior = NSPopoverBehaviorTransient;
	_popover.delegate = self;
	_popover.contentViewController = [NSViewController new];
	[self _updatePopover];
	[_popover showRelativeToRect: self.bounds ofView: self preferredEdge: NSMinYEdge];
}

- (void)dismissPopover: (void (^)(void))completion
{
	if (!_popover) {
		if (completion)
			completion();
		return;
	}
	if (completion)
		[_dismissHandlers addObject: [completion copy]];
	[_popover close];
}

- (void)popoverDidClose: (NSNotification *)notification
{
	NSArray<void (^)(void)> *handlers = [_dismissHandlers copy];
	id<SWCollaborationViewDelegate> delegate = self.delegate;

	[_dismissHandlers removeAllObjects];
	_popover = nil;
	if ([delegate respondsToSelector: @selector(collaborationViewDidDismissPopover:)])
		[delegate collaborationViewDidDismissPopover: self];
	for (void (^handler)(void) in handlers)
		handler();
}

@end
