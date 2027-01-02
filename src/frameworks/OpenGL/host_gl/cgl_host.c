/* SPDX-License-Identifier: GPL-3.0-only */
/* DARLING_HOST_GL CGL implementation and dh_gl command-stream transport. Zero EGL / _elfcalls dependencies. */
#include "dh_host_gl.h"
#include <CoreFoundation/CFNotificationCenter.h>
#include <limits.h>
#include <stdlib.h>
#include <string.h>

static pthread_mutex_t g_dh_lock = PTHREAD_MUTEX_INITIALIZER;
static uint32_t g_dh_conn;
static uint32_t g_dh_refs;
static __thread CGLContextObj g_tls_ctx;

CGLContextObj dh_gl_ctx_current(void) { return g_tls_ctx; }
void dh_gl_pack_u32(uint8_t *dst, uint32_t v) { memcpy(dst, &v, 4); }

void dh_gl_set_err(CGLContextObj ctx, GLenum err)
{
	if (ctx && ctx->local_error == GL_NO_ERROR) ctx->local_error = err;
}

static uint32_t acquire_dh_conn(void)
{
	pthread_mutex_lock(&g_dh_lock);
	if (g_dh_conn == 0) {
		uint32_t conn = 0, ver = 0, mode = 0;
		uint32_t flags = getenv("DH_OFFSCREEN") ? DH_OFFSCREEN : 0;
		if (dh_connect(DH_API_VERSION, flags, &conn, &ver, &mode) != DH_OK && flags == 0) {
			if (dh_connect(DH_API_VERSION, DH_OFFSCREEN, &conn, &ver, &mode) != DH_OK) {
				pthread_mutex_unlock(&g_dh_lock);
				return 0;
			}
		}
		g_dh_conn = conn;
	}
	g_dh_refs++;
	uint32_t out = g_dh_conn;
	pthread_mutex_unlock(&g_dh_lock);
	return out;
}

static void release_dh_conn(void)
{
	uint32_t drop = 0;
	pthread_mutex_lock(&g_dh_lock);
	if (g_dh_refs > 0 && --g_dh_refs == 0) {
		drop = g_dh_conn;
		g_dh_conn = 0;
	}
	pthread_mutex_unlock(&g_dh_lock);
	if (drop) (void)dh_disconnect(drop);
}

int dh_gl_pixel_bytes(GLenum fmt, GLenum type, uint32_t w, uint32_t h, uint32_t d, uint32_t align, uint64_t *out)
{
	uint32_t comp = 0, bpp = 0;
	switch (fmt) {
	case GL_RED: case GL_ALPHA: case GL_LUMINANCE: case GL_DEPTH_COMPONENT: comp = 1; break;
	case GL_RG: case GL_LUMINANCE_ALPHA: comp = 2; break;
	case GL_RGB: case GL_BGR: comp = 3; break;
	case GL_RGBA: case GL_BGRA: comp = 4; break;
	default: return 0;
	}
	switch (type) {
	case GL_UNSIGNED_SHORT_5_6_5: case GL_UNSIGNED_SHORT_4_4_4_4: case GL_UNSIGNED_SHORT_5_5_5_1: bpp = 2; break;
	case GL_UNSIGNED_INT_8_8_8_8: case GL_UNSIGNED_INT_8_8_8_8_REV: case GL_UNSIGNED_INT_24_8: bpp = 4; break;
	case GL_UNSIGNED_BYTE: bpp = comp; break;
	case GL_UNSIGNED_SHORT: case GL_HALF_FLOAT: bpp = comp * 2u; break;
	case GL_FLOAT: bpp = comp * 4u; break;
	default: return 0;
	}
	if (!align || (align & (align - 1u)) || align > 8u) return 0;
	uint64_t raw = (uint64_t)w * bpp;
	uint64_t row = (raw + (align - 1u)) & ~(uint64_t)(align - 1u);
	if (h && row > UINT64_MAX / h) return 0;
	uint64_t slice = row * h;
	if (d && slice > UINT64_MAX / d) return 0;
	*out = slice * d;
	return 1;
}

