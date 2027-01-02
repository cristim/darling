/* SPDX-License-Identifier: GPL-3.0-only */
/* Internal definitions and CGSSurfaceMacOS bridge for DARLING_HOST_GL (OpenGL.framework over dh_gl_*). */
#ifndef DH_HOST_GL_H
#define DH_HOST_GL_H

#define GL_GLEXT_PROTOTYPES 1
#include <OpenGL/gl.h>
#include <OpenGL/glext.h>
#include <OpenGL/OpenGL.h>
#include <OpenGL/CGLInternal.h>
#include <pthread.h>
#include <stdatomic.h>
#include <stdint.h>
#include "darlinghost.h"
#include "dh_gl_proto.h"

#ifdef __cplusplus
extern "C" {
#endif

#define CGS_MACOS_SURFACE_MAGIC 0x44484753u /* "DHGS" */
#define CGS_MACOS_SURFACE_VERSION 1u
#define DH_GL_STAGE_INITIAL (256u * 1024u)
#define DH_GL_CLIENT_CMD_MAX (8u * 1024u * 1024u)
#define DH_GL_UPLOAD_CHUNK (4u * 1024u * 1024u)
#define DH_GL_MAX_GEN_IDS 1024u

/* Matches CoreGraphics/include/CoreGraphics/CGSMacOSSurface.h (Row 22b). */
typedef struct cgs_macos_surface {
	uint32_t magic;
	uint32_t version;
	uint32_t width_px;
	uint32_t height_px;
	uint32_t scale_pct;
	uint32_t opaque;
	uint32_t visible;
	uint32_t generation;
	int (*present)(void *ctx, const void *bgra_pixels,
	               uint32_t width, uint32_t height,
	               uint32_t bytes_per_row, uint32_t opaque);
	void *ctx;
} cgs_macos_surface;
DH_STATIC_ASSERT(offsetof(cgs_macos_surface, present) == 32, cgs_surface_hdr_32b);

CGL_EXPORT CGLWindowRef CGLGetWindowForMacOSSurface(CGLContextObj ctx, cgs_macos_surface *surf);
CGL_EXPORT int CGLCopyWindowLastSwapBGRA(CGLWindowRef win, void *dst, uint32_t dst_bytes,
                                         uint32_t *out_w, uint32_t *out_h, uint32_t *out_opaque);

struct _CGLPixelFormatObj {
	_Atomic uint32_t refs;
	uint32_t profile;
	uint32_t color_bits;
	uint32_t alpha_bits;
	uint32_t depth_bits;
	uint32_t stencil_bits;
	uint32_t samples;
	uint32_t double_buf;
	uint32_t offscreen;
	uint32_t screens;
};

struct dh_cgl_window {
	_Atomic uint32_t refs;
	int destroyed;
	void *native_window;
	cgs_macos_surface *surface;
	uint32_t alpha;
	uint32_t width, height;
	uint32_t last_gen;
	pthread_mutex_t lock;
	uint8_t *last_bgra;
	uint32_t last_w, last_h, last_cap, last_opaque;
};

struct _CGLContextObject {
	_Atomic uint32_t refs;
	pthread_mutex_t lock;
	CGLPixelFormatObj pf;
	CGLContextObj share;
	uint64_t share_group;
	int owns_dh_conn;
	uint32_t dh_conn;
	uint32_t dh_ctx;
	uint32_t width, height;
	uint32_t profile;
	uint32_t pack_align, unpack_align;
	GLint swap_interval;
	GLint surface_opacity;
	GLenum local_error;

	uint8_t *cmd_buf;
	uint32_t cmd_len, cmd_cap, cmd_max;
	uint8_t *swap_buf;
	uint32_t swap_cap;

	char *str_vendor, *str_renderer, *str_version, *str_glsl, *str_ext;
	void *offscreen_base;
	uint32_t offscreen_w, offscreen_h;
	int32_t offscreen_rowbytes;

	struct dh_cgl_window *window;
	CGSConnectionID cid;
	CGSWindowID wid;
	CGSSurfaceID sid;
};

CGLContextObj dh_gl_ctx_current(void);
void dh_gl_set_err(CGLContextObj ctx, GLenum err);
int dh_gl_cmd_append(CGLContextObj ctx, uint16_t op, const void *payload, uint32_t plen);
int dh_gl_cmd_flush(CGLContextObj ctx);
int dh_gl_cmd_sync(CGLContextObj ctx, void *reply, uint32_t reply_cap, uint32_t *reply_len);
int dh_gl_pixel_bytes(GLenum fmt, GLenum type, uint32_t w, uint32_t h, uint32_t d, uint32_t align, uint64_t *out);
int dh_gl_pixel_row_info(GLenum fmt, GLenum type, uint32_t w, uint32_t align, uint64_t *raw_out, uint64_t *stride_out);
void dh_gl_pack_u32(uint8_t *dst, uint32_t v);
void dh_gl_resize_if_needed(CGLContextObj ctx, uint32_t w, uint32_t h);
struct dh_cgl_window *dh_cgl_window_retain(struct dh_cgl_window *w);
void dh_cgl_window_release(struct dh_cgl_window *w);

/* Implemented in gl_api_state.c for CGLFlushDrawable/glFinish reuse if needed. */
static inline int dh_gl_append_u32(CGLContextObj ctx, uint16_t op, uint32_t a) { return dh_gl_cmd_append(ctx, op, &a, 4); }
static inline int dh_gl_append_u32x2(CGLContextObj ctx, uint16_t op, uint32_t a, uint32_t b)
{
	uint32_t v[2] = { a, b };
	return dh_gl_cmd_append(ctx, op, v, 8);
}

#ifdef __cplusplus
}
#endif
#endif
