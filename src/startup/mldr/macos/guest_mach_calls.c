/* SPDX-License-Identifier: GPL-3.0-only */
/* Mach traps of a guest: the name table and the traps. See guest_mach_calls.h. Trap numbers and argument order are
 * those of XNU's osfmk/mach/syscall_sw.h and mach_traps.h (facts only). */
#include "guest_mach_priv.h"
#include "gmem.h"

#include <mach/mach_port.h>
#include <stdlib.h>
#include <string.h>

extern mach_port_t mach_reply_port(void);

enum { NAMES_MAX = 1 << 16 };

static bool be_of(const struct gmc *g) { return g->abi == GM_ABI_PPC; }

uint64_t gmc_word(struct gmc_args *c)
{
	if (c->i >= GMC_ARGS) gmc_die(c->g, "mach trap: too many argument words");
	const uint64_t v = c->a[c->i++];
	return c->g->abi == GM_ABI_X86_64 ? v : (uint32_t)v;
}

uint64_t gmc_u64(struct gmc_args *c)
{
	const uint64_t first = gmc_word(c);
	if (c->g->abi == GM_ABI_X86_64) return first;
	const uint64_t second = gmc_word(c);
	return be_of(c->g) ? first << 32 | second : second << 32 | first;
}

void *gmc_pin(const struct gmc *g, uint64_t gaddr, uint64_t len, unsigned access)
{
	const uint64_t at = guest_sys_xlate(g->gs, gaddr, len);
	if (!guest_sys_in_window(g->gs, at, len)) return NULL;
	uint8_t *p = g->gs->win + at;
	return gmem_pin((uint64_t)p, len, access) == 0 ? p : NULL;
}

bool gmc_read(const struct gmc *g, uint64_t gaddr, void *dst, uint64_t len)
{
	if (!len) return true;
	const void *p = gmc_pin(g, gaddr, len, GMEM_PROT_READ);
	if (!p) return false;
	memcpy(dst, p, len);
	gmem_unpin((uint64_t)p, len);
	return true;
}

bool gmc_write(const struct gmc *g, uint64_t gaddr, const void *src, uint64_t len)
{
	if (!len) return true;
	void *p = gmc_pin(g, gaddr, len, GMEM_PROT_WRITE);
	if (!p) return false;
	memcpy(p, src, len);
	gmem_unpin((uint64_t)p, len);
	guest_sys_invalidate(g->gs, gaddr, len);
	return true;
}

void gmc_store(const struct gmc *g, uint8_t *p, uint64_t v, unsigned bytes)
{
	for (unsigned i = 0; i < bytes; i++) p[be_of(g) ? bytes - 1 - i : i] = (uint8_t)(v >> (8 * i));
}

uint64_t gmc_load(const struct gmc *g, const uint8_t *p, unsigned bytes)
{
	uint64_t v = 0;
	for (unsigned i = 0; i < bytes; i++) v |= (uint64_t)p[be_of(g) ? bytes - 1 - i : i] << (8 * i);
	return v;
}

bool gmc_put(const struct gmc *g, uint64_t gaddr, uint64_t v, unsigned bytes)
{
	uint8_t b[8];
	gmc_store(g, b, v, bytes);
	return gmc_write(g, gaddr, b, bytes);
}

static struct gmc_name *find(struct gmc *g, mach_port_name_t name)
{
	for (size_t i = 0; i < g->n; i++)
		if (g->names[i].name == name) return &g->names[i];
	return NULL;
}

enum gmc_kind gmc_kind_of(struct gmc *g, mach_port_name_t name)
{
	pthread_mutex_lock(&g->mu);
	const struct gmc_name *e = find(g, name);
	const enum gmc_kind k = e ? (enum gmc_kind)e->kind : GMC_NONE;
	pthread_mutex_unlock(&g->mu);
	return k;
}

bool gmc_has(struct gmc *g, mach_port_name_t name)
{
	return name == MACH_PORT_NULL || name == MACH_PORT_DEAD || gmc_kind_of(g, name) != GMC_NONE;
}

void gmc_give(struct gmc *g, mach_port_name_t name, enum gmc_kind kind)
{
	if (name == MACH_PORT_NULL || name == MACH_PORT_DEAD) return;
	pthread_mutex_lock(&g->mu);
	struct gmc_name *e = find(g, name);
	if (!e) {
		if (g->n == g->cap) {
			const size_t cap = g->cap ? g->cap * 2 : 64;
			struct gmc_name *n = cap <= NAMES_MAX ? realloc(g->names, cap * sizeof *n) : NULL;
			if (!n) gmc_die(g, "mach: the guest holds too many port names");
			g->names = n;
			g->cap = cap;
		}
		e = &g->names[g->n++];
		*e = (struct gmc_name){ name, (uint8_t)kind };
	}
	pthread_mutex_unlock(&g->mu);
}

void gmc_prune(struct gmc *g, mach_port_name_t name)
{
	mach_port_type_t type = 0;
	pthread_mutex_lock(&g->mu);
	struct gmc_name *e = find(g, name);
	if (e && e->kind == GMC_PORT && (mach_port_type(mach_task_self(), name, &type) != KERN_SUCCESS || !type))
		*e = g->names[--g->n];
	pthread_mutex_unlock(&g->mu);
}

struct gmc *guest_mach_new(struct guest_sys *gs, enum guest_mach_abi abi)
{
	struct gmc *g = calloc(1, sizeof *g);
	if (!g) return NULL;
	g->gs = gs;
	g->abi = abi;
	pthread_mutex_init(&g->mu, NULL);
	g->host = mach_host_self();
	gmc_give(g, mach_task_self(), GMC_TASK);
	gmc_give(g, g->host, GMC_HOST);
	return g;
}

void guest_mach_free(struct gmc *g)
{
	if (!g) return;
	mach_port_deallocate(mach_task_self(), g->host);
	pthread_mutex_destroy(&g->mu);
	free(g->names);
	free(g);
}

int guest_mach_trap_words(const struct gmc *g, unsigned nr)
{
	(void)g;
	switch (nr) {
	case 26: case 27: case 28: case 29: case 50: return 0;
	default: return -1;
	}
}

uint64_t guest_mach_trap(struct gmc *g, unsigned nr, const uint64_t a[GMC_ARGS])
{
	(void)a;
	switch (nr) {
	case 26: case 50: { /* mach_reply_port, thread_get_special_reply_port */
		const mach_port_t p = mach_reply_port();
		gmc_give(g, p, GMC_PORT);
		return p;
	}
	case 27: { /* thread_self: the guest thread is this host thread; no new reference, the guest cannot drop one */
		const mach_port_t p = pthread_mach_thread_np(pthread_self());
		gmc_give(g, p, GMC_THREAD);
		return p;
	}
	case 28: return mach_task_self();
	case 29: return g->host;
	default:
		gmc_die(g, "unsupported mach trap %u", nr);
	}
}
