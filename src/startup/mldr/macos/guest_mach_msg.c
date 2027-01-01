/* SPDX-License-Identifier: GPL-3.0-only */
/* mach_msg, mach_msg_overwrite and mach_msg2 of a guest. Each message is a private copy, converted by guest_mach, checked
 * against the guest's names, and sent or received by the host's own mach_msg_overwrite; a message to the task, thread,
 * host or clock port never reaches the host kernel (guest_mach_kmsg.c). Send and receive are two host calls. A signal
 * ends either with the *_INTERRUPTED code, and the guest's libsystem_kernel decides whether to go on, as on XNU.
 * Argument layouts: XNU's mach_traps.h and message.h (facts only). */
#include "guest_mach_priv.h"
#include "gmem.h"

#include <mach/message.h>
#include <string.h>

#define HDR 24u
#define MSG_MAX (16u << 20) /* ours: a larger inline message is refused */

/* libsystem_kernel's 64-bit option: the message is given as a vector of buffers */
#define OPT64_VECTOR 0x100000000ull

enum {
	/* hints about scheduling and priority: dropped, nothing a guest can see changes */
	OPT_HINTS = 0x20 /* send override */ | 0x4000 /* rcv sync wait */ | 0x8000 /* rcv sync peek */ | 0x10000 /* filter nonfatal */ |
	    0x40000 | 0x80000 /* importance */ | 0x100000 | 0x200000 | 0x800000, /* sync override, qos, checkin */
	/* read here, or passed to the host */
	OPT_SERVED = 0x1 | 0x2 | 0x4 | 0x8 | 0x10 | 0x40 | 0x100 | 0x400 | 0x800 /* rcv voucher: none is given */ |
	    (int)0xff000000u /* trailer */,
};

struct msg_call {
	uint64_t smsg, rmsg;
	uint32_t option, send_size, rcv_size, rcv_name, timeout;
	const uint32_t *hdr; /* mach_msg2: bits, remote, local, voucher, id from the registers */
};

static void *gm_pin(void *arg, uint64_t gaddr, uint64_t len, bool write)
{
	const struct gmc *g = arg;
	return gmc_pin(g, gaddr, len, write ? GMEM_PROT_WRITE : GMEM_PROT_READ);
}

static void gm_unpin(void *arg, uint64_t gaddr, uint64_t len)
{
	const struct gmc *g = arg;
	gmem_unpin((uint64_t)g->gs->win + guest_sys_xlate(g->gs, gaddr, len), len);
	guest_sys_invalidate(g->gs, gaddr, len);
}

static int gm_map(void *arg, uint64_t len, uint64_t *gaddr)
{
	struct gmc *g = arg;
	return guest_sys_vm_alloc(g->gs, true, 0, len, 0, gaddr);
}

static int gm_unmap(void *arg, uint64_t gaddr, uint64_t len)
{
	struct gmc *g = arg;
	return guest_sys_vm_free(g->gs, gaddr, len);
}

static bool gm_can_unmap(void *arg, uint64_t gaddr, uint64_t len)
{
	const struct gmc *g = arg;
	return guest_sys_in_window(g->gs, gaddr, len) && !guest_sys_hits_slot(g->gs, gaddr, len);
}

static struct guest_mach gm_of(struct gmc *g)
{
	return (struct guest_mach){ g->abi, { g, gm_pin, gm_unpin, gm_map, gm_unmap, gm_can_unmap, g->guard } };
}

static uint32_t host32(const uint8_t *p) { uint32_t v; memcpy(&v, p, 4); return v; }

/* The host-layout message's descriptors: f sees each port name and each out-of-line port array (with its place). */
static void each_right(uint8_t *h, uint32_t size, void (*f)(void *, mach_port_name_t),
    void (*array)(void *, uint32_t desc, const mach_port_name_t *, uint32_t n, uint8_t *at), void *arg)
{
	if (!(host32(h) & MACH_MSGH_BITS_COMPLEX) || size < HDR + 4) return;
	uint32_t at = HDR + 4;
	const uint32_t n = host32(h + HDR);
	for (uint32_t i = 0; i < n && size - at >= 12; i++) {
		const uint8_t type = h[at + 11];
		const uint32_t len = type == MACH_MSG_PORT_DESCRIPTOR ? 12 : 16;
		if (size - at < len) return;
		if (type == MACH_MSG_PORT_DESCRIPTOR) f(arg, host32(h + at));
		else if (type == MACH_MSG_GUARDED_PORT_DESCRIPTOR) f(arg, host32(h + at + 12));
		else if (type == MACH_MSG_OOL_PORTS_DESCRIPTOR) {
			uint64_t addr;
			memcpy(&addr, h + at, 8);
			array(arg, i, (const mach_port_name_t *)(uintptr_t)addr, host32(h + at + 12), h + at);
		}
		at += len;
	}
}

