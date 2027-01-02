/* SPDX-License-Identifier: GPL-3.0-only */
/* Which images may be stubs and when a trap number is the bridge's, for every emulator host: the rule of ppcg_bridge.h. */
#ifndef HL_GATE_H
#define HL_GATE_H
#include <string.h>
#include "hl_bind.h"

struct hl_gate {
	const struct hl_table *tabs;
	size_t n;
	unsigned verified; /* bit k: a library with the install name of the table of index k carried that table's hash */
};

/* NULL if img (mapped as guest, its install path) may be loaded, else why not. */
static inline const char *hl_gate_verify(struct hl_gate *g, const struct macho_image *img, const char *guest, int is_main)
{
	const char *slash = strrchr(guest, '/'), *leaf = slash ? slash + 1 : guest;
	const struct hl_table *own = NULL;
	for (size_t i = 0; i < g->n && !is_main; i++)
		if (!strcmp(leaf, g->tabs[i].lib->soname)) own = &g->tabs[i];
	const int r = hl_stub_verify(img, own); /* without a table: -1 for any stub datum, 0 for none */
	if (is_main) return r ? "a stub of a table outside a library of its install name" : NULL;
	if (own && r == 0) return "it has a table's install name and no hash";
	for (size_t i = 0; i < g->n && !own && r; i++)
		if (hl_stub_verify(img, &g->tabs[i]) == 1) return "a stub of a table outside a library of its install name";
	if (r < 0) return "its hostlib stub does not match this host's table (hash)";
	if (own) g->verified |= 1u << own->index; /* own->index < HL_LIB_COUNT (16), enforced by hl_provider_open */
	return NULL;
}

/* With nothing verified no number is the bridge's. After that a table's numbers need its own library, and a number no
 * table is for is the bridge's to refuse (hl_trap: HL_E_FAULT). */
static inline int hl_gate_owns(const struct hl_gate *g, uint64_t nr)
{
	if (!hl_nr_in_range(nr) || !g->verified) return 0;
	const unsigned k = (unsigned)((nr - HL_NR_BASE) / HL_LIB_SLOTS);
	for (size_t i = 0; i < g->n; i++)
		if (g->tabs[i].index == k) return g->verified >> k & 1;
	return 1;
}
#endif
