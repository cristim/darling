/* SPDX-License-Identifier: GPL-3.0-only */
/* Internal definitions shared by provider/gl/gl_ctl.m, gl_exec_core.m, and gl_exec_state.m. */
#ifndef DH_GL_INTERNAL_H
#define DH_GL_INTERNAL_H

#include <dispatch/dispatch.h>
#include <OpenGL/OpenGL.h>
#include <stdint.h>
#include "dh_channel.h"
#include "dh_gl_proto.h"
#include "dh_region.h"

typedef struct {
	const uint8_t *cmds;
	uint32_t cmd_bytes;
	uint8_t *reply;
	uint32_t reply_cap;
	uint32_t reply_len;
} dh_gl_batch;

typedef struct dh_gl_ctx {
	dh_chan *ch;
	uint32_t conn_id;
	uint32_t handle;
	uint32_t profile;
	uint32_t width, height;
	uint32_t color_bits, depth_bits, stencil_bits, samples;
	uint32_t cmd_bytes, reply_bytes, fb_bytes;
	uint64_t reserved_fb;
	int closing;
	uint32_t pending;

	dispatch_queue_t q;
	CGLContextObj cgl;
	GLuint fbo, color_rbo, depth_rbo;
	GLuint bound_draw_fbo, bound_read_fbo, bound_rbo;
	GLuint bound_array_buf, bound_elem_buf;
	uint32_t unpack_align, pack_align;

	dh_region cmd_region;
	dh_region reply_region;
	dh_region fb_region;
	uint8_t *cmd_scratch;
	uint8_t *reply_scratch;
	uint8_t *fb_scratch;
} dh_gl_ctx;

static inline int gl_read_bytes(const uint8_t *p, uint32_t end, uint32_t *off, void *dst, uint32_t n)
{
	if (n > end - *off) return 0;
	__builtin_memcpy(dst, p + *off, n);
	*off += n;
	return 1;
}

static inline int gl_read_u32(const uint8_t *p, uint32_t end, uint32_t *off, uint32_t *out)
{
	return gl_read_bytes(p, end, off, out, 4);
}

static inline int gl_read_i32(const uint8_t *p, uint32_t end, uint32_t *off, int32_t *out)
{
	return gl_read_bytes(p, end, off, out, 4);
}

static inline int gl_read_f32(const uint8_t *p, uint32_t end, uint32_t *off, float *out)
{
	return gl_read_bytes(p, end, off, out, 4);
}

static inline int gl_read_f64(const uint8_t *p, uint32_t end, uint32_t *off, double *out)
{
	return gl_read_bytes(p, end, off, out, 8);
}

static inline int gl_write_bytes(dh_gl_batch *b, const void *src, uint32_t n)
{
	if (n > b->reply_cap - b->reply_len) return 0;
	if (n) __builtin_memcpy(b->reply + b->reply_len, src, n);
	b->reply_len += n;
	return 1;
}

static inline int gl_write_u32(dh_gl_batch *b, uint32_t v) { return gl_write_bytes(b, &v, 4); }
static inline int gl_write_i32(dh_gl_batch *b, int32_t v) { return gl_write_bytes(b, &v, 4); }

/* Executed only on ctx->q. */
int32_t dh_gl_host_init(dh_gl_ctx *ctx, CGLContextObj share);
int32_t dh_gl_host_resize(dh_gl_ctx *ctx, uint32_t w, uint32_t h);
int32_t dh_gl_host_swap(dh_gl_ctx *ctx, uint8_t *out_topdown_bgra);
void dh_gl_host_destroy(dh_gl_ctx *ctx);

int32_t dh_gl_exec_batch(dh_gl_ctx *ctx, dh_gl_batch *b);
int32_t dh_gl_exec_state_op(dh_gl_ctx *ctx, uint16_t op, const uint8_t *pkt, uint32_t end, uint32_t *off);
int32_t dh_gl_exec_core_op(dh_gl_ctx *ctx, uint16_t op, const uint8_t *pkt, uint32_t end, uint32_t *off, dh_gl_batch *b);

#endif
