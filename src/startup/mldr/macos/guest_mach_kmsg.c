/* SPDX-License-Identifier: GPL-3.0-only */
/* The MIG calls a guest makes on its task, host and clock ports. Each one served is listed in serve(); any other id ends
 * the guest. The engine answers itself, so no message of a guest's ever reaches a kernel object of the engine's. Message
 * ids and field order are those of XNU's public .defs files; every field is 4-byte packed, so one layout serves every
 * guest ABI and only the byte order differs. */
#include "guest_mach_priv.h"
#include "gmem.h"

#include <mach/clock.h>
#include <mach/mach_vm.h>
#include <string.h>

#define HDR 24u

struct req {
	const uint8_t *p;
	uint32_t size, at; /* at: the next field, behind the NDR record */
	mach_port_name_t port;    /* the one port descriptor, if any */
	mach_port_name_t clock;   /* where the request went */
};

struct rep {
	uint8_t p[512];
	uint32_t len;
	mach_port_name_t port; /* to travel as a descriptor, MOVE_SEND */
	bool has_port;
	bool empty_ool_ports; /* task_threads: reply with count=0 OOL ports descriptor */
};

static uint64_t field(struct gmc *g, struct req *q, unsigned bytes)
{
	if (q->size - q->at < bytes) gmc_die(g, "mach kernel call: a request is too short");
	const uint64_t v = gmc_load(g, q->p + q->at, bytes);
	q->at += bytes;
	return v;
}

static void out32(struct gmc *g, struct rep *r, uint64_t v)
{
	gmc_store(g, r->p + r->len, v, 4);
	r->len += 4;
}

static void out64(struct gmc *g, struct rep *r, uint64_t v)
{
	gmc_store(g, r->p + r->len, v, 8);
	r->len += 8;
}

static void give_port(struct rep *r, mach_port_name_t port)
{
	r->port = port;
	r->has_port = true;
}

/* host_info: the host's numbers, with the processor the guest is built for */
static kern_return_t host_info_of(struct gmc *g, int flavor, uint32_t asked, struct rep *r)
{
	integer_t info[32];
	mach_msg_type_number_t n = asked < 32 ? asked : 32;
	if (flavor != HOST_BASIC_INFO && flavor != HOST_PRIORITY_INFO && flavor != HOST_SCHED_INFO)
		gmc_die(g, "host_info: flavor %d is not served", flavor);
	const kern_return_t kr = host_info(g->host, flavor, info, &n);
	if (kr) return kr;
	if (flavor == HOST_BASIC_INFO && n >= 5) {
		info[3] = g->abi == GM_ABI_PPC ? CPU_TYPE_POWERPC : CPU_TYPE_X86;
		info[4] = g->abi == GM_ABI_PPC ? 10 /* 7400 */ : 3 /* all x86 */;
	}
	out32(g, r, n);
	for (uint32_t i = 0; i < n; i++) {
		if (flavor == HOST_BASIC_INFO && i == 10 && n >= 12) { /* max_mem is one 64-bit field */
			uint64_t v;
			memcpy(&v, &info[10], 8);
			out64(g, r, v);
			i++;
		} else {
			out32(g, r, (uint32_t)info[i]);
		}
	}
	return KERN_SUCCESS;
}

