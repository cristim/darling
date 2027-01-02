/* SPDX-License-Identifier: GPL-3.0-only */
/* Client side of DH_KIND_GL (ids 2000-2199): separate cmd (rw), reply (ro), and fb (ro) regions mapped via dh_cregion_map. */
#include "dh_client_chan.h"
#include "dh_client_region.h"
#include "dh_gl_proto.h"
#include <pthread.h>
#include <stdlib.h>
#include <string.h>

#define GL_CALL_TIMEOUT_MS 10000u

typedef struct {
	pthread_mutex_t mu; /* serializes cmd/reply/fb access and resize remapping on this context */
	uint32_t cmd_bytes, reply_bytes, fb_bytes;
	uint32_t width, height;
	uint64_t cmd_addr, reply_addr, fb_addr;
} gl_client;

static void gl_client_free(void *p)
{
	gl_client *gc = p;
	if (!gc) return;
	if (gc->cmd_addr) dh_cregion_unmap(gc->cmd_addr, gc->cmd_bytes);
	if (gc->reply_addr) dh_cregion_unmap(gc->reply_addr, gc->reply_bytes);
	if (gc->fb_addr) dh_cregion_unmap(gc->fb_addr, gc->fb_bytes);
	pthread_mutex_destroy(&gc->mu);
	free(gc);
}

static int32_t gl_close_msg(uint32_t conn, uint32_t handle)
{
	dh_msg_gl_destroy q = { { .msgh_id = DH_MSG_GL_DESTROY, .msgh_size = sizeof q }, .handle = handle };
	dh_reply_buf m;
	return dh_call_close(conn, &q.h, sizeof(dh_msg_gl_destroy_reply), 0, &m, GL_CALL_TIMEOUT_MS);
}

int32_t dh_gl_create(uint32_t conn, const dh_gl_desc *d, uint32_t *ctx)
{
	if (!d || !ctx) return DH_E_INVAL;
	*ctx = 0;
	dh_msg_gl_create q = { { .msgh_id = DH_MSG_GL_CREATE, .msgh_size = sizeof q }, .body = *d };
	dh_reply_buf m;
	int32_t st = dh_call_ms(conn, &q.h, sizeof(dh_msg_gl_create_reply), DH_GL_CREATE_PORTS, &m, GL_CALL_TIMEOUT_MS);
	if (st != DH_OK) return st;

	const dh_gl_create_reply_body *rb = dh_reply_body(&m, DH_GL_CREATE_PORTS);
	mach_port_t cmd_e = dh_reply_port(&m, DH_GL_RP_CMD);
	mach_port_t rep_e = dh_reply_port(&m, DH_GL_RP_REPLY);
	mach_port_t fb_e = dh_reply_port(&m, DH_GL_RP_FB);

	gl_client *gc = calloc(1, sizeof *gc);
	if (!gc || !rb->handle || !rb->cmd_bytes || !rb->reply_bytes || !rb->fb_bytes ||
	    !rb->width || !rb->height || rb->width > DH_GL_MAX_DIM || rb->height > DH_GL_MAX_DIM ||
	    (uint64_t)rb->width * rb->height * 4u > rb->fb_bytes ||
	    !MACH_PORT_VALID(cmd_e) || !MACH_PORT_VALID(rep_e) || !MACH_PORT_VALID(fb_e)) {
		st = DH_E_PROVIDER;
		goto fail;
	}
	pthread_mutex_init(&gc->mu, NULL);
	gc->cmd_bytes = rb->cmd_bytes;
	gc->reply_bytes = rb->reply_bytes;
	gc->fb_bytes = rb->fb_bytes;
	gc->width = rb->width;
	gc->height = rb->height;

	if ((st = dh_cregion_map(cmd_e, gc->cmd_bytes, DH_MAP_READ | DH_MAP_WRITE, &gc->cmd_addr)) != DH_OK) goto fail;
	if ((st = dh_cregion_map(rep_e, gc->reply_bytes, DH_MAP_READ, &gc->reply_addr)) != DH_OK) goto fail;
	if ((st = dh_cregion_map(fb_e, gc->fb_bytes, DH_MAP_READ, &gc->fb_addr)) != DH_OK) goto fail;
	dh_cregion_release(cmd_e); cmd_e = MACH_PORT_NULL;
	dh_cregion_release(rep_e); rep_e = MACH_PORT_NULL;
	dh_cregion_release(fb_e); fb_e = MACH_PORT_NULL;

	uint32_t handle = rb->handle;
	dh_cchan *dup = dh_cchan_enter(conn, handle, DH_CK_GL);
	if (dup) { dh_cchan_leave(dup); gl_client_free(gc); return DH_E_PROVIDER; }
	st = dh_cchan_add(conn, handle, DH_CK_GL, NULL, 0, NULL, NULL, gc, gl_client_free);
	if (st != DH_OK) {
		(void)gl_close_msg(conn, handle);
		return st;
	}
	*ctx = handle;
	return DH_OK;

fail:
	if (MACH_PORT_VALID(cmd_e)) dh_cregion_release(cmd_e);
	if (MACH_PORT_VALID(rep_e)) dh_cregion_release(rep_e);
	if (MACH_PORT_VALID(fb_e)) dh_cregion_release(fb_e);
	gl_client_free(gc);
	if (rb->handle) (void)gl_close_msg(conn, rb->handle);
	return st;
}

