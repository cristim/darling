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

// Bridges HIToolbox menus to the macOS host provider menu bar when AppKit is absent.
// MRC and GCC 16 PPC Objective-C compatible: no ARC, no ObjC literals, no Clang blocks.

#import "MenuHostBridge.h"
#import "HIToolboxInternal.h"
#import "MenusInternal.h"
#import <CarbonCore/MacErrors.h>
#import <CoreFoundation/CoreFoundation.h>
#import <CoreGraphics/CGSConnection.h>
#import <CoreGraphics/CGSNativeConnection.h>
#import <CoreGraphics/CoreGraphicsPrivate.h>
#import <Foundation/Foundation.h>
#import <HIToolbox/CarbonEvents.h>
#include <stdlib.h>
#include <string.h>

@interface CGSConnection (HIHostMenuHost)
- (BOOL) setHostMenuItems: (const hi_dh_menu_item *) items
                    count: (uint32_t) count
                     text: (const void *) text
                   length: (uint32_t) length;
- (void) answerQuitAsking: (BOOL) asking;
@end

static const double kHostMenuSyncGap = 0.3;

static bool g_initTried, g_hostActive, g_dirty, g_refused;
static double g_lastSync;
static CGSConnection* g_conn;
static CFRunLoopObserverRef g_observer;
static hi_menu_table *g_sent, *g_built;
static struct hi_menu_target g_activeTargets[HI_MENU_ITEMS];
static uint32_t g_activeTargetCount;
static MenuRef g_quitMenu;
static MenuItemIndex g_quitItem;
static hi_menu_pending g_pending;

#if !__LP64__
static void dispatch_classic_menu(MenuRef menu, MenuItemIndex item)
{
	Point where = { 1, 1 };
	MenuID mid = GetMenuID(menu);
	uint32_t choice = ((uint32_t) (uint16_t) mid << 16) | (uint32_t) (uint16_t) item;

	hi_menu_pending_set(&g_pending, choice, menu, where);
	if (!_HIPostClassicMenuMouseDown(where, g_pending.serial))
		hi_menu_pending_clear(&g_pending);
}
#endif

static void handle_item_chosen(uint32_t number)
{
	MenuRef menu;
	MenuItemIndex item;

	if (number < 1 || number > g_activeTargetCount)
		return;
	menu = g_activeTargets[number - 1].menu;
	item = g_activeTargets[number - 1].item;
	if (!menu || item == 0)
		return;
	CFRetain((CFTypeRef) menu);
	if (_HIIsMenu(menu) && item <= _HIMenuItemCount(menu))
	{
#if !__LP64__
		if (_HIClassicEventsEnabled())
			dispatch_classic_menu(menu, item);
		else
#endif
			_HIProcessMenuCommand(menu, item);
	}
	CFRelease((CFTypeRef) menu);
}

static void handle_quit_requested(void)
{
	HICommand cmd;
	OSStatus status;

	memset(&cmd, 0, sizeof(cmd));
	cmd.attributes = kHICommandFromMenu;
	cmd.commandID = kHICommandQuit;
	status = ProcessHICommand(&cmd);
	if (status == userCanceledErr)
	{
		if (g_conn && [g_conn respondsToSelector: @selector(answerQuitAsking:)])
			[g_conn answerQuitAsking: NO];
		return;
	}
#if !__LP64__
	if (status == eventNotHandledErr && _HIClassicEventsEnabled() && g_quitMenu && g_quitItem != 0)
	{
		MenuRef menu = g_quitMenu;

		CFRetain((CFTypeRef) menu);
		if (_HIIsMenu(menu) && g_quitItem <= _HIMenuItemCount(menu))
			dispatch_classic_menu(menu, g_quitItem);
		CFRelease((CFTypeRef) menu);
	}
#endif
}

@interface HIHostMenuObserver : NSObject <CGSNativeConnectionObserver>
@end