/* A memory entry a service sent, into the window. Only whole host pages can be shared with another process. */
/* The body of the reply behind its return code, and that code. */
static kern_return_t serve(struct gmc *g, enum gmc_kind to, uint32_t id, struct req *q, struct rep *r)
{
	const mach_port_t task = mach_task_self();
	if (to == GMC_HOST) switch (id) {
	case 200: { /* host_info: flavor, count */
		const int flavor = (int)field(g, q, 4);
		return host_info_of(g, flavor, (uint32_t)field(g, q, 4), r);
	}
	case 202: /* host_page_size: the guest's page */
		out32(g, r, GMEM_PAGE);
		return KERN_SUCCESS;
	case 206: { /* host_get_clock_service */
		clock_serv_t clock = MACH_PORT_NULL;
		const kern_return_t kr = host_get_clock_service(g->host, (clock_id_t)field(g, q, 4), &clock);
		if (!kr) gmc_give(g, clock, GMC_CLOCK), give_port(r, clock);
		return kr;
	}
	}
	if (to == GMC_CLOCK && id == 1000) { /* clock_get_time */
		mach_timespec_t now = { 0 };
		const kern_return_t kr = clock_get_time(q->clock, &now);
		out32(g, r, now.tv_sec);
		out32(g, r, (uint32_t)now.tv_nsec);
		return kr;
	}
	if (to == GMC_TASK) switch (id) {
	case 3402: /* task_threads: empty OOL ports list so objc4 proceeds */
		r->empty_ool_ports = true;
		return KERN_SUCCESS;
	case 3418: { /* semaphore_create: policy, value */
		const int policy = (int)field(g, q, 4);
		semaphore_t s = MACH_PORT_NULL;
		const kern_return_t kr = semaphore_create(task, &s, policy, (int)field(g, q, 4));
		if (!kr) gmc_give(g, s, GMC_PORT), give_port(r, s);
		return kr;
	}
	case 3419: { /* semaphore_destroy */
		if (gmc_kind_of(g, q->port) != GMC_PORT) return KERN_INVALID_ARGUMENT;
		const kern_return_t kr = semaphore_destroy(task, q->port);
		gmc_prune(g, q->port);
		return kr;
	}
	case 3409: { /* task_get_special_port: which */
		const int which = (int)field(g, q, 4);
		if (which != TASK_BOOTSTRAP_PORT) gmc_die(g, "task_get_special_port: port %d is not served", which);
		mach_port_t boot = MACH_PORT_NULL;
		const kern_return_t kr = task_get_special_port(task, which, &boot);
		if (!kr) gmc_give(g, boot, GMC_BOOTSTRAP), give_port(r, boot);
		return kr;
	}
	case 3205: case 3207: case 3217: case 3218: case 3228: case 3229: { /* mach_port_*: a name first */
		const mach_port_name_t name = (mach_port_name_t)field(g, q, 4);
		const enum gmc_kind k = gmc_kind_of(g, name);
		if (k == GMC_NONE) return KERN_INVALID_NAME;
		if (id == 3205) { /* destroy */
			if (k != GMC_PORT) return KERN_INVALID_ARGUMENT;
#pragma clang diagnostic push
#pragma clang diagnostic ignored "-Wdeprecated-declarations"
			const kern_return_t kr = mach_port_destroy(task, name);
#pragma clang diagnostic pop
			gmc_prune(g, name);
			return kr;
		}
		if (id == 3207) { /* get_refs: right */
			mach_port_urefs_t refs = 0;
			const kern_return_t kr = mach_port_get_refs(task, name, (mach_port_right_t)field(g, q, 4), &refs);
			out32(g, r, refs);
			return kr;
		}
		if (id == 3228) { /* get_context */
			mach_port_context_t context = 0;
			const kern_return_t kr = mach_port_get_context(task, name, &context);
			out64(g, r, context);
			return kr;
		}
		if (id == 3229) return mach_port_set_context(task, name, (mach_port_context_t)field(g, q, 8));
		const mach_port_flavor_t flavor = (mach_port_flavor_t)field(g, q, 4);
		mach_msg_type_number_t n = (mach_msg_type_number_t)field(g, q, 4);
		integer_t info[32];
		if (n > 17) n = 17; /* the largest of these structures */
		if (id == 3218) { /* set_attributes: flavor, count, words */
			for (uint32_t i = 0; i < n; i++) info[i] = (integer_t)field(g, q, 4);
			return mach_port_set_attributes(task, name, flavor, info, n);
		}
		const kern_return_t kr = mach_port_get_attributes(task, name, flavor, info, &n);
		out32(g, r, kr ? 0 : n);
		for (uint32_t i = 0; !kr && i < n; i++) out32(g, r, (uint32_t)info[i]);
		return kr;
	}
	}
	gmc_die(g, "mach kernel call: message %u to the %s port is not served", id,
	    to == GMC_TASK ? "task" : to == GMC_HOST ? "host" : to == GMC_THREAD ? "thread" : "clock");
}

