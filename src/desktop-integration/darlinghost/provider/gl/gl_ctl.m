/* SPDX-License-Identifier: GPL-3.0-only */
/* DH_KIND_GL (ids 2000-2199): control-queue lifecycle, region accounting, and per-context serial dispatch. */
#import <Foundation/Foundation.h>
#include <pthread.h>
#include <stdlib.h>
#include <string.h>
#include "dh_shared.h"
#include "gl_internal.h"

#define GL_MAX_CTXS 64u
#define GL_MAX_PER_PROC 8u

static pthread_mutex_t g_gl_mu = PTHREAD_MUTEX_INITIALIZER;
static dh_gl_ctx *g_gl_ctxs[GL_MAX_CTXS];

static const dh_msg_schema gl_schema[] = {
	{ DH_MSG_GL_CREATE, DH_PORT_CONNECTION, sizeof(dh_msg_gl_create), 0, 0 },
	{ DH_MSG_GL_RESIZE, DH_PORT_CONNECTION, sizeof(dh_msg_gl_resize), 0, 0 },
	{ DH_MSG_GL_SUBMIT, DH_PORT_CONNECTION, sizeof(dh_msg_gl_submit), 0, 0 },
	{ DH_MSG_GL_SWAP, DH_PORT_CONNECTION, sizeof(dh_msg_gl_swap), 0, 0 },
	{ DH_MSG_GL_DESTROY, DH_PORT_CONNECTION, sizeof(dh_msg_gl_destroy), 0, 0 },
	{ DH_MSG_GL_CREATE_REPLY, DH_PORT_REPLY, sizeof(dh_msg_gl_create_reply), 1, DH_GL_CREATE_PORTS },
	{ DH_MSG_GL_RESIZE_REPLY, DH_PORT_REPLY, sizeof(dh_msg_gl_resize_reply), 1, DH_GL_RESIZE_PORTS },
	{ DH_MSG_GL_SUBMIT_REPLY, DH_PORT_REPLY, sizeof(dh_msg_gl_submit_reply), 0, 0 },
	{ DH_MSG_GL_SWAP_REPLY, DH_PORT_REPLY, sizeof(dh_msg_gl_swap_reply), 0, 0 },
	{ DH_MSG_GL_DESTROY_REPLY, DH_PORT_REPLY, sizeof(dh_msg_gl_destroy_reply), 0, 0 },
};

static int desc_ok(const dh_gl_desc *d, uint32_t *cmd_bytes)
{
	if (!d || d->flags != 0) return 0;
	if (d->width == 0 || d->height == 0 || d->width > DH_GL_MAX_DIM || d->height > DH_GL_MAX_DIM) return 0;
	if (d->profile > DH_GL_PROFILE_CORE41) return 0;
	if (d->color_bits != 0 && d->color_bits != 24 && d->color_bits != 32) return 0;
	if (d->depth_bits != 0 && d->depth_bits != 16 && d->depth_bits != 24) return 0;
	if (d->stencil_bits != 0 && d->stencil_bits != 8) return 0;
	if (d->samples > 1) return 0;
	uint32_t cb = d->cmd_bytes ? d->cmd_bytes : DH_GL_CMD_DEFAULT;
	if (cb < DH_GL_CMD_MIN || cb > DH_GL_CMD_MAX || (cb & (cb - 1))) return 0;
	*cmd_bytes = cb;
	return 1;
}

static uint32_t fb_bytes_for(uint32_t w, uint32_t h)
{
	return dh_region_round((uint64_t)w * (uint64_t)h * 4u);
}

static CGLContextObj retain_share_ctx(uint32_t conn_id, uint32_t handle)
{
	if (!handle) return NULL;
	CGLContextObj out = NULL;
	pthread_mutex_lock(&g_gl_mu);
	for (uint32_t i = 0; i < GL_MAX_CTXS; i++) {
		dh_gl_ctx *c = g_gl_ctxs[i];
		if (c && c->conn_id == conn_id && c->handle == handle && !c->closing && c->cgl) {
			out = CGLRetainContext(c->cgl);
			break;
		}
	}
	pthread_mutex_unlock(&g_gl_mu);
	return out;
}

static int track_ctx(dh_gl_ctx *ctx)
{
	int ok = 0;
	pthread_mutex_lock(&g_gl_mu);
	for (uint32_t i = 0; i < GL_MAX_CTXS; i++) {
		if (!g_gl_ctxs[i]) { g_gl_ctxs[i] = ctx; ok = 1; break; }
	}
	pthread_mutex_unlock(&g_gl_mu);
	return ok;
}

