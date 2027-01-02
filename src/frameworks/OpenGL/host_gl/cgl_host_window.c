/* SPDX-License-Identifier: GPL-3.0-only */
/* DARLING_HOST_GL CGL window/surface bridge, parameters, offscreen, and misc CGL entry points. */
#include "dh_host_gl.h"
#include <CoreFoundation/CFNotificationCenter.h>
#include <limits.h>
#include <stdlib.h>
#include <string.h>

void dh_gl_resize_if_needed(CGLContextObj ctx, uint32_t w, uint32_t h)
{
	if (!w || !h || w > DH_GL_MAX_DIM || h > DH_GL_MAX_DIM || (w == ctx->width && h == ctx->height)) return;
	(void)dh_gl_cmd_flush(ctx);
	if (dh_gl_resize(ctx->dh_conn, ctx->dh_ctx, w, h) == DH_OK) { ctx->width = w; ctx->height = h; }
}

CGLError CGLUpdateContext(CGLContextObj ctx)
{
	if (!ctx) return kCGLBadContext;
	pthread_mutex_lock(&ctx->lock);
	if (ctx->window && ctx->window->surface)
		dh_gl_resize_if_needed(ctx, ctx->window->surface->width, ctx->window->surface->height);
	pthread_mutex_unlock(&ctx->lock);
	return kCGLNoError;
}

CGLError CGLFlushDrawable(CGLContextObj ctx)
{
	if (!ctx) return kCGLBadContext;
	pthread_mutex_lock(&ctx->lock);
	if (ctx->window && ctx->window->surface)
		dh_gl_resize_if_needed(ctx, ctx->window->surface->width, ctx->window->surface->height);
	(void)dh_gl_cmd_flush(ctx);
	if ((uint64_t)ctx->width * ctx->height > UINT32_MAX / 4u) { pthread_mutex_unlock(&ctx->lock); return kCGLBadAlloc; }
	uint32_t need = ctx->width * ctx->height * 4u, ow = 0, oh = 0;
	if (ctx->swap_cap < need) {
		uint8_t *nb = realloc(ctx->swap_buf, need);
		if (!nb) { pthread_mutex_unlock(&ctx->lock); return kCGLBadAlloc; }
		ctx->swap_buf = nb; ctx->swap_cap = need;
	}
	int32_t st = dh_gl_swap(ctx->dh_conn, ctx->dh_ctx, ctx->swap_buf, ctx->swap_cap, &ow, &oh);
	if (st == DH_E_TOO_BIG && ow && oh && (uint64_t)ow * oh <= UINT32_MAX / 4u) {
		need = ow * oh * 4u;
		uint8_t *nb = realloc(ctx->swap_buf, need);
		if (nb) {
			ctx->swap_buf = nb; ctx->swap_cap = need;
			st = dh_gl_swap(ctx->dh_conn, ctx->dh_ctx, ctx->swap_buf, ctx->swap_cap, &ow, &oh);
		}
	}
	if (st != DH_OK) { pthread_mutex_unlock(&ctx->lock); return kCGLBadDrawable; }
	if (ctx->offscreen_base && ctx->offscreen_w == ow && ctx->offscreen_h == oh && ctx->offscreen_rowbytes >= (int32_t)(ow * 4u)) {
		for (uint32_t y = 0; y < oh; y++)
			memcpy((uint8_t *)ctx->offscreen_base + (size_t)y * (size_t)ctx->offscreen_rowbytes,
			       ctx->swap_buf + (size_t)y * ow * 4u, (size_t)ow * 4u);
	}
	struct dh_cgl_window *w = ctx->window;
	uint32_t opaq = ctx->surface_opacity != 0 ? 1u : 0u;
	void *notify_obj = w ? w->native_window : NULL;
	dh_cgl_surface *surf = w ? w->surface : NULL;
	if (w) {
		uint32_t bytes = ow * oh * 4u;
		pthread_mutex_lock(&w->lock);
		if (w->last_cap < bytes) {
			uint8_t *nb = realloc(w->last_bgra, bytes);
			if (nb) { w->last_bgra = nb; w->last_cap = bytes; }
		}
		if (w->last_bgra && w->last_cap >= bytes) {
			memcpy(w->last_bgra, ctx->swap_buf, bytes);
			w->last_w = ow; w->last_h = oh; w->last_opaque = opaq;
		}
		pthread_mutex_unlock(&w->lock);
	}
	if (surf) {
		if (surf->present) surf->present(surf, ctx->swap_buf, ow, oh, ow * 4u, opaq);
		else if (surf->dh_win) {
			uint32_t pconn = surf->dh_conn ? surf->dh_conn : ctx->dh_conn;
			dh_present_desc pd = { ow, oh, ow, 100, 0 };
			(void)dh_present(pconn, surf->dh_win, &pd, ctx->swap_buf, ow * oh * 4u, NULL, 0);
		}
	}
	pthread_mutex_unlock(&ctx->lock);
	if (notify_obj)
		CFNotificationCenterPostNotification(CFNotificationCenterGetLocalCenter(), kCGLWindowDidSwapNotification, notify_obj, NULL, true);
	return kCGLNoError;
}