int dh_gl_cmd_flush(CGLContextObj ctx)
{
	if (!ctx || ctx->cmd_len == 0) return 0;
	int32_t st = dh_gl_submit(ctx->dh_conn, ctx->dh_ctx, ctx->cmd_buf, ctx->cmd_len, NULL, 0, NULL);
	ctx->cmd_len = 0;
	if (st != DH_OK) { dh_gl_set_err(ctx, GL_INVALID_OPERATION); return -1; }
	return 0;
}

int dh_gl_cmd_sync(CGLContextObj ctx, void *reply, uint32_t reply_cap, uint32_t *reply_len)
{
	if (!ctx) return -1;
	uint32_t got = 0;
	int32_t st = dh_gl_submit(ctx->dh_conn, ctx->dh_ctx, ctx->cmd_buf, ctx->cmd_len, reply, reply_cap, &got);
	ctx->cmd_len = 0;
	if (reply_len) *reply_len = got;
	if (st != DH_OK) { dh_gl_set_err(ctx, GL_INVALID_OPERATION); return -1; }
	return 0;
}

int dh_gl_cmd_append(CGLContextObj ctx, uint16_t op, const void *payload, uint32_t plen)
{
	if (!ctx) return -1;
	if (plen > DH_GL_CMD_DEFAULT - (uint32_t)sizeof(dh_gl_cmd_hdr) - 4u) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); return -1; }
	uint32_t pad = (plen + 3u) & ~3u;
	uint32_t total = (uint32_t)sizeof(dh_gl_cmd_hdr) + pad;
	if (total > ctx->cmd_cap - ctx->cmd_len) {
		if (dh_gl_cmd_flush(ctx) != 0) return -1;
		if (total > ctx->cmd_cap) {
			uint32_t ncap = ctx->cmd_cap ? ctx->cmd_cap : DH_GL_STAGE_INITIAL;
			while (ncap < total && ncap < DH_GL_CMD_DEFAULT)
				ncap = ncap > DH_GL_CMD_DEFAULT / 2u ? DH_GL_CMD_DEFAULT : ncap * 2u;
			if (ncap < total) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); return -1; }
			uint8_t *nb = realloc(ctx->cmd_buf, ncap);
			if (!nb) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); return -1; }
			ctx->cmd_buf = nb; ctx->cmd_cap = ncap;
		}
	}
	dh_gl_cmd_hdr hdr = { op, 0, total };
	memcpy(ctx->cmd_buf + ctx->cmd_len, &hdr, sizeof hdr);
	if (plen && payload) memcpy(ctx->cmd_buf + ctx->cmd_len + sizeof hdr, payload, plen);
	if (pad > plen) memset(ctx->cmd_buf + ctx->cmd_len + sizeof hdr + plen, 0, pad - plen);
	ctx->cmd_len += total;
	return 0;
}

static int pfa_has_value(CGLPixelFormatAttribute a)
{
	switch (a) {
	case kCGLPFAAuxBuffers: case kCGLPFAColorSize: case kCGLPFAAlphaSize: case kCGLPFADepthSize:
	case kCGLPFAStencilSize: case kCGLPFAAccumSize: case kCGLPFASampleBuffers: case kCGLPFASamples:
	case kCGLPFARendererID: case kCGLPFADisplayMask: case kCGLPFAOpenGLProfile: case kCGLPFAVirtualScreenCount:
		return 1;
	default: return 0;
	}
}