static void untrack_ctx(dh_gl_ctx *ctx)
{
	pthread_mutex_lock(&g_gl_mu);
	for (uint32_t i = 0; i < GL_MAX_CTXS; i++) {
		if (g_gl_ctxs[i] == ctx) { g_gl_ctxs[i] = NULL; break; }
	}
	pthread_mutex_unlock(&g_gl_mu);
}

static void gl_free_ctx(dh_gl_ctx *ctx)
{
	ctx->q = NULL; /* ARC-strong field: release queue (GCD retains it while running close block) */
	dh_region_destroy(&ctx->cmd_region);
	dh_region_destroy(&ctx->reply_region);
	dh_region_destroy(&ctx->fb_region);
	free(ctx->cmd_scratch);
	free(ctx->reply_scratch);
	free(ctx->fb_scratch);
	free(ctx);
}

static int32_t gl_open(dh_chan *ch, const dh_req *q, dh_rsp *r, void **state)
{
	dh_gl_desc d;
	uint32_t cmd_bytes = 0;
	if (q->body_size != sizeof d) return DH_E_INVAL;
	__builtin_memcpy(&d, q->body, sizeof d);
	if (!desc_ok(&d, &cmd_bytes)) return DH_E_INVAL;

	CGLContextObj share = NULL;
	if (d.share_ctx) {
		share = retain_share_ctx(q->conn_id, d.share_ctx);
		if (!share) return DH_E_HANDLE;
	}

	uint32_t fb_bytes = fb_bytes_for(d.width, d.height);
	uint32_t reply_bytes = dh_region_round(DH_GL_REPLY_BYTES);
	uint32_t cmd_round = dh_region_round(cmd_bytes);
	if (!fb_bytes || !reply_bytes || !cmd_round) {
		if (share) CGLReleaseContext(share);
		return DH_E_INVAL;
	}
	uint64_t total_reserve = (uint64_t)cmd_round * 2u + (uint64_t)reply_bytes * 2u + (uint64_t)fb_bytes * 2u;
	int32_t st = dh_chan_reserve(ch, total_reserve);
	if (st != DH_OK) {
		if (share) CGLReleaseContext(share);
		return st;
	}

	dh_gl_ctx *ctx = calloc(1, sizeof *ctx);
	if (!ctx) {
		if (share) CGLReleaseContext(share);
		return DH_E_PROVIDER;
	}
	ctx->ch = ch;
	ctx->conn_id = q->conn_id;
	ctx->handle = dh_chan_handle(ch);
	ctx->profile = d.profile;
	ctx->width = d.width;
	ctx->height = d.height;
	ctx->color_bits = d.color_bits ? d.color_bits : 32;
	ctx->depth_bits = d.depth_bits ? d.depth_bits : 24;
	ctx->stencil_bits = d.stencil_bits;
	ctx->samples = d.samples;
	ctx->cmd_bytes = cmd_round;
	ctx->reply_bytes = reply_bytes;
	ctx->fb_bytes = fb_bytes;
	ctx->reserved_fb = fb_bytes;
	ctx->unpack_align = 4;
	ctx->pack_align = 4;

	mach_port_t reply_ro = MACH_PORT_NULL, fb_ro = MACH_PORT_NULL;
	__block int32_t init_st = DH_E_PROVIDER;
	ctx->cmd_scratch = malloc(cmd_round);
	ctx->reply_scratch = malloc(reply_bytes);
	ctx->fb_scratch = malloc(fb_bytes);
	if (!ctx->cmd_scratch || !ctx->reply_scratch || !ctx->fb_scratch) { st = DH_E_PROVIDER; goto fail; }
	if ((st = dh_region_create(&ctx->cmd_region, cmd_round)) != DH_OK) goto fail;
	if ((st = dh_region_create(&ctx->reply_region, reply_bytes)) != DH_OK) goto fail;
	if ((st = dh_region_create(&ctx->fb_region, fb_bytes)) != DH_OK) goto fail;
	if ((st = dh_region_sub_readonly(&ctx->reply_region, 0, reply_bytes, &reply_ro)) != DH_OK) goto fail;
	if ((st = dh_region_sub_readonly(&ctx->fb_region, 0, fb_bytes, &fb_ro)) != DH_OK) goto fail;

	ctx->q = dispatch_queue_create("org.darlinghq.host.gl", DISPATCH_QUEUE_SERIAL);
	if (!ctx->q) { st = DH_E_PROVIDER; goto fail; }
	dispatch_sync(ctx->q, ^{ init_st = dh_gl_host_init(ctx, share); });
	if (share) { CGLReleaseContext(share); share = NULL; }
	if (init_st != DH_OK) { st = init_st; goto fail; }
	if (!track_ctx(ctx)) { st = DH_E_LIMIT; goto fail; }

	r->ports[DH_GL_RP_CMD].name = ctx->cmd_region.entry;
	r->ports[DH_GL_RP_CMD].disposition = MACH_MSG_TYPE_COPY_SEND;
	r->ports[DH_GL_RP_REPLY].name = reply_ro;
	r->ports[DH_GL_RP_REPLY].disposition = MACH_MSG_TYPE_MOVE_SEND;
	r->ports[DH_GL_RP_FB].name = fb_ro;
	r->ports[DH_GL_RP_FB].disposition = MACH_MSG_TYPE_MOVE_SEND;
	r->body[2] = ctx->cmd_bytes;
	r->body[3] = ctx->reply_bytes;
	r->body[4] = ctx->fb_bytes;
	r->body[5] = ctx->width;
	r->body[6] = ctx->height;
	*state = ctx;
	return DH_OK;

fail:
	if (share) CGLReleaseContext(share);
	if (MACH_PORT_VALID(reply_ro)) mach_port_deallocate(mach_task_self(), reply_ro);
	if (MACH_PORT_VALID(fb_ro)) mach_port_deallocate(mach_task_self(), fb_ro);
	if (ctx->q) {
		dispatch_sync(ctx->q, ^{ dh_gl_host_destroy(ctx); });
		ctx->q = NULL;
	}
	gl_free_ctx(ctx);
	return st;
}

