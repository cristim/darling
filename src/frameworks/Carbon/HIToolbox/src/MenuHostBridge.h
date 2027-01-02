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

#ifndef HITOOLBOX_MENU_HOST_BRIDGE_H
#define HITOOLBOX_MENU_HOST_BRIDGE_H

#include <HIToolbox/Menus.h>
#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

// Mirrors dh_menu_item and limits in darlinghost.h / MacOSMenuTable.h (separate repos).
enum {
	HI_MENU_ITEMS = 1024,
	HI_MENU_DEPTH = 6,
	HI_MENU_BAR = 32,
	HI_MENU_TITLE = 256,
	HI_MENU_TEXT = 32768
};

enum {
	HI_DH_MENU_ITEM = 1u,
	HI_DH_MENU_SUBMENU = 2u,
	HI_DH_MENU_SEPARATOR = 3u
};

enum {
	HI_DH_MENU_ENABLED = 1u,
	HI_DH_MENU_CHECKED = 2u,
	HI_DH_MENU_MIXED = 4u
};

enum {
	HI_DH_MOD_SHIFT = 0x1u,
	HI_DH_MOD_CTRL = 0x2u,
	HI_DH_MOD_ALT = 0x4u,
	HI_DH_MOD_CMD = 0x8u
};

typedef struct hi_dh_menu_item {
	uint32_t number, parent, kind, state, key, mods, title_off, title_len;
} hi_dh_menu_item;

#if defined(__STDC_VERSION__) && __STDC_VERSION__ >= 201112L
_Static_assert(sizeof(hi_dh_menu_item) == 32, "hi_dh_menu_item size must match dh_menu_item");
#endif

typedef struct hi_menu_table {
	uint32_t count, bar, text_len;
	hi_dh_menu_item items[HI_MENU_ITEMS];
	uint8_t depth[HI_MENU_ITEMS];
	char text[HI_MENU_TEXT];
} hi_menu_table;

typedef struct hi_menu_pending {
	uint32_t choice;
	uint32_t serial;
	int16_t v;
	int16_t h;
	MenuRef menu;
} hi_menu_pending;

void hi_menu_table_clear(hi_menu_table* table);
uint32_t hi_menu_mods_from_carbon(uint32_t carbon_mods);
uint32_t hi_menu_table_add(hi_menu_table* table, uint32_t parent, uint32_t kind,
	uint32_t state, uint32_t key, uint32_t carbon_mods, const char* utf8);
int hi_menu_table_equal(const hi_menu_table* a, const hi_menu_table* b);

void hi_menu_pending_set(hi_menu_pending* p, uint32_t choice, MenuRef menu, Point where);
bool hi_menu_pending_at_point(const hi_menu_pending* p, Point where);
uint32_t hi_menu_pending_consume(hi_menu_pending* p, MenuRef* outChosen);
void hi_menu_pending_clear(hi_menu_pending* p);

struct hi_menu_target {
	MenuRef menu;
	MenuItemIndex item;
};

#ifdef __OBJC__
@class CGSConnection;
void _HIMenuHostAppName(char* buf, size_t cap);
void _HIMenuHostSyncState(CGSConnection* conn, hi_menu_table** sent, hi_menu_table** built,
	struct hi_menu_target* activeTargets, uint32_t* activeCount,
	MenuRef* outQuitMenu, MenuItemIndex* outQuitItem, bool* refused);
#endif

void _HIMenuHostInit(void);
bool _HIMenuHostActive(void);
void _HIMenuHostSync(void);
void _HIMenuHostMarkDirty(void);
bool _HIMenuHostHasPendingAtPoint(Point point);
uint32_t _HIMenuHostPendingSerial(void);
UInt32 _HIMenuHostConsumePending(MenuRef* outChosen);
void _HIMenuHostClearPending(void);

#ifdef __cplusplus
}
#endif

#endif