CGLError CGLChoosePixelFormat(const CGLPixelFormatAttribute *attrs, CGLPixelFormatObj *out, GLint *nscreens)
{
	if (!out) return kCGLBadAddress;
	struct _CGLPixelFormatObj *pf = calloc(1, sizeof *pf);
	if (!pf) return kCGLBadAlloc;
	atomic_init(&pf->refs, 1);
	pf->profile = DH_GL_PROFILE_LEGACY; pf->color_bits = 32; pf->alpha_bits = 8; pf->screens = 1;
	if (attrs) {
		for (size_t i = 0; attrs[i] != 0; i++) {
			CGLPixelFormatAttribute a = attrs[i];
			uint32_t v = 0;
			if (pfa_has_value(a)) { if (attrs[i + 1] == 0 && a != kCGLPFADepthSize && a != kCGLPFAStencilSize && a != kCGLPFAAlphaSize) return free(pf), kCGLBadAttribute; v = attrs[++i]; }
			switch (a) {
			case kCGLPFADoubleBuffer: pf->double_buf = 1; break;
			case kCGLPFAOffScreen: pf->offscreen = 1; break;
			case kCGLPFAColorSize: pf->color_bits = v ? v : 32; break;
			case kCGLPFAAlphaSize: pf->alpha_bits = v; break;
			case kCGLPFADepthSize: pf->depth_bits = v; break;
			case kCGLPFAStencilSize: pf->stencil_bits = v; break;
			case kCGLPFASamples: pf->samples = v; break;
			case kCGLPFAOpenGLProfile:
				if (v == kCGLOGLPVersion_3_2_Core) pf->profile = DH_GL_PROFILE_CORE32;
				else if (v == kCGLOGLPVersion_GL4_Core) pf->profile = DH_GL_PROFILE_CORE41;
				else if (v == kCGLOGLPVersion_Legacy) pf->profile = DH_GL_PROFILE_LEGACY;
				else { free(pf); return kCGLBadAttribute; }
				break;
			default: break;
			}
		}
	}
	*out = pf;
	if (nscreens) *nscreens = (GLint)pf->screens;
	return kCGLNoError;
}

CGLPixelFormatObj CGLRetainPixelFormat(CGLPixelFormatObj pf) { if (pf) atomic_fetch_add(&pf->refs, 1); return pf; }
void CGLReleasePixelFormat(CGLPixelFormatObj pf) { if (pf && atomic_fetch_sub(&pf->refs, 1) == 1) free(pf); }
CGLError CGLDestroyPixelFormat(CGLPixelFormatObj pf) { if (!pf) return kCGLBadPixelFormat; CGLReleasePixelFormat(pf); return kCGLNoError; }
GLuint CGLGetPixelFormatRetainCount(CGLPixelFormatObj pf) { return pf ? atomic_load(&pf->refs) : 0; }

CGLError CGLDescribePixelFormat(CGLPixelFormatObj pf, GLint screen, CGLPixelFormatAttribute attr, GLint *val)
{
	if (!pf || !val) return pf ? kCGLBadAddress : kCGLBadPixelFormat;
	if (screen != 0) return kCGLBadValue;
	switch (attr) {
	case kCGLPFADoubleBuffer: *val = (GLint)pf->double_buf; break;
	case kCGLPFAOffScreen: *val = (GLint)pf->offscreen; break;
	case kCGLPFAColorSize: *val = (GLint)pf->color_bits; break;
	case kCGLPFAAlphaSize: *val = (GLint)pf->alpha_bits; break;
	case kCGLPFADepthSize: *val = (GLint)pf->depth_bits; break;
	case kCGLPFAStencilSize: *val = (GLint)pf->stencil_bits; break;
	case kCGLPFASamples: *val = (GLint)pf->samples; break;
	case kCGLPFAAccelerated: *val = 1; break;
	case kCGLPFAWindow: *val = 1; break;
	case kCGLPFAVirtualScreenCount: *val = 1; break;
	case kCGLPFAOpenGLProfile:
		*val = pf->profile == DH_GL_PROFILE_CORE41 ? kCGLOGLPVersion_GL4_Core :
		       pf->profile == DH_GL_PROFILE_CORE32 ? kCGLOGLPVersion_3_2_Core : kCGLOGLPVersion_Legacy;
		break;
	default: *val = 0; break;
	}
	return kCGLNoError;
}

static int init_ctx_buffers(CGLContextObj ctx)
{
	ctx->cmd_buf = malloc(DH_GL_STAGE_INITIAL);
	ctx->reply_buf = malloc(65536u);
	if (!ctx->cmd_buf || !ctx->reply_buf) return -1;
	ctx->cmd_cap = DH_GL_STAGE_INITIAL; ctx->reply_cap = 65536u;
	return 0;
}