CGLError CGLSetParameter(CGLContextObj ctx, CGLContextParameter p, const GLint *v)
{
	if (!ctx || !v) return ctx ? kCGLBadAddress : kCGLBadContext;
	if (p == kCGLCPSwapInterval) { ctx->swap_interval = *v; return kCGLNoError; }
	if (p == kCGLCPSurfaceOpacity) { ctx->surface_opacity = *v ? 1 : 0; return kCGLNoError; }
	return kCGLBadProperty;
}
CGLError CGLGetParameter(CGLContextObj ctx, CGLContextParameter p, GLint *v)
{
	if (!ctx || !v) return ctx ? kCGLBadAddress : kCGLBadContext;
	if (p == kCGLCPSwapInterval) { *v = ctx->swap_interval; return kCGLNoError; }
	if (p == kCGLCPSurfaceOpacity) { *v = ctx->surface_opacity; return kCGLNoError; }
	return kCGLBadProperty;
}
CGLError CGLSetOffScreen(CGLContextObj ctx, GLsizei w, GLsizei h, GLint rowbytes, void *base)
{
	if (!ctx || !base || w <= 0 || h <= 0 || rowbytes < w * 4) return kCGLBadOffScreen;
	pthread_mutex_lock(&ctx->lock);
	dh_gl_resize_if_needed(ctx, (uint32_t)w, (uint32_t)h);
	ctx->offscreen_base = base; ctx->offscreen_w = (uint32_t)w; ctx->offscreen_h = (uint32_t)h; ctx->offscreen_rowbytes = rowbytes;
	pthread_mutex_unlock(&ctx->lock);
	return kCGLNoError;
}
CGLError CGLGetOffScreen(CGLContextObj ctx, GLsizei *w, GLsizei *h, GLint *rb, void **base)
{
	if (!ctx) return kCGLBadContext;
	if (w) *w = (GLsizei)ctx->offscreen_w; if (h) *h = (GLsizei)ctx->offscreen_h;
	if (rb) *rb = ctx->offscreen_rowbytes; if (base) *base = ctx->offscreen_base;
	return kCGLNoError;
}
void CGLGetVersion(GLint *maj, GLint *min) { if (maj) *maj = 1; if (min) *min = 3; }
const char *CGLErrorString(CGLError e) { return e == kCGLNoError ? "no error" : "CGL error"; }
CGLError CGLEnable(CGLContextObj c, CGLContextEnable p) { (void)p; return c ? kCGLNoError : kCGLBadContext; }
CGLError CGLDisable(CGLContextObj c, CGLContextEnable p) { (void)p; return c ? kCGLNoError : kCGLBadContext; }
CGLError CGLIsEnabled(CGLContextObj c, CGLContextEnable p, GLint *en) { (void)p; if (!c || !en) return c ? kCGLBadAddress : kCGLBadContext; *en = 0; return kCGLNoError; }
CGLError CGLSetOption(CGLGlobalOption p, GLint v) { (void)p; (void)v; return kCGLNoError; }
CGLError CGLGetOption(CGLGlobalOption p, GLint *v) { (void)p; if (!v) return kCGLBadAddress; *v = 0; return kCGLNoError; }
CGLError CGLClearDrawable(CGLContextObj ctx) { if (!ctx) return kCGLBadContext; pthread_mutex_lock(&ctx->lock); ctx->window = NULL; ctx->offscreen_base = NULL; pthread_mutex_unlock(&ctx->lock); return kCGLNoError; }
CGLError CGLGetVirtualScreen(CGLContextObj c, GLint *s) { if (!c || !s) return kCGLBadAddress; *s = 0; return kCGLNoError; }
CGLError CGLSetVirtualScreen(CGLContextObj c, GLint s) { return c && s == 0 ? kCGLNoError : kCGLBadValue; }
CGLError CGLSetFullScreen(CGLContextObj c) { (void)c; return kCGLBadFullScreen; }
CGLError CGLSetFullScreenOnDisplay(CGLContextObj c, GLuint m) { (void)c; (void)m; return kCGLBadFullScreen; }
CGLError _CGLSetFullScreenOnDisplay(CGLContextObj c, GLuint m) { return CGLSetFullScreenOnDisplay(c, m); }
CGLError _CGLSetViewport(CGLContextObj c, GLsizei w, GLsizei h) { if (!c) return kCGLBadContext; pthread_mutex_lock(&c->lock); dh_gl_resize_if_needed(c, (uint32_t)w, (uint32_t)h); pthread_mutex_unlock(&c->lock); return kCGLNoError; }
CGLError CGLSetDrawableRefreshRate(CGLContextObj c, uint32_t mhz) { (void)mhz; return c ? kCGLNoError : kCGLBadContext; }
CGLError CGLRegisterNativeDisplay(void *d) { (void)d; return kCGLNoError; }
CGLError CGLRegisterNativeDisplayForPlatform(void *d, unsigned int p) { (void)d; (void)p; return kCGLNoError; }
CGLError CGLSetSurface(CGLContextObj c, CGSConnectionID cid, CGSWindowID wid, CGSSurfaceID sid) { if (!c) return kCGLBadContext; c->cid = cid; c->wid = wid; c->sid = sid; return kCGLNoError; }
CGLError CGLGetSurface(CGLContextObj c, CGSConnectionID *cid, CGSWindowID *wid, CGSSurfaceID *sid) { if (!c) return kCGLBadContext; if (cid) *cid = c->cid; if (wid) *wid = c->wid; if (sid) *sid = c->sid; return kCGLNoError; }
int CGLAreContextsShared(CGLContextObj a, CGLContextObj b) { return a && b && (a == b || a->share == b || b->share == a || (a->share && a->share == b->share)); }
CGLError CGLCopyContext(CGLContextObj s, CGLContextObj d, GLbitfield m) { (void)m; return (s && d) ? kCGLBadState : kCGLBadContext; }

