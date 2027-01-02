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

// Serializes HIToolbox menu bar trees into hi_menu_table snapshots for the host menu bar.
// MRC and GCC 16 PPC Objective-C compatible: no ARC, no ObjC literals, no Clang blocks.

#import "MenuHostBridge.h"
#import "HIToolboxInternal.h"
#import "MenusInternal.h"
#import <CoreFoundation/CoreFoundation.h>
#import <CoreGraphics/CGSConnection.h>
#import <Foundation/Foundation.h>
#import <HIToolbox/CarbonEvents.h>
#include <stdlib.h>
#include <string.h>
#include <strings.h>

@interface CGSConnection (HIHostMenuHostSync)
- (BOOL) setHostMenuItems: (const hi_dh_menu_item *) items
                    count: (uint32_t) count
                     text: (const void *) text
                   length: (uint32_t) length;
@end

struct hi_snap_item {
	MenuCommand command;
	MenuItemAttributes attributes;
	UInt8 modifiers;
	UInt16 commandKey;
	UInt16 mark;
	MenuRef submenu;
	char title[HI_MENU_TITLE + 1];
};

static bool cfstring_to_utf8(CFStringRef str, char* buf, size_t cap)
{
	CFIndex used = 0, len;

	if (!buf || cap == 0)
		return false;
	buf[0] = '\0';
	if (!str)
		return false;
	len = CFStringGetLength(str);
	if (len == 0)
		return false;
	CFStringGetBytes(str, CFRangeMake(0, len), kCFStringEncodingUTF8, ' ', false,
		(UInt8*) buf, (CFIndex) (cap - 1), &used);
	buf[used] = '\0';
	return used > 0;
}

void _HIMenuHostAppName(char* buf, size_t cap)
{
	CFBundleRef bundle = CFBundleGetMainBundle();
	static const CFStringRef keys[3] = {
		CFSTR("CFBundleDisplayName"), CFSTR("CFBundleName"), CFSTR("CFBundleExecutable")
	};
	NSString* procName;
	int i;

	if (bundle)
	{
		for (i = 0; i < 3; i++)
		{
			CFTypeRef val = CFBundleGetValueForInfoDictionaryKey(bundle, keys[i]);
			if (val && CFGetTypeID(val) == CFStringGetTypeID() && cfstring_to_utf8((CFStringRef) val, buf, cap))
				return;
		}
	}
	procName = [[NSProcessInfo processInfo] processName];
	if (procName && [procName length] != 0 && cfstring_to_utf8((CFStringRef) procName, buf, cap))
		return;
	strncpy(buf, "Darling", cap - 1);
	buf[cap - 1] = '\0';
}

static bool is_quit_title(const char* title)
{
	return strcasecmp(title, "Quit") == 0 || strncasecmp(title, "Quit ", 5) == 0;
}

static bool is_host_system_cmd(MenuCommand cmd)
{
	return cmd == kHICommandHide || cmd == kHICommandHideOthers ||
		cmd == kHICommandShowAll || cmd == kHICommandQuit;
}

static void record_quit_candidate(MenuRef* quitMenu, MenuItemIndex* quitItem,
	MenuRef menu, MenuItemIndex index, const struct hi_snap_item* info)
{
	bool isQuit;

	if (*quitMenu != NULL || info->submenu != NULL || (info->attributes & kMenuItemAttrDisabled))
		return;
	isQuit = (info->command == kHICommandQuit) ||
		((info->commandKey == 'Q' || info->commandKey == 'q') &&
			!(info->modifiers & (kMenuNoCommandModifier | kMenuShiftModifier | kMenuOptionModifier | kMenuControlModifier))) ||
		is_quit_title(info->title);
	if (isQuit)
	{
		CFRetain((CFTypeRef) menu);
		*quitMenu = menu;
		*quitItem = index;
	}
}

static void clear_target_array(struct hi_menu_target* targets, uint32_t* count)
{
	uint32_t i;

	for (i = 0; i < *count; i++)
	{
		if (targets[i].menu)
			CFRelease((CFTypeRef) targets[i].menu);
		targets[i].menu = NULL;
		targets[i].item = 0;
	}
	*count = 0;
}

static void build_submenu(hi_menu_table* built, MenuRef menu, uint32_t parent, unsigned depth, bool firstMenu,
	struct hi_menu_target* pending, uint32_t* pendingCount, MenuRef* quitMenu, MenuItemIndex* quitItem)
{
	ItemCount count, i;
	struct hi_snap_item* items;
	Boolean menuEnabled = true;
	bool separator = false, any = false;

	if (!menu || !_HIIsMenu(menu) || depth >= HI_MENU_DEPTH)
		return;
	count = CountMenuItems(menu);
	if (count == 0)
		return;
	if (count > HI_MENU_ITEMS)
		count = HI_MENU_ITEMS;
	items = calloc(count, sizeof(*items));
	if (!items)
		return;

	_HILockMenus();
	{
		ItemCount liveCount = CountMenuItems(menu);
		if (count > liveCount)
			count = liveCount;
	}
	menuEnabled = _HIMenuIsEnabled(menu);
	for (i = 0; i < count; i++)
	{
		struct HIMenuItemInfo info;

		memset(&info, 0, sizeof(info));
		_HIMenuGetItem(menu, (MenuItemIndex) (i + 1), &info);
		items[i].command = info.command;
		items[i].attributes = info.attributes;
		items[i].modifiers = info.modifiers;
		items[i].commandKey = info.commandKey;
		items[i].mark = info.mark;
		items[i].submenu = info.submenu;
		if (items[i].submenu)
			CFRetain((CFTypeRef) items[i].submenu);
		cfstring_to_utf8(info.title, items[i].title, sizeof(items[i].title));
	}
	_HIUnlockMenus();