CGLError CGLCreateContext(CGLPixelFormatObj pf, CGLContextObj share, CGLContextObj *out)
{
	if (!pf || !out) return pf ? kCGLBadAddress : kCGLBadPixelFormat;
	CGLContextObj ctx = calloc(1, sizeof *ctx);
	if (!ctx) return kCGLBadAlloc;
	pthread_mutexattr_t ma;
	pthread_mutexattr_init(&ma); pthread_mutexattr_settype(&ma, PTHREAD_MUTEX_RECURSIVE);
	pthread_mutex_init(&ctx->lock, &ma); pthread_mutexattr_destroy(&ma);
	atomic_init(&ctx->refs, 1);
	ctx->pf = CGLRetainPixelFormat(pf);
	ctx->share = share ? CGLRetainContext(share) : NULL;
	ctx->profile = pf->profile; ctx->width = 256; ctx->height = 256;
	ctx->pack_align = 4; ctx->unpack_align = 4; ctx->swap_interval = 1; ctx->surface_opacity = 1;
	if (init_ctx_buffers(ctx) != 0) { CGLReleaseContext(ctx); return kCGLBadAlloc; }
	ctx->dh_conn = acquire_dh_conn();
	if (!ctx->dh_conn) { CGLReleaseContext(ctx); return kCGLBadConnection; }
	ctx->owns_dh_conn = 1;
	dh_gl_desc d = { ctx->width, ctx->height, ctx->profile, pf->color_bits, pf->depth_bits, pf->stencil_bits, pf->samples, share ? share->dh_ctx : 0, 0, 0 };
	if (dh_gl_create(ctx->dh_conn, &d, &ctx->dh_ctx) != DH_OK || !ctx->dh_ctx) { CGLReleaseContext(ctx); return kCGLBadContext; }
	*out = ctx;
	return kCGLNoError;
}

CGLContextObj CGLRetainContext(CGLContextObj ctx) { if (ctx) atomic_fetch_add(&ctx->refs, 1); return ctx; }
GLuint CGLGetContextRetainCount(CGLContextObj ctx) { return ctx ? atomic_load(&ctx->refs) : 0; }

void CGLReleaseContext(CGLContextObj ctx)
{
	if (!ctx || atomic_fetch_sub(&ctx->refs, 1) != 1) return;
	if (g_tls_ctx == ctx) g_tls_ctx = NULL;
	if (ctx->dh_ctx && ctx->dh_conn) (void)dh_gl_destroy(ctx->dh_conn, ctx->dh_ctx);
	if (ctx->owns_dh_conn) release_dh_conn();
	if (ctx->share) CGLReleaseContext(ctx->share);
	if (ctx->pf) CGLReleasePixelFormat(ctx->pf);
	free(ctx->cmd_buf); free(ctx->reply_buf); free(ctx->swap_buf);
	free(ctx->str_vendor); free(ctx->str_renderer); free(ctx->str_version); free(ctx->str_glsl); free(ctx->str_ext);
	pthread_mutex_destroy(&ctx->lock);
	free(ctx);
}

CGLError CGLDestroyContext(CGLContextObj ctx) { if (!ctx) return kCGLBadContext; CGLReleaseContext(ctx); return kCGLNoError; }
CGLError CGLLockContext(CGLContextObj ctx) { if (!ctx) return kCGLBadContext; pthread_mutex_lock(&ctx->lock); return kCGLNoError; }
CGLError CGLUnlockContext(CGLContextObj ctx) { if (!ctx) return kCGLBadContext; pthread_mutex_unlock(&ctx->lock); return kCGLNoError; }
CGLContextObj CGLGetCurrentContext(void) { return g_tls_ctx; }
CGLPixelFormatObj CGLGetPixelFormat(CGLContextObj ctx) { return ctx ? ctx->pf : NULL; }

CGLError CGLSetCurrentContext(CGLContextObj ctx)
{
	if (g_tls_ctx && g_tls_ctx != ctx) {
		pthread_mutex_lock(&g_tls_ctx->lock); (void)dh_gl_cmd_flush(g_tls_ctx); pthread_mutex_unlock(&g_tls_ctx->lock);
	}
	g_tls_ctx = ctx;
	return kCGLNoError;
}