CGLWindowRef CGLGetWindow(void *nw) { return CGLGetWindowForContext(NULL, nw); }
CGLWindowRef CGLGetWindowWithAlpha(void *nw, unsigned long vid) { (void)vid; return CGLGetWindowForContext(NULL, nw); }
CGLWindowRef CGLGetWindowForContext(CGLContextObj ctx, void *nw)
{
	(void)ctx;
	struct dh_cgl_window *w = calloc(1, sizeof *w);
	if (!w) return NULL;
	pthread_mutex_init(&w->lock, NULL); w->native_window = nw;
	if (nw && ((dh_cgl_surface *)nw)->magic == DH_CGL_SURFACE_MAGIC) {
		w->surface = (dh_cgl_surface *)nw; w->width = w->surface->width; w->height = w->surface->height;
	}
	return (CGLWindowRef)w;
}
void CGLDestroyWindow(CGLWindowRef wr)
{
	struct dh_cgl_window *w = (struct dh_cgl_window *)wr;
	if (!w) return;
	free(w->last_bgra); pthread_mutex_destroy(&w->lock); free(w);
}
CGLError CGLCreateContextForWindow(CGLWindowRef wr, CGLContextObj *out)
{
	(void)wr;
	CGLPixelFormatAttribute a[] = { kCGLPFADoubleBuffer, 0 };
	CGLPixelFormatObj pf = NULL;
	CGLError e = CGLChoosePixelFormat(a, &pf, NULL);
	if (e != kCGLNoError) return e;
	e = CGLCreateContext(pf, NULL, out);
	CGLReleasePixelFormat(pf);
	return e;
}
CGLError CGLContextMakeCurrentAndAttachToWindow(CGLContextObj ctx, CGLWindowRef wr)
{
	if (!ctx || !wr) return ctx ? kCGLBadWindow : kCGLBadContext;
	struct dh_cgl_window *w = (struct dh_cgl_window *)wr;
	pthread_mutex_lock(&ctx->lock); ctx->window = w;
	if (w->surface) dh_gl_resize_if_needed(ctx, w->surface->width, w->surface->height);
	pthread_mutex_unlock(&ctx->lock);
	return CGLSetCurrentContext(ctx);
}
int CGLCopyWindowLastSwapBGRA(CGLWindowRef wr, void *dst, uint32_t dst_bytes, uint32_t *out_w, uint32_t *out_h, uint32_t *out_opaque)
{
	struct dh_cgl_window *w = (struct dh_cgl_window *)wr;
	if (!w) return DH_E_INVAL;
	pthread_mutex_lock(&w->lock);
	uint32_t bytes = w->last_w * w->last_h * 4u;
	if (out_w) *out_w = w->last_w; if (out_h) *out_h = w->last_h; if (out_opaque) *out_opaque = w->last_opaque;
	if (!w->last_bgra || bytes == 0) { pthread_mutex_unlock(&w->lock); return DH_E_TIMEOUT; }
	if (!dst || dst_bytes < bytes) { pthread_mutex_unlock(&w->lock); return DH_E_TOO_BIG; }
	memcpy(dst, w->last_bgra, bytes);
	pthread_mutex_unlock(&w->lock);
	return DH_OK;
}