	for (i = 0; i < count; i++)
	{
		const struct hi_snap_item* it = &items[i];
		uint32_t kind, state, key, mods, number;

		if (it->attributes & kMenuItemAttrHidden)
			continue;
		if (menuEnabled)
			record_quit_candidate(quitMenu, quitItem, menu, (MenuItemIndex) (i + 1), it);
		if (firstMenu && is_host_system_cmd(it->command))
			continue;
		if (it->attributes & kMenuItemAttrSeparator)
		{
			separator = any;
			continue;
		}
		if (separator)
		{
			uint32_t sepNum = hi_menu_table_add(built, parent, HI_DH_MENU_SEPARATOR, 0, 0, 0, "");
			if (sepNum != 0 && sepNum <= HI_MENU_ITEMS)
				*pendingCount = sepNum;
		}
		separator = false;
		any = true;
		kind = it->submenu ? HI_DH_MENU_SUBMENU : HI_DH_MENU_ITEM;
		state = ((menuEnabled && !(it->attributes & kMenuItemAttrDisabled)) || it->submenu ? HI_DH_MENU_ENABLED : 0) |
			(it->mark == '-' ? HI_DH_MENU_MIXED : (it->mark != 0 ? HI_DH_MENU_CHECKED : 0));
		key = (it->submenu == NULL && it->commandKey > 0x20) ? it->commandKey : 0;
		mods = (key != 0) ? it->modifiers : kMenuNoCommandModifier;
		number = hi_menu_table_add(built, parent, kind, state, key, mods, it->title);
		if (number == 0)
			break;
		CFRetain((CFTypeRef) menu);
		pending[number - 1].menu = menu;
		pending[number - 1].item = (MenuItemIndex) (i + 1);
		*pendingCount = number;
		if (it->submenu)
			build_submenu(built, it->submenu, number, depth + 1, false, pending, pendingCount, quitMenu, quitItem);
	}

	for (i = 0; i < count; i++)
		if (items[i].submenu)
			CFRelease((CFTypeRef) items[i].submenu);
	free(items);
}

void _HIMenuHostSyncState(CGSConnection* conn, hi_menu_table** sent, hi_menu_table** built,
	struct hi_menu_target* activeTargets, uint32_t* activeCount,
	MenuRef* outQuitMenu, MenuItemIndex* outQuitItem, bool* refused)
{
	MenuRef* menus = NULL;
	ItemCount count, i;
	struct hi_menu_target* pending;
	uint32_t pendingCount = 0;
	MenuRef quitMenu = NULL;
	MenuItemIndex quitItem = 0;
	char appName[HI_MENU_TITLE + 1];
	bool first = true;

	pending = calloc(HI_MENU_ITEMS, sizeof(*pending));
	if (!pending)
		return;
	_HIMenuHostAppName(appName, sizeof(appName));
	hi_menu_table_clear(*built);
	count = _HICopyMenuBarMenus(&menus);
	for (i = 0; i < count; i++)
	{
		MenuAttributes attrs;
		char title[HI_MENU_TITLE + 1];
		uint32_t number;
		bool hasTitle;

		_HILockMenus();
		attrs = _HIMenuAttributes(menus[i]);
		hasTitle = cfstring_to_utf8(_HIMenuTitle(menus[i]), title, sizeof(title));
		_HIUnlockMenus();
		if (attrs & kMenuAttrHidden)
			continue;
		if (first)
		{
			strncpy(title, appName, sizeof(title) - 1);
			title[sizeof(title) - 1] = '\0';
		}
		else if (!hasTitle || ((unsigned char) title[0] < 0x20 && title[1] == '\0'))
		{
			strncpy(title, "Menu", sizeof(title) - 1);
			title[sizeof(title) - 1] = '\0';
		}
		number = hi_menu_table_add(*built, 0, HI_DH_MENU_SUBMENU, HI_DH_MENU_ENABLED, 0, kMenuNoCommandModifier, title);
		if (number == 0)
			break;
		CFRetain((CFTypeRef) menus[i]);
		pending[number - 1].menu = menus[i];
		pending[number - 1].item = 0;
		pendingCount = number;
		build_submenu(*built, menus[i], number, 1, first, pending, &pendingCount, &quitMenu, &quitItem);
		first = false;
	}
	for (i = 0; i < count; i++)
		CFRelease((CFTypeRef) menus[i]);
	free(menus);

	if ((*built)->count == 0)
		hi_menu_table_add(*built, 0, HI_DH_MENU_SUBMENU, HI_DH_MENU_ENABLED, 0, kMenuNoCommandModifier, appName);

	if (!hi_menu_table_equal(*built, *sent))
	{
		if (![conn setHostMenuItems: (*built)->count ? (*built)->items : NULL count: (*built)->count
		                      text: (*built)->text_len ? (*built)->text : NULL length: (*built)->text_len])
		{
			if (!*refused)
				NSLog(@"HIToolbox: host refused menu bar update, keeping previous menu");
			*refused = true;
			clear_target_array(pending, &pendingCount);
			free(pending);
			if (quitMenu)
				CFRelease((CFTypeRef) quitMenu);
			return;
		}
		*refused = false;
		{
			hi_menu_table* old = *sent;
			*sent = *built;
			*built = old;
		}
	}
	clear_target_array(activeTargets, activeCount);
	for (i = 0; i < pendingCount; i++)
		activeTargets[i] = pending[i];
	*activeCount = pendingCount;
	free(pending);
	if (*outQuitMenu)
		CFRelease((CFTypeRef) *outQuitMenu);
	*outQuitMenu = quitMenu;
	*outQuitItem = quitItem;
}