int32_t dh_gl_resize(uint32_t conn, uint32_t ctx, uint32_t width, uint32_t height)
{
	if (!width || !height || width > DH_GL_MAX_DIM || height > DH_GL_MAX_DIM) return DH_E_INVAL;
	dh_cchan *c = dh_cchan_enter(conn, ctx, DH_CK_GL);
	if (!c) return DH_E_HANDLE;
	gl_client *gc = dh_cchan_kind(c);
	pthread_mutex_lock(&gc->mu);

	dh_msg_gl_resize q = { { .msgh_id = DH_MSG_GL_RESIZE, .msgh_size = sizeof q },
	                       .handle = ctx, .width = width, .height = height };
	dh_reply_buf m;
	int32_t st = dh_call_ms(conn, &q.h, sizeof(dh_msg_gl_resize_reply), DH_GL_RESIZE_PORTS, &m, GL_CALL_TIMEOUT_MS);
	if (st == DH_OK) {
		const dh_gl_resize_reply_body *rb = dh_reply_body(&m, DH_GL_RESIZE_PORTS);
		mach_port_t fb_e = dh_reply_port(&m, 0);
		uint64_t new_addr = 0;
		if (!MACH_PORT_VALID(fb_e) || !rb->fb_bytes || !rb->width || !rb->height ||
		    rb->width > DH_GL_MAX_DIM || rb->height > DH_GL_MAX_DIM ||
		    (uint64_t)rb->width * rb->height * 4u > rb->fb_bytes) {
			st = DH_E_PROVIDER;
		} else {
			st = dh_cregion_map(fb_e, rb->fb_bytes, DH_MAP_READ, &new_addr);
			if (st == DH_OK) {
				dh_cregion_unmap(gc->fb_addr, gc->fb_bytes);
				gc->fb_addr = new_addr;
				gc->fb_bytes = rb->fb_bytes;
				gc->width = rb->width;
				gc->height = rb->height;
			}
		}
		if (MACH_PORT_VALID(fb_e)) dh_cregion_release(fb_e);
	}
	pthread_mutex_unlock(&gc->mu);
	int closing = dh_cchan_closing(c);
	dh_cchan_leave(c);
	return (st == DH_E_DISCONNECTED && closing) ? DH_E_HANDLE : st;
}