static int32_t gl_handle_resize(dh_chan *ch, dh_gl_ctx *ctx, const dh_req *q, dh_rsp *r)
{
	uint32_t body[3];
	if (q->body_size != sizeof body) return DH_E_INVAL;
	__builtin_memcpy(body, q->body, sizeof body);
	uint32_t w = body[1], h = body[2];
	if (!w || !h || w > DH_GL_MAX_DIM || h > DH_GL_MAX_DIM) return DH_E_INVAL;
	/* Never block the control queue behind queued async submit/swap batches. */
	if (__atomic_load_n(&ctx->pending, __ATOMIC_ACQUIRE) != 0) return DH_E_LIMIT;

	uint32_t need = fb_bytes_for(w, h);
	if (!need) return DH_E_INVAL;
	if (need > ctx->reserved_fb) {
		uint64_t delta = ((uint64_t)need - ctx->reserved_fb) * 2u;
		int32_t st = dh_chan_reserve(ch, delta);
		if (st != DH_OK) return st;
		ctx->reserved_fb = need;
	}
	dh_region new_fb = { 0 };
	mach_port_t new_ro = MACH_PORT_NULL;
	uint8_t *new_scratch = malloc(need);
	if (!new_scratch) return DH_E_PROVIDER;
	int32_t st = dh_region_create(&new_fb, need);
	if (st == DH_OK) st = dh_region_sub_readonly(&new_fb, 0, need, &new_ro);
	if (st != DH_OK) {
		if (MACH_PORT_VALID(new_ro)) mach_port_deallocate(mach_task_self(), new_ro);
		dh_region_destroy(&new_fb);
		free(new_scratch);
		return st;
	}
	__block int32_t rst = DH_E_PROVIDER;
	dispatch_sync(ctx->q, ^{
		rst = dh_gl_host_resize(ctx, w, h);
		if (rst == DH_OK) {
			dh_region old_fb = ctx->fb_region;
			uint8_t *old_s = ctx->fb_scratch;
			ctx->fb_region = new_fb;
			ctx->fb_scratch = new_scratch;
			ctx->fb_bytes = need;
			ctx->width = w;
			ctx->height = h;
			dh_region_destroy(&old_fb);
			free(old_s);
		}
	});
	if (rst != DH_OK) {
		mach_port_deallocate(mach_task_self(), new_ro);
		dh_region_destroy(&new_fb);
		free(new_scratch);
		return rst;
	}
	r->ports[0].name = new_ro;
	r->ports[0].disposition = MACH_MSG_TYPE_MOVE_SEND;
	r->body[1] = need;
	r->body[2] = w;
	r->body[3] = h;
	/* Note: if reply delivery fails after this point, dh_channel does not notify the kind. */
	return DH_OK;
}