struct check {
	struct gmc *g;
	struct guest_mach_send *st;
	bool bad;
	mach_port_name_t **copies; /* the port arrays the kernel is given: a guest thread cannot change them after the check */
	uint32_t ncopies;
};

/* a name the guest may pass to another process: one of its own, and not a right of the engine's */
static void check_name(void *arg, mach_port_name_t name)
{
	struct check *c = arg;
	if (name == MACH_PORT_NULL || name == MACH_PORT_DEAD) return;
	const enum gmc_kind k = gmc_kind_of(c->g, name);
	if (k == GMC_TASK || k == GMC_THREAD) gmc_die(c->g, "mach_msg: sending the task or a thread port away is not served");
	if (k == GMC_NONE) c->bad = true;
}

static void check_array(void *arg, uint32_t desc, const mach_port_name_t *names, uint32_t n, uint8_t *at)
{
	struct check *c = arg;
	if (!names || !n || (const void *)names == c->g->guard) return;
	mach_port_name_t *copy = n <= MSG_MAX / 4 ? malloc((size_t)n * 4) : NULL;
	mach_port_name_t **list = copy ? realloc(c->copies, (c->ncopies + 1) * sizeof *list) : NULL;
	if (!list) {
		free(copy);
		c->bad = true;
		return;
	}
	c->copies = list;
	c->copies[c->ncopies++] = copy;
	memcpy(copy, names, (size_t)n * 4);
	for (uint32_t w = 0; w < n; w++) check_name(c, copy[w]);
	for (uint32_t k = 0; k < c->st->nool; k++)
		if (c->st->ool[k].idx == desc) c->st->ool[k].sent = copy; /* so that a handed-back message is not freed as a copy */
	const uint64_t addr = (uintptr_t)copy;
	memcpy(at, &addr, 8);
}

static void give_name(void *arg, mach_port_name_t name) { gmc_give(arg, name, GMC_PORT); }
static void give_array(void *arg, uint32_t desc, const mach_port_name_t *names, uint32_t n, uint8_t *at)
{
	(void)desc; (void)at;
	for (uint32_t w = 0; names && w < n; w++) gmc_give(arg, names[w], GMC_PORT);
}

static kern_return_t send_host(struct gmc *g, const struct msg_call *m, uint8_t *gmsg)
{
	const struct guest_mach gm = gm_of(g);
	const uint32_t hcap = m->send_size + m->send_size / 12 * 4 + 16;
	uint8_t *hmsg = malloc(hcap);
	struct guest_mach_send st;
	uint32_t hsize = 0;
	if (!hmsg) return MACH_SEND_NO_BUFFER;
	kern_return_t kr = guest_mach_send_prepare(&gm, gmsg, m->send_size, hmsg, hcap, &hsize, &st);
	if (kr) {
		free(hmsg);
		return kr;
	}
	struct check c = { g, &st, false, NULL, 0 };
	each_right(hmsg, hsize, check_name, check_array, &c);
	if (c.bad) { /* nothing was sent: nothing is taken from the guest */
		guest_mach_send_finish(&gm, &st, MACH_SEND_INVALID_DEST, hmsg, gmsg);
		kr = MACH_SEND_INVALID_RIGHT;
	} else {
		const mach_msg_option_t opt = MACH_SEND_MSG | MACH_SEND_INTERRUPT | (m->option & MACH_SEND_TIMEOUT);
		kr = mach_msg_overwrite((mach_msg_header_t *)hmsg, opt, hsize, 0, MACH_PORT_NULL, m->timeout, MACH_PORT_NULL, NULL, 0);
		const kern_return_t code = kr & ~MACH_MSG_MASK;
		const bool back = code == MACH_SEND_TIMED_OUT || code == MACH_SEND_INTERRUPTED;
		if (back) { /* the kernel gave the rights back, under names of its choosing */
			each_right(hmsg, hsize, give_name, give_array, g);
			gmc_give(g, host32(hmsg + 8), GMC_PORT);
			gmc_give(g, host32(hmsg + 12), GMC_PORT);
		}
		guest_mach_send_finish(&gm, &st, kr, hmsg, gmsg);
		if (back && !gmc_write(g, m->smsg, gmsg, m->send_size)) kr = MACH_SEND_INVALID_DATA;
	}
	for (uint32_t i = 0; i < c.ncopies; i++) free(c.copies[i]);
	free(c.copies);
	free(hmsg);
	return kr;
}