int32_t dh_gl_submit(uint32_t conn, uint32_t ctx, const void *cmds, uint32_t cmd_bytes,
                     void *reply, uint32_t reply_bytes, uint32_t *reply_len)
{
	if (reply_len) *reply_len = 0;
	if ((!cmds && cmd_bytes) || (!reply && reply_bytes) || (cmd_bytes & 3)) return DH_E_INVAL;
	dh_cchan *c = dh_cchan_enter(conn, ctx, DH_CK_GL);
	if (!c) return DH_E_HANDLE;
	gl_client *gc = dh_cchan_kind(c);
	pthread_mutex_lock(&gc->mu);
	int32_t st = DH_OK;
	if (cmd_bytes > gc->cmd_bytes || reply_bytes > gc->reply_bytes) {
		st = DH_E_TOO_BIG;
	} else {
		if (cmd_bytes) memcpy((void *)(uintptr_t)gc->cmd_addr, cmds, cmd_bytes);
		dh_msg_gl_submit q = { { .msgh_id = DH_MSG_GL_SUBMIT, .msgh_size = sizeof q },
		                       .handle = ctx, .cmd_bytes = cmd_bytes, .reply_cap = reply_bytes, .flags = 0 };
		dh_reply_buf m;
		st = dh_call_ms(conn, &q.h, sizeof(dh_msg_gl_submit_reply), 0, &m, GL_CALL_TIMEOUT_MS);
		if (st == DH_OK) {
			const uint32_t *rb = dh_reply_body(&m, 0);
			uint32_t got = rb[1];
			if (got > reply_bytes) {
				st = DH_E_PROVIDER;
			} else {
				if (got) memcpy(reply, (const void *)(uintptr_t)gc->reply_addr, got);
				if (reply_len) *reply_len = got;
			}
		}
	}
	pthread_mutex_unlock(&gc->mu);
	int closing = dh_cchan_closing(c);
	dh_cchan_leave(c);
	return (st == DH_E_DISCONNECTED && closing) ? DH_E_HANDLE : st;
}

int32_t dh_gl_swap(uint32_t conn, uint32_t ctx, void *pixels, uint32_t buf_bytes,
                   uint32_t *out_w, uint32_t *out_h)
{
	if (!pixels && buf_bytes) return DH_E_INVAL;
	dh_cchan *c = dh_cchan_enter(conn, ctx, DH_CK_GL);
	if (!c) return DH_E_HANDLE;
	gl_client *gc = dh_cchan_kind(c);
	pthread_mutex_lock(&gc->mu);

	uint64_t need = (uint64_t)gc->width * (uint64_t)gc->height * 4u;
	int32_t st = DH_OK;
	if (!pixels || buf_bytes < need || need > gc->fb_bytes) {
		if (out_w) *out_w = gc->width;
		if (out_h) *out_h = gc->height;
		st = DH_E_TOO_BIG;
	} else {
		dh_msg_gl_swap q = { { .msgh_id = DH_MSG_GL_SWAP, .msgh_size = sizeof q }, .handle = ctx };
		dh_reply_buf m;
		st = dh_call_ms(conn, &q.h, sizeof(dh_msg_gl_swap_reply), 0, &m, GL_CALL_TIMEOUT_MS);
		if (st == DH_OK) {
			const uint32_t *rb = dh_reply_body(&m, 0);
			uint32_t w = rb[1], h = rb[2];
			if (!w || !h || w > DH_GL_MAX_DIM || h > DH_GL_MAX_DIM) {
				st = DH_E_PROVIDER;
			} else {
				uint64_t got = (uint64_t)w * (uint64_t)h * 4u;
				if (out_w) *out_w = w;
				if (out_h) *out_h = h;
				if (got > buf_bytes || got > gc->fb_bytes) st = DH_E_TOO_BIG;
				else memcpy(pixels, (const void *)(uintptr_t)gc->fb_addr, (size_t)got);
			}
		}
	}
	pthread_mutex_unlock(&gc->mu);
	int closing = dh_cchan_closing(c);
	dh_cchan_leave(c);
	return (st == DH_E_DISCONNECTED && closing) ? DH_E_HANDLE : st;
}

int32_t dh_gl_destroy(uint32_t conn, uint32_t ctx)
{
	dh_cchan *c = dh_cchan_enter(conn, ctx, DH_CK_GL);
	if (!c) return DH_E_HANDLE;
	dh_cchan_leave(c);
	dh_cchan_remove(conn, ctx);
	return gl_close_msg(conn, ctx);
}