@implementation HIHostMenuObserver
- (void) nativeConnectionHostMenuItemChosen: (uint32_t) number { handle_item_chosen(number); }
- (void) nativeConnectionQuitRequested { handle_quit_requested(); }
@end

static HIHostMenuObserver* g_menuObserver;

static void before_waiting(CFRunLoopObserverRef observer, CFRunLoopActivity activity, void* info)
{
	(void) observer;
	(void) activity;
	(void) info;
	if (!g_hostActive)
		return;
	if (!g_dirty && CFAbsoluteTimeGetCurrent() - g_lastSync < kHostMenuSyncGap)
		return;
	_HIMenuHostSync();
}

void _HIMenuHostInit(void)
{
	CGSMenuBarStyle style;
	CGSConnectionID cid;
	CGSConnection* conn;
	id existing;
	char appName[HI_MENU_TITLE + 1];

	if (g_initTried)
		return;
	g_initTried = true;
	style = _CGSMenuBarStyle();
	if (style == kCGSMenuBarStyleWindow || style == kCGSMenuBarStyleMainWindow)
		return;
	if (_CGSNativeConnectionGlobalMenuAvailable() || (cid = CGSMainConnectionID()) == 0)
		return;
	conn = _CGSConnectionForID(cid);
	if (!conn || ![conn respondsToSelector: @selector(setHostMenuItems:count:text:length:)])
		return;
	existing = [CGSConnection nativeObserver];
	if (existing && [existing respondsToSelector: @selector(nativeConnectionHostMenuItemChosen:)])
		return;

	g_sent = calloc(1, sizeof(*g_sent));
	g_built = calloc(1, sizeof(*g_built));
	if (!g_sent || !g_built)
	{
		free(g_sent);
		free(g_built);
		g_sent = g_built = NULL;
		return;
	}
	_HIMenuHostAppName(appName, sizeof(appName));
	hi_menu_table_add(g_sent, 0, HI_DH_MENU_SUBMENU, HI_DH_MENU_ENABLED, 0, kMenuNoCommandModifier, appName);
	if (![conn setHostMenuItems: g_sent->count ? g_sent->items : NULL count: g_sent->count
	                      text: g_sent->text_len ? g_sent->text : NULL length: g_sent->text_len])
	{
		free(g_sent);
		free(g_built);
		g_sent = g_built = NULL;
		return;
	}
	g_conn = conn;
	g_menuObserver = [[HIHostMenuObserver alloc] init];
	_CGSSetNativeConnectionObserver(g_menuObserver);
	_CGSNativeConnectionSetGlobalMenuAvailable(YES);
	g_observer = CFRunLoopObserverCreate(kCFAllocatorDefault, kCFRunLoopBeforeWaiting, true, 0, before_waiting, NULL);
	if (g_observer)
		CFRunLoopAddObserver(CFRunLoopGetMain(), g_observer, kCFRunLoopCommonModes);
	g_hostActive = true;
	g_dirty = true;
}

void _HIMenuHostSync(void)
{
	if (!g_hostActive || _HIClassicScreenOn() || !g_conn || !g_built || !g_sent)
		return;
	g_lastSync = CFAbsoluteTimeGetCurrent();
	g_dirty = false;
	_HIMenuHostSyncState(g_conn, &g_sent, &g_built, g_activeTargets, &g_activeTargetCount,
		&g_quitMenu, &g_quitItem, &g_refused);
}

bool _HIMenuHostActive(void) { return g_hostActive; }
void _HIMenuHostMarkDirty(void) { g_dirty = true; }
bool _HIMenuHostHasPendingAtPoint(Point point) { return hi_menu_pending_at_point(&g_pending, point); }
uint32_t _HIMenuHostPendingSerial(void) { return g_pending.choice != 0 ? g_pending.serial : 0; }
UInt32 _HIMenuHostConsumePending(MenuRef* outChosen) { return hi_menu_pending_consume(&g_pending, outChosen); }
void _HIMenuHostClearPending(void) { hi_menu_pending_clear(&g_pending); }