static int32_t gl_control(dh_chan *ch, void *state, const dh_req *q, dh_rsp *r)
{
	dh_gl_ctx *ctx = state;
	if (q->id == DH_MSG_GL_RESIZE) return gl_handle_resize(ch, ctx, q, r);
	if (q->id == DH_MSG_GL_SUBMIT) {
		uint32_t body[4];
		if (q->body_size != sizeof body) return DH_E_INVAL;
		__builtin_memcpy(body, q->body, sizeof body);
		uint32_t cbytes = body[1], rcap = body[2], flags = body[3];
		if (flags != 0 || cbytes > ctx->cmd_bytes || rcap > ctx->reply_bytes || (cbytes & 3)) return DH_E_INVAL;
		if (__atomic_load_n(&ctx->pending, __ATOMIC_ACQUIRE) >= DH_GL_MAX_PENDING) return DH_E_LIMIT;
		mach_port_t reply = dh_take_reply(ch);
		if (reply == MACH_PORT_NULL) return DH_OK;
		__atomic_fetch_add(&ctx->pending, 1, __ATOMIC_ACQ_REL);
		dispatch_async(ctx->q, ^{
			uint32_t rlen = 0;
			int32_t st = DH_E_DISCONNECTED;
			if (!__atomic_load_n(&ctx->closing, __ATOMIC_ACQUIRE)) {
				if (cbytes) dh_shared_out(ctx->cmd_scratch, ctx->cmd_region.addr, cbytes);
				dh_gl_batch b = { ctx->cmd_scratch, cbytes, ctx->reply_scratch, rcap, 0 };
				st = dh_gl_exec_batch(ctx, &b);
				if (st == DH_OK && b.reply_len) {
					dh_shared_in(ctx->reply_region.addr, ctx->reply_scratch, b.reply_len);
					rlen = b.reply_len;
				}
			}
			__atomic_fetch_sub(&ctx->pending, 1, __ATOMIC_ACQ_REL);
			dh_late_reply(reply, DH_MSG_GL_SUBMIT_REPLY, st, &rlen, 1);
		});
		return DH_OK;
	}
	if (q->id == DH_MSG_GL_SWAP) {
		if (q->body_size != 4) return DH_E_INVAL;
		if (__atomic_load_n(&ctx->pending, __ATOMIC_ACQUIRE) >= DH_GL_MAX_PENDING) return DH_E_LIMIT;
		mach_port_t reply = dh_take_reply(ch);
		if (reply == MACH_PORT_NULL) return DH_OK;
		__atomic_fetch_add(&ctx->pending, 1, __ATOMIC_ACQ_REL);
		dispatch_async(ctx->q, ^{
			uint32_t extra[2] = { 0, 0 };
			int32_t st = DH_E_DISCONNECTED;
			if (!__atomic_load_n(&ctx->closing, __ATOMIC_ACQUIRE)) {
				st = dh_gl_host_swap(ctx, ctx->fb_scratch);
				if (st == DH_OK) {
					uint32_t bytes = ctx->width * ctx->height * 4u;
					dh_shared_in(ctx->fb_region.addr, ctx->fb_scratch, bytes);
					extra[0] = ctx->width;
					extra[1] = ctx->height;
				}
			}
			__atomic_fetch_sub(&ctx->pending, 1, __ATOMIC_ACQ_REL);
			dh_late_reply(reply, DH_MSG_GL_SWAP_REPLY, st, extra, 2);
		});
		return DH_OK;
	}
	return DH_E_INVAL;
}

static void gl_close(dh_chan *ch, void *state)
{
	dh_gl_ctx *ctx = state;
	__atomic_store_n(&ctx->closing, 1, __ATOMIC_RELEASE);
	untrack_ctx(ctx);
	dispatch_async(ctx->q, ^{
		dh_gl_host_destroy(ctx);
		gl_free_ctx(ctx);
		dh_chan_closed(ch);
	});
}

const dh_channel_ops gl_channel_ops = {
	.name = "gl",
	.first_id = DH_ID_GL_FIRST,
	.last_id = DH_ID_GL_LAST,
	.open_id = DH_MSG_GL_CREATE,
	.destroy_id = DH_MSG_GL_DESTROY,
	.schema = gl_schema,
	.n_schema = sizeof(gl_schema) / sizeof(gl_schema[0]),
	.max_per_process = GL_MAX_PER_PROC,
	.open = gl_open,
	.control = gl_control,
	.close = gl_close,
};
