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

#include "MenuHostBridge.h"
#include <string.h>

// Mirrors MacOSMenuTable.c in darling-cocotron (separate repo).
static unsigned utf8_char_len(const unsigned char* s)
{
	uint32_t c = s[0];
	unsigned n = c < 0x80 ? 1 : (c >= 0xC2 && c < 0xE0) ? 2 :
		((c & 0xF0) == 0xE0) ? 3 : (c >= 0xF0 && c < 0xF5) ? 4 : 0;
	unsigned i;

	if (n == 0 || c < 0x20 || c == 0x7F)
		return 0;
	if (n > 1)
		c &= 0x7Fu >> n;
	for (i = 1; i < n; i++)
	{
		if ((s[i] & 0xC0) != 0x80)
			return 0;
		c = (c << 6) | (s[i] & 0x3Fu);
	}
	if ((n == 2 && c < 0xA0) || (n == 3 && (c < 0x800 || (c >= 0xD800 && c < 0xE000))) ||
		(n == 4 && (c < 0x10000 || c > 0x10FFFF)))
		return 0;
	return n;
}

static int host_key_ok(uint32_t key)
{
	return (key > 0x20 && key <= 0x7F) || key == 0x08 || key == 0x09 || key == 0x0D || key == 0x1B ||
		(key >= 0xC0 && key < 0x250) || (key >= 0xF700 && key <= 0xF70F) || key == 0xF728 ||
		key == 0xF729 || (key >= 0xF72B && key <= 0xF72D);
}

void hi_menu_table_clear(hi_menu_table* table)
{
	table->count = 0;
	table->bar = 0;
	table->text_len = 0;
}

uint32_t hi_menu_mods_from_carbon(uint32_t carbon_mods)
{
	uint32_t mods = HI_DH_MOD_CMD;

	if (carbon_mods & kMenuNoCommandModifier)
		return 0;
	if (carbon_mods & kMenuShiftModifier)
		mods |= HI_DH_MOD_SHIFT;
	if (carbon_mods & kMenuControlModifier)
		mods |= HI_DH_MOD_CTRL;
	if (carbon_mods & kMenuOptionModifier)
		mods |= HI_DH_MOD_ALT;
	return mods;
}

uint32_t hi_menu_table_add(hi_menu_table* table, uint32_t parent, uint32_t kind,
	uint32_t state, uint32_t key, uint32_t carbon_mods, const char* utf8)
{
	unsigned depth;
	hi_dh_menu_item* item;
	const unsigned char* s;
	uint32_t mods;

	if (parent > table->count)
		return 0;
	depth = (parent == 0) ? 1u : (unsigned) table->depth[parent - 1] + 1u;
	if (table->count == HI_MENU_ITEMS || depth > HI_MENU_DEPTH ||
		(parent == 0 && table->bar >= HI_MENU_BAR))
		return 0;

	item = &table->items[table->count];
	memset(item, 0, sizeof(*item));
	item->number = table->count + 1u;
	item->parent = parent;
	item->kind = kind;
	item->state = state;
	item->title_off = table->text_len;
	mods = hi_menu_mods_from_carbon(carbon_mods);
	if (kind == HI_DH_MENU_ITEM && host_key_ok(key) && mods != 0)
	{
		item->key = key;
		item->mods = mods;
	}
	for (s = (const unsigned char*) (utf8 ? utf8 : ""); *s != 0;)
	{
		unsigned n = utf8_char_len(s);
		unsigned size = (n != 0) ? n : 1u;

		if (item->title_len + size > HI_MENU_TITLE || table->text_len + size > HI_MENU_TEXT)
			break;
		if (n != 0)
		{
			memcpy(table->text + table->text_len, s, n);
			table->text_len += n;
			item->title_len += n;
		}
		else if (*s >= 0x20 && *s != 0x7F)
		{
			table->text[table->text_len++] = ' ';
			item->title_len++;
		}
		s += size;
	}
	table->depth[table->count] = (uint8_t) depth;
	if (parent == 0)
		table->bar++;
	return ++table->count;
}

int hi_menu_table_equal(const hi_menu_table* a, const hi_menu_table* b)
{
	return a->count == b->count && a->text_len == b->text_len &&
		memcmp(a->items, b->items, a->count * sizeof(a->items[0])) == 0 &&
		memcmp(a->text, b->text, a->text_len) == 0;
}

void hi_menu_pending_set(hi_menu_pending* p, uint32_t choice, MenuRef menu, Point where)
{
	if (p->menu)
		CFRelease((CFTypeRef) p->menu);
	p->choice = choice;
	p->serial++;
	if (p->serial == 0)
		p->serial = 1;
	p->v = where.v;
	p->h = where.h;
	p->menu = menu;
	if (p->menu)
		CFRetain((CFTypeRef) p->menu);
}

bool hi_menu_pending_at_point(const hi_menu_pending* p, Point where)
{
	return p->choice != 0 && where.v == p->v && where.h == p->h;
}

uint32_t hi_menu_pending_consume(hi_menu_pending* p, MenuRef* outChosen)
{
	uint32_t choice = p->choice;
	MenuRef menu = p->menu;

	if (choice == 0)
		return 0;
	p->choice = 0;
	p->menu = NULL;
	if (outChosen)
		*outChosen = menu;
	else if (menu)
		CFRelease((CFTypeRef) menu);
	return choice;
}

void hi_menu_pending_clear(hi_menu_pending* p)
{
	if (p->menu)
		CFRelease((CFTypeRef) p->menu);
	p->choice = 0;
	p->menu = NULL;
}