/* What the kernel leaves in the buffer of a message that does not fit: the header and a short trailer. */
static void put_short(struct gmc *g, const struct msg_call *m, const uint8_t *h)
{
	uint8_t out[HDR + 8];
	for (unsigned i = 0; i < sizeof out; i += 4) gmc_store(g, out + i, host32(h + i), 4);
	gmc_write(g, m->rmsg, out, m->rcv_size < sizeof out ? m->rcv_size : sizeof out);
}

static kern_return_t receive(struct gmc *g, const struct msg_call *m)
{
	const struct guest_mach gm = gm_of(g);
	const uint32_t size = m->rcv_size > MSG_MAX ? MSG_MAX : m->rcv_size;
	if (!m->rcv_name || !gmc_has(g, m->rcv_name)) return MACH_RCV_INVALID_NAME;
	const uint32_t hcap = g->abi == GM_ABI_X86_64 ? size : size + size / 12 * 4 + 16;
	uint8_t *h = calloc(1, hcap < HDR + 8 ? HDR + 8 : hcap), *out = malloc(size ? size : 1);
	kern_return_t kr = MACH_RCV_INVALID_DATA;
	if (h && out) {
		const mach_msg_option_t opt = MACH_RCV_MSG | MACH_RCV_INTERRUPT |
		    (m->option & (MACH_RCV_TIMEOUT | MACH_RCV_LARGE | MACH_RCV_LARGE_IDENTITY | 0xff000000u));
		kr = mach_msg_overwrite(NULL, opt, 0, hcap, m->rcv_name, m->timeout, MACH_PORT_NULL, (mach_msg_header_t *)h, 0);
		if (kr == MACH_MSG_SUCCESS) {
			uint32_t total = 0;
			const uint32_t hsize = host32(h + 4) < hcap ? host32(h + 4) : hcap;
			gmc_give(g, host32(h + 8), GMC_PORT); /* the reply right */
			each_right(h, hsize, give_name, give_array, g);
			kr = guest_mach_recv_convert(&gm, h, hcap, out, size, &total);
			if (kr == MACH_RCV_TOO_LARGE) guest_mach_destroy_host(h, hcap);
			else if (!kr && !gmc_write(g, m->rmsg, out, total)) kr = MACH_RCV_INVALID_DATA;
		} else if ((kr & ~MACH_MSG_MASK) == MACH_RCV_TOO_LARGE) {
			put_short(g, m, h);
		}
	}
	free(h);
	free(out);
	return kr;
}

