/* SPDX-License-Identifier: GPL-3.0-only */
/* Mach traps of a guest: the name table and the traps. See guest_mach_calls.h. Trap numbers and argument order are
 * those of XNU's osfmk/mach/syscall_sw.h and mach_traps.h (facts only). */
#include "guest_mach_priv.h"
#include "gmem.h"

#include <mach/mach_port.h>
#include <mach/mach_time.h>
#include <sys/mman.h>
#include <sched.h>
#include <stdlib.h>
#include <string.h>

extern mach_port_t mach_reply_port(void);
extern mach_port_t thread_get_special_reply_port(void);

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

bool guest_mach_owns_port(struct gmc *g, mach_port_name_t name)
{
	return g && gmc_kind_of(g, name) == GMC_PORT;
}

void guest_mach_forget_thread(struct gmc *g, mach_port_name_t name)
{
	if (!g || name == MACH_PORT_NULL || name == MACH_PORT_DEAD) return;
	pthread_mutex_lock(&g->mu);
	struct gmc_name *e = find(g, name);
	if (e && e->kind == GMC_THREAD) *e = g->names[--g->n];
	pthread_mutex_unlock(&g->mu);
}

void guest_mach_give_port(struct gmc *g, mach_port_name_t name)
{
	if (g) gmc_give(g, name, GMC_PORT);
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

void guest_mach_set_clock(struct gmc *g, const struct guest_mach_clock *clock)
{
	g->clock = *clock;
}

struct gmc *guest_mach_new(struct guest_sys *gs, enum guest_mach_abi abi)
{
	struct gmc *g = calloc(1, sizeof *g);
	if (!g) return NULL;
	g->gs = gs;
	g->abi = abi;
	pthread_mutex_init(&g->mu, NULL);
	g->host = mach_host_self();
	mach_timebase_info_data_t tb;
	if (mach_timebase_info(&tb)) {
		free(g);
		return NULL;
	}
	g->clock = (struct guest_mach_clock){ tb.numer, tb.denom, NULL, NULL };
	g->guard = mmap(NULL, 1, PROT_NONE, MAP_PRIVATE | MAP_ANON, -1, 0);
	if (g->guard == MAP_FAILED) {
		guest_mach_free(g);
		return NULL;
	}
	gmc_give(g, mach_task_self(), GMC_TASK);
	gmc_give(g, g->host, GMC_HOST);
	return g;
}

void guest_mach_free(struct gmc *g)
{
	if (!g) return;
	if (g->guard != MAP_FAILED) munmap(g->guard, 1);
	mach_port_deallocate(mach_task_self(), g->host);
	pthread_mutex_destroy(&g->mu);
	free(g->names);
	free(g);
}

/* A new right whose name goes to *out. A guest that cannot be told loses it. */
static kern_return_t hand_out(struct gmc *g, kern_return_t kr, mach_port_name_t name, uint64_t out)
{
	if (kr) return kr;
	gmc_give(g, name, GMC_PORT);
	if (gmc_put(g, out, name, 4)) return KERN_SUCCESS;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
	mach_port_destroy(mach_task_self(), name); /* whatever kind of right was just made */
#pragma clang diagnostic pop
	gmc_prune(g, name);
	return KERN_MEMORY_ERROR;
}

/* Traps 16 to 25, 41, 42, 76 and 77: the first word is the task, which must be the guest's own. */
static kern_return_t port_trap(struct gmc *g, unsigned nr, struct gmc_args *c)
{
	const mach_port_t task = mach_task_self();
	if ((mach_port_name_t)gmc_word(c) != task) return KERN_INVALID_TASK;
	if (nr == 16) { /* allocate: right, name out */
		const mach_port_right_t right = (mach_port_right_t)gmc_word(c);
		const uint64_t out = gmc_word(c);
		mach_port_name_t name = MACH_PORT_NULL;
		return hand_out(g, mach_port_allocate(task, right, &name), name, out);
	}
	if (nr == 24) { /* construct: options, context, name out */
		const uint64_t at = gmc_word(c), context = gmc_u64(c), out = gmc_word(c);
		uint8_t raw[24];
		if (!gmc_read(g, at, raw, sizeof raw)) return KERN_MEMORY_ERROR;
		mach_port_options_t o;
		memset(&o, 0, sizeof o);
		o.flags = (uint32_t)gmc_load(g, raw, 4);
		o.mpl.mpl_qlimit = (mach_port_msgcount_t)gmc_load(g, raw + 4, 4);
		/* the other flags give the union a meaning (a pointer, a port): none is served */
		const uint32_t served = MPO_CONTEXT_AS_GUARD | MPO_QLIMIT | MPO_TEMPOWNER | MPO_IMPORTANCE_RECEIVER |
		    MPO_INSERT_SEND_RIGHT | MPO_STRICT | MPO_DENAP_RECEIVER | MPO_IMMOVABLE_RECEIVE | MPO_REPLY_PORT;
		if (o.flags & ~served) gmc_die(g, "mach_port_construct: flags 0x%x are not served", o.flags);
		mach_port_name_t name = MACH_PORT_NULL;
		return hand_out(g, mach_port_construct(task, &o, context, &name), name, out);
	}
	const mach_port_name_t name = (mach_port_name_t)gmc_word(c);
	if (nr == 21) { /* insert_right: name, right, disposition */
		const mach_port_name_t poly = (mach_port_name_t)gmc_word(c);
		const mach_msg_type_name_t how = (mach_msg_type_name_t)gmc_word(c);
		if (!gmc_has(g, poly)) return KERN_INVALID_NAME;
		const enum gmc_kind k = gmc_kind_of(g, poly);
		if (k != GMC_PORT && k != GMC_NONE && name != poly) return KERN_INVALID_CAPABILITY; /* no second name for self */
		mach_port_type_t type;
		if (!gmc_has(g, name) && mach_port_type(task, name, &type) == KERN_SUCCESS) return KERN_NAME_EXISTS;
		const kern_return_t kr = mach_port_insert_right(task, name, poly, how);
		if (!kr) gmc_give(g, name, GMC_PORT);
		return kr;
	}
	if (!gmc_has(g, name)) return KERN_INVALID_NAME;
	const enum gmc_kind kind = gmc_kind_of(g, name);
	const bool self = kind != GMC_PORT && kind != GMC_NONE;
	kern_return_t kr;
	switch (nr) {
	case 18: /* deallocate */
		if (self) return KERN_SUCCESS;
		kr = mach_port_deallocate(task, name);
		break;
	case 19: { /* mod_refs: right, delta */
		const mach_port_right_t right = (mach_port_right_t)gmc_word(c);
		const mach_port_delta_t delta = (mach_port_delta_t)gmc_word(c);
		if (self) return right == MACH_PORT_RIGHT_SEND ? KERN_SUCCESS : KERN_INVALID_RIGHT;
		kr = mach_port_mod_refs(task, name, right, delta);
		break;
	}
	case 20: case 22: case 23: { /* move_member, insert_member, extract_member: member, set */
		const mach_port_name_t set = (mach_port_name_t)gmc_word(c);
		if (!gmc_has(g, set)) return KERN_INVALID_NAME;
		return nr == 20 ? mach_port_move_member(task, name, set)
		     : nr == 22 ? mach_port_insert_member(task, name, set) : mach_port_extract_member(task, name, set);
	}
	case 25: { /* destruct: send right delta, guard */
		const mach_port_delta_t delta = (mach_port_delta_t)gmc_word(c);
		const uint64_t guard = gmc_u64(c);
		if (self) return KERN_INVALID_RIGHT;
		kr = mach_port_destruct(task, name, delta, (mach_port_context_t)guard);
		break;
	}
	case 41: { /* guard: context, strict */
		const uint64_t guard = gmc_u64(c);
		if (self) return KERN_INVALID_RIGHT;
		return mach_port_guard(task, name, (mach_port_context_t)guard, (boolean_t)gmc_word(c));
	}
	case 42: /* unguard: context */
		if (self) return KERN_INVALID_RIGHT;
		return mach_port_unguard(task, name, (mach_port_context_t)gmc_u64(c));
	case 76: { /* type: out */
		mach_port_type_t type = 0;
		kr = mach_port_type(task, name, &type);
		if (!kr && !gmc_put(g, gmc_word(c), type, 4)) return KERN_MEMORY_ERROR;
		return kr;
	}
	case 77: { /* request_notification: msgid, sync, notify, disposition, previous out */
		const mach_msg_id_t id = (mach_msg_id_t)gmc_word(c);
		const mach_port_mscount_t sync = (mach_port_mscount_t)gmc_word(c);
		const mach_port_name_t notify = (mach_port_name_t)gmc_word(c);
		const mach_msg_type_name_t how = (mach_msg_type_name_t)gmc_word(c);
		const uint64_t out = gmc_word(c);
		if (!gmc_has(g, notify)) return KERN_INVALID_CAPABILITY;
		mach_port_t previous = MACH_PORT_NULL;
		kr = mach_port_request_notification(task, name, id, sync, notify, how, &previous);
		if (kr) return kr;
		gmc_give(g, previous, GMC_PORT);
		return gmc_put(g, out, previous, 4) ? KERN_SUCCESS : KERN_MEMORY_ERROR;
	}
	default: gmc_die(g, "unsupported mach trap %u", nr);
	}
	gmc_prune(g, name);
	return kr;
}

int guest_mach_trap_words(const struct gmc *g, unsigned nr)
{
	const int w = g->abi == GM_ABI_X86_64 ? 0 : 1; /* the extra word of each 64-bit argument */
	switch (nr) {
	case 26: case 27: case 28: case 29: case 50: case 60: return 0;
	case 59: case 89: return 1;
	case 18: return 2;
	case 16: case 20: case 22: case 23: case 61: case 76: return 3;
	case 19: case 21: return 4;
	case 24: case 25: case 41: return 4 + w;
	case 42: return 3 + w;
	case 77: return 7;
	case 91: return 0;
	case 33: case 34: case 36: case 92: return 1;
	case 35: case 37: return 2;
	case 38: return 3;
	case 39: return 4;
	case 90: return 1 + w;
	case 93: return 2 + w;
	case 94: return 2;
	case 31: return 7;
	case 32: return 8;
	case 47: return 8;
	case 12: return 3 + 2 * w;
	case 14: return 5 + 2 * w;
	case 10: return 4 + w;
	case 15: return 6 + 2 * w;
	default: return -1;
	}
}

uint64_t guest_mach_trap(struct gmc *g, unsigned nr, const uint64_t a[GMC_ARGS])
{
	struct gmc_args c = { g, a, 0 };
	switch (nr) {
	case 26: { /* mach_reply_port */
		const mach_port_t p = mach_reply_port();
		gmc_give(g, p, GMC_PORT);
		return p;
	}
	case 50: { /* thread_get_special_reply_port */
		const mach_port_t p = thread_get_special_reply_port();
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
	case 59: case 60: case 61: /* swtch_pri, swtch, thread_switch: only a yield */
		sched_yield();
		return 0;
	case 89: { /* mach_timebase_info: out */
		const uint64_t out = gmc_word(&c);
		uint8_t b[8];
		gmc_store(g, b, g->clock.numer, 4);
		gmc_store(g, b + 4, g->clock.denom, 4);
		return gmc_write(g, out, b, sizeof b) ? KERN_SUCCESS : KERN_MEMORY_ERROR;
	}
	default:
		if (guest_mach_trap_words(g, nr) < 0) gmc_die(g, "unsupported mach trap %u", nr);
		if (nr >= 10 && nr <= 15) return (uint32_t)gmc_vm_trap(g, nr, &c);
		if (nr >= 33 && nr <= 39) return (uint32_t)gmc_semaphore_trap(g, nr, &c);
		if (nr == 31 || nr == 32 || nr == 47) return (uint32_t)gmc_msg_trap(g, nr, &c);
		if (nr >= 90 && nr <= 94) return gmc_timer_trap(g, nr, &c);
		return (uint32_t)port_trap(g, nr, &c);
	}
}