kern_return_t gmc_kernel_call(struct gmc *g, enum gmc_kind to, const uint8_t *msg, uint32_t size, uint64_t rmsg, uint32_t rcv_size)
{
	struct req q = { msg, size, HDR, MACH_PORT_NULL, (mach_port_name_t)gmc_load(g, msg + 8, 4) };
	const uint32_t bits = (uint32_t)gmc_load(g, msg, 4), id = (uint32_t)gmc_load(g, msg + 20, 4);
	const mach_port_name_t local = (mach_port_name_t)gmc_load(g, msg + 12, 4);
	if (bits & MACH_MSGH_BITS_COMPLEX) {
		if (field(g, &q, 4) != 1 || size - q.at < 12 || msg[q.at + 11] != MACH_MSG_PORT_DESCRIPTOR)
			gmc_die(g, "mach kernel call: message %u has descriptors that are not served", id);
		q.port = (mach_port_name_t)gmc_load(g, msg + q.at, 4);
		if (!gmc_has(g, q.port)) return MACH_SEND_INVALID_RIGHT;
		q.at += 12;
	}
	if (size - q.at >= 8) q.at += 8; /* the NDR record */
	struct rep body = { .len = 0 };
	const kern_return_t rc = serve(g, to, id, &q, &body);
	/* the reply: header, then either a port descriptor, or NDR, return code and the values */
	uint8_t out[600] = { 0 };
	uint32_t n = HDR;
	const bool port = !rc && body.has_port;
	const bool ool0 = !rc && body.empty_ool_ports;
	gmc_store(g, out, MACH_MSGH_BITS(0, MACH_MSG_TYPE_MOVE_SEND_ONCE) | ((port || ool0) ? MACH_MSGH_BITS_COMPLEX : 0), 4);
	gmc_store(g, out + 12, local, 4);
	gmc_store(g, out + 20, id + 100, 4);
	if (port) {
		gmc_store(g, out + n, 1, 4);
		gmc_store(g, out + n + 4, body.port, 4);
		out[n + 4 + 10] = MACH_MSG_TYPE_MOVE_SEND;
		n += 16;
	} else if (ool0) {
		gmc_store(g, out + n, 1, 4);
		n += 4;
		if (g->abi == GM_ABI_X86_64) {
			out[n + 9] = MACH_MSG_VIRTUAL_COPY;
			out[n + 10] = MACH_MSG_TYPE_PORT_SEND;
			out[n + 11] = MACH_MSG_OOL_PORTS_DESCRIPTOR;
			n += 16;
		} else {
			out[n + 9] = MACH_MSG_VIRTUAL_COPY;
			out[n + 10] = MACH_MSG_TYPE_PORT_SEND;
			out[n + 11] = MACH_MSG_OOL_PORTS_DESCRIPTOR;
			n += 12;
		}
		out[n + 4] = g->abi == GM_ABI_PPC ? 0 : 1; /* NDR int_rep */
		gmc_store(g, out + n + 8, 0, 4); /* act_listCnt = 0 */
		n += 12;
	} else {
		out[n + 4] = g->abi == GM_ABI_PPC ? 0 : 1; /* NDR int_rep: big or little endian */
		gmc_store(g, out + n + 8, (uint32_t)rc, 4);
		n += 12;
		if (!rc) memcpy(out + n, body.p, body.len), n += body.len;
	}
	gmc_store(g, out + 4, n, 4);
	gmc_store(g, out + n + 4, 8, 4); /* the shortest trailer: type 0, size 8 */
	if (rcv_size < n + 8) return MACH_RCV_TOO_LARGE;
	return gmc_write(g, rmsg, out, n + 8) ? MACH_MSG_SUCCESS : MACH_RCV_INVALID_DATA;
}