static kern_return_t call(struct gmc *g, const struct msg_call *m)
{
	const bool snd = m->option & MACH_SEND_MSG, rcv = m->option & MACH_RCV_MSG;
	if (m->option & ~(uint32_t)(OPT_SERVED | OPT_HINTS)) gmc_die(g, "mach_msg: options 0x%x are not served", m->option);
	if (!snd) return rcv ? receive(g, m) : MACH_MSG_SUCCESS;
	if (m->send_size < HDR) return MACH_SEND_MSG_TOO_SMALL;
	if (m->send_size > MSG_MAX) return MACH_SEND_TOO_LARGE;
	uint8_t *gmsg = malloc(m->send_size);
	if (!gmsg) return MACH_SEND_NO_BUFFER;
	kern_return_t kr = MACH_SEND_INVALID_DATA;
	if (!gmc_read(g, m->smsg, gmsg, m->send_size)) goto out;
	if (m->hdr) { /* mach_msg2: the header is the registers', whatever the buffer holds */
		gmc_store(g, gmsg, m->hdr[0], 4);
		for (unsigned i = 0; i < 4; i++) gmc_store(g, gmsg + 8 + 4 * i, m->hdr[1 + i], 4);
	}
	const mach_port_name_t remote = (mach_port_name_t)gmc_load(g, gmsg + 8, 4), local = (mach_port_name_t)gmc_load(g, gmsg + 12, 4);
	if (gmc_load(g, gmsg + 16, 4)) gmc_die(g, "mach_msg: vouchers are not served");
	const enum gmc_kind to = gmc_kind_of(g, remote), reply = gmc_kind_of(g, local);
	kr = MACH_SEND_INVALID_DEST;
	if (to == GMC_NONE) goto out;
	kr = MACH_SEND_INVALID_REPLY;
	if (!gmc_has(g, local) || reply == GMC_TASK || reply == GMC_THREAD || reply == GMC_HOST) goto out;
	if (to == GMC_TASK || to == GMC_THREAD || to == GMC_HOST || to == GMC_CLOCK) {
		if (!rcv || m->rcv_name != local) gmc_die(g, "mach_msg: a kernel call without a receive of its reply is not served");
		kr = gmc_kernel_call(g, to, gmsg, m->send_size, m->rmsg, m->rcv_size);
		goto out;
	}
	kr = send_host(g, m, gmsg);
	if (!kr && rcv) kr = receive(g, m);
out:
	free(gmsg);
	return kr;
}

/* Trap 31 (mach_msg), 32 (mach_msg_overwrite) and 47 (mach_msg2). */
kern_return_t gmc_msg_trap(struct gmc *g, unsigned nr, struct gmc_args *c)
{
	struct msg_call m = { 0 };
	uint32_t hdr[5];
	if (nr != 47) {
		m.smsg = m.rmsg = gmc_word(c);
		m.option = (uint32_t)gmc_word(c);
		m.send_size = (uint32_t)gmc_word(c);
		m.rcv_size = (uint32_t)gmc_word(c);
		m.rcv_name = (uint32_t)gmc_word(c);
		m.timeout = (uint32_t)gmc_word(c);
		(void)gmc_word(c); /* the notify port or priority */
		if (nr == 32) {
			const uint64_t rmsg = gmc_word(c);
			if (rmsg) m.rmsg = rmsg;
		}
		return call(g, &m);
	}
	if (g->abi != GM_ABI_X86_64) gmc_die(g, "mach_msg2 is not served for a 32-bit guest");
	const uint64_t data = gmc_word(c), option = gmc_word(c), bits_send = gmc_word(c), ports = gmc_word(c), voucher_id = gmc_word(c),
	    desc_name = gmc_word(c), rcv_prio = gmc_word(c), timeout = gmc_word(c);
	hdr[0] = (uint32_t)bits_send;
	hdr[1] = (uint32_t)ports;
	hdr[2] = (uint32_t)(ports >> 32);
	hdr[3] = (uint32_t)voucher_id;
	hdr[4] = (uint32_t)(voucher_id >> 32);
	m = (struct msg_call){ data, data, (uint32_t)option, (uint32_t)(bits_send >> 32), (uint32_t)rcv_prio,
		(uint32_t)(desc_name >> 32), (uint32_t)timeout, hdr };
	if (option & OPT64_VECTOR) {
		/* send and receive sizes count the vector's entries: the message, then auxiliary data */
		const uint32_t n_send = m.send_size, n_rcv = m.rcv_size;
		struct { uint64_t data, rcv; uint32_t ssize, rsize; } v[2] = { { 0 } };
		const uint32_t n = n_send > n_rcv ? n_send : n_rcv;
		if (n < 1 || n > 2 || !gmc_read(g, data, v, n * sizeof v[0])) return (m.option & MACH_SEND_MSG) ? MACH_SEND_INVALID_DATA : MACH_RCV_INVALID_DATA;
		if ((m.option & MACH_SEND_MSG) && v[1].ssize) gmc_die(g, "mach_msg2: auxiliary data is not served");
		m.smsg = v[0].data;
		m.rmsg = v[0].rcv ? v[0].rcv : v[0].data;
		m.send_size = v[0].ssize;
		m.rcv_size = v[0].rsize;
	}
	return call(g, &m);
}
