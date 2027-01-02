/* SPDX-License-Identifier: GPL-3.0-only */
/* E2E test for DARLING_HOST_GL: drives standard CGL + OpenGL APIs (no direct dh_gl_* calls) against dh-provider. */
#define GL_GLEXT_PROTOTYPES 1
#include <CoreFoundation/CFNotificationCenter.h>
#include <OpenGL/gl.h>
#include <OpenGL/glext.h>
#include <OpenGL/OpenGL.h>
#include <OpenGL/CGLInternal.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "darlinghost.h"
#include "darlinghost_host.h"
#include "dh_host_gl.h"

#define DIE(fmt, ...) do { fprintf(stderr, "gl_cgl_test: " fmt "\n", ##__VA_ARGS__); exit(1); } while (0)
#define CHECK(c, fmt, ...) do { if (!(c)) DIE(fmt, ##__VA_ARGS__); } while (0)

static uint64_t fnv1a64(const uint8_t *p, size_t n)
{
	uint64_t h = 14695981039346656037ULL;
	for (size_t i = 0; i < n; i++) { h ^= p[i]; h *= 1099511628211ULL; }
	return h;
}

static uint8_t *load_file(const char *path, size_t want)
{
	FILE *f = fopen(path, "rb");
	CHECK(f != NULL, "open %s", path);
	uint8_t *p = malloc(want);
	CHECK(p && fread(p, 1, want, f) == want, "read %s", path);
	fclose(f);
	return p;
}

typedef struct {
	uint32_t dh_conn;
	uint32_t dh_win;
	uint32_t calls;
	uint32_t w, h, opaque;
	uint8_t *last;
} test_surf_ctx;

static int g_swap_notified;

static void on_swap_note(CFNotificationCenterRef c, void *obs, CFNotificationName name, const void *obj, CFDictionaryRef info)
{
	(void)c; (void)obs; (void)name; (void)obj; (void)info;
	g_swap_notified++;
}

static int on_surface_present(void *vctx, const void *bgra, uint32_t w, uint32_t h, uint32_t bpr, uint32_t opaque)
{
	test_surf_ctx *sc = (test_surf_ctx *)vctx;
	sc->calls++; sc->w = w; sc->h = h; sc->opaque = opaque;
	sc->last = realloc(sc->last, (size_t)w * h * 4u);
	CHECK(sc->last != NULL && bpr == w * 4u, "surface present stride/alloc");
	memcpy(sc->last, bgra, (size_t)w * h * 4u);
	if (sc->dh_win) {
		dh_present_desc pd = { w, h, w, 100, DH_PRESENT_NOTIFY };
		CHECK(dh_present(sc->dh_conn, sc->dh_win, &pd, bgra, w * h * 4u, NULL, 0) == DH_OK, "dh_present");
	}
	return 1;
}

static void test_legacy_cube(const char *ref_path)
{
	CGLPixelFormatAttribute attrs[] = {
		kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)kCGLOGLPVersion_Legacy,
		kCGLPFAColorSize, 32, kCGLPFADepthSize, 24, kCGLPFADoubleBuffer, 0
	};
	CGLPixelFormatObj pf = NULL; CGLContextObj ctx = NULL; GLint nscr = 0;
	CHECK(CGLChoosePixelFormat(attrs, &pf, &nscr) == kCGLNoError && nscr == 1, "legacy pf");
	CHECK(CGLCreateContext(pf, NULL, &ctx) == kCGLNoError && ctx != NULL, "legacy ctx");
	test_surf_ctx sc = { 0 };
	cgs_macos_surface surf = { CGS_MACOS_SURFACE_MAGIC, CGS_MACOS_SURFACE_VERSION, 256, 256, 100, 1, 1, 1, on_surface_present, &sc };
	CGLWindowRef win = CGLGetWindowForMacOSSurface(ctx, &surf);
	CHECK(win != NULL, "legacy win");
	g_swap_notified = 0;
	CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), &surf, on_swap_note,
	                                kCGLWindowDidSwapNotification, &surf, CFNotificationSuspensionBehaviorDeliverImmediately);
	CHECK(CGLContextMakeCurrentAndAttachToWindow(ctx, win) == kCGLNoError, "legacy attach");

	glViewport(0, 0, 256, 256);
	glClearColor(0.1f, 0.12f, 0.18f, 1.0f);
	glEnable(GL_DEPTH_TEST);
	glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
	glMatrixMode(GL_PROJECTION); glLoadIdentity(); glFrustum(-1, 1, -1, 1, 2, 10);
	glMatrixMode(GL_MODELVIEW); glLoadIdentity(); glTranslatef(0, 0, -4.0f);
	glRotatef(25.0f, 1.0f, 0.0f, 0.0f); glRotatef(35.0f, 0.0f, 1.0f, 0.0f);
	glBegin(GL_QUADS);
	glColor4f(1,0,0,1); glVertex3f(-1,-1,1); glVertex3f(1,-1,1); glVertex3f(1,1,1); glVertex3f(-1,1,1);
	glColor4f(0,1,0,1); glVertex3f(1,-1,-1); glVertex3f(-1,-1,-1); glVertex3f(-1,1,-1); glVertex3f(1,1,-1);
	glColor4f(0,0,1,1); glVertex3f(-1,-1,-1); glVertex3f(-1,-1,1); glVertex3f(-1,1,1); glVertex3f(-1,1,-1);
	glColor4f(1,1,0,1); glVertex3f(1,-1,1); glVertex3f(1,-1,-1); glVertex3f(1,1,-1); glVertex3f(1,1,1);
	glColor4f(0,1,1,1); glVertex3f(-1,1,1); glVertex3f(1,1,1); glVertex3f(1,1,-1); glVertex3f(-1,1,-1);
	glColor4f(1,0,1,1); glVertex3f(-1,-1,-1); glVertex3f(1,-1,-1); glVertex3f(1,-1,1); glVertex3f(-1,-1,1);
	glEnd();
	glFinish();
	CHECK(glGetError() == GL_NO_ERROR, "legacy gl error");
	CHECK(CGLFlushDrawable(ctx) == kCGLNoError, "legacy flush");
	CHECK(g_swap_notified == 1 && sc.calls == 1 && sc.w == 256 && sc.h == 256 && sc.opaque == 1, "legacy swap callbacks");

	uint8_t *ref = load_file(ref_path, 256 * 256 * 4);
	uint8_t *pulled = malloc(256 * 256 * 4);
	uint32_t pw = 0, ph = 0, po = 0;
	CHECK(CGLCopyWindowLastSwapBGRA(win, pulled, 256 * 256 * 4, &pw, &ph, &po) == DH_OK && pw == 256 && ph == 256 && po == 1, "copy last swap");
	CHECK(memcmp(sc.last, ref, 256 * 256 * 4) == 0 && memcmp(pulled, ref, 256 * 256 * 4) == 0, "legacy 2.1 BGRA mismatch");
	printf("gl_cgl_test: legacy-2.1-cube exact 256x256 OK fnv=%016llx\n", (unsigned long long)fnv1a64(pulled, 256 * 256 * 4));

	uint8_t *off = calloc(1, 256 * 256 * 4);
	GLsizei ow = 0, oh = 0; GLint orb = 0; void *ob = NULL;
	CHECK(CGLSetOffScreen(ctx, DH_GL_MAX_DIM + 1, 64, (DH_GL_MAX_DIM + 1) * 4, off) == kCGLBadOffScreen, "offscreen > max");
	CHECK(CGLSetOffScreen(ctx, 256, 256, 256 * 4, off) == kCGLNoError, "set offscreen");
	CHECK(CGLGetOffScreen(ctx, &ow, &oh, &orb, &ob) == kCGLNoError && ow == 256 && oh == 256 && ob == off, "get offscreen");
	CHECK(CGLFlushDrawable(ctx) == kCGLNoError && memcmp(off, ref, 256 * 256 * 4) == 0, "offscreen flush mismatch");

	/* Regression (MUST #4): CGLDestroyWindow while attached must not UAF on update/flush */
	CFNotificationCenterRemoveObserver(CFNotificationCenterGetLocalCenter(), &surf, kCGLWindowDidSwapNotification, &surf);
	CGLDestroyWindow(win);
	CHECK(CGLUpdateContext(ctx) == kCGLNoError, "update after destroy window");
	CHECK(CGLFlushDrawable(ctx) == kCGLNoError, "flush after destroy window");
	CGLClearDrawable(ctx); CGLSetCurrentContext(NULL); CGLDestroyContext(ctx); CGLReleasePixelFormat(pf);
	free(sc.last); free(ref); free(pulled); free(off);
}

static void test_core_rtt_and_window(const char *ref_path)
{
	uint32_t wconn = 0, ver = 0, mode = 0, dwin = 0;
	CHECK(dh_connect(DH_API_VERSION, DH_OFFSCREEN, &wconn, &ver, &mode) == DH_OK, "win dh_connect");
	dh_window_desc wd = { 0, 0, 320, 240, 320, 240, DH_STYLE_TITLED, 100, DH_PIX_BGRA_LE, DH_ALPHA_PREMUL };
	CHECK(dh_window_create(wconn, &wd, &dwin) == DH_OK, "dh_window_create");

	CGLPixelFormatAttribute attrs[] = {
		kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)kCGLOGLPVersion_3_2_Core,
		kCGLPFAColorSize, 0, kCGLPFASamples, 0, kCGLPFADepthSize, 32, kCGLPFADoubleBuffer, 0
	};
	CGLPixelFormatObj pf = NULL; CGLContextObj ctx = NULL;
	CHECK(CGLChoosePixelFormat(attrs, &pf, NULL) == kCGLNoError, "core pf 0/32");
	CHECK(CGLCreateContext(pf, NULL, &ctx) == kCGLNoError, "core ctx");
	GLint zero = 0;
	CHECK(CGLSetParameter(ctx, kCGLCPSurfaceOpacity, &zero) == kCGLNoError, "set opacity 0");
	test_surf_ctx sc = { wconn, dwin, 0, 0, 0, 0, NULL };
	cgs_macos_surface surf = { CGS_MACOS_SURFACE_MAGIC, CGS_MACOS_SURFACE_VERSION, 256, 256, 100, 0, 1, 1, on_surface_present, &sc };
	CGLWindowRef win = CGLGetWindowForContext(ctx, &surf);
	g_swap_notified = 0;
	CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), &surf, on_swap_note,
	                                kCGLWindowDidSwapNotification, &surf, CFNotificationSuspensionBehaviorDeliverImmediately);
	CHECK(CGLContextMakeCurrentAndAttachToWindow(ctx, win) == kCGLNoError, "core attach");
	__atomic_store_n(&surf.width_px, 320, __ATOMIC_RELEASE);
	__atomic_store_n(&surf.height_px, 240, __ATOMIC_RELEASE);
	__atomic_store_n(&surf.generation, 2, __ATOMIC_RELEASE);
	CHECK(CGLUpdateContext(ctx) == kCGLNoError, "core resize via generation bump");

	const char *vparts[] = { "#version 150\nin vec3 aPos; ", "in vec2 aUV; out vec2 vUV; uniform mat4 uMVP;\n", "void main(){ vUV = aUV; gl_Position = uMVP * vec4(aPos, 1.0); }\n" };
	const GLint vlens[] = { -1, 45, -1 };
	const char *fsrc = "#version 150\nin vec2 vUV; out vec4 oCol; uniform sampler2D uTex;\nvoid main(){ oCol = texture(uTex, vUV); }\n";
	GLint max_tex = 0, vp[4] = { 0 }, def_fb = 99;
	glGetIntegerv(GL_MAX_TEXTURE_SIZE, &max_tex); CHECK(max_tex >= 1024, "GL_MAX_TEXTURE_SIZE");
	glGetIntegerv(GL_FRAMEBUFFER_BINDING, &def_fb); CHECK(def_fb == 0, "default FBO reports 0");
	GLuint vs = glCreateShader(GL_VERTEX_SHADER), fs = glCreateShader(GL_FRAGMENT_SHADER), prog = glCreateProgram();
	glShaderSource(vs, 3, vparts, vlens); glCompileShader(vs);
	glShaderSource(fs, 1, &fsrc, NULL); glCompileShader(fs);
	glAttachShader(prog, vs); glAttachShader(prog, fs);
	glBindAttribLocation(prog, 0, "aPos"); glBindAttribLocation(prog, 1, "aUV");
	glLinkProgram(prog); glUseProgram(prog);
	GLint linked = 0; glGetProgramiv(prog, GL_LINK_STATUS, &linked); CHECK(linked == GL_TRUE, "link failed");
	GLsizei blen = 99; GLenum bfmt = 0;
	glGetProgramBinary(prog, 64, &blen, &bfmt, vp);
	CHECK(blen == 0 && glGetError() == GL_INVALID_OPERATION, "glGetProgramBinary fallback");
	GLint u_tex = glGetUniformLocation(prog, "uTex"), u_mvp = glGetUniformLocation(prog, "uMVP");

	GLuint vao = 0, bufs[2] = { 0 }, texs[2] = { 0 }, rtt_fbo = 0;
	glGenVertexArrays(1, &vao); glGenBuffers(2, bufs); glGenTextures(2, texs); glGenFramebuffers(1, &rtt_fbo);
	static const float verts[] = { -0.75f,-0.75f,0,0,0, 0.75f,-0.75f,0,1,0, 0.75f,0.75f,0,1,1, -0.75f,0.75f,0,0,1 };
	static const uint16_t idx[] = { 0, 1, 2, 0, 2, 3 };
	static const uint8_t texels[64] = {
		255,0,0,255, 0,255,0,255, 255,0,0,255, 0,255,0,255, 0,0,255,255, 255,255,0,255, 0,0,255,255, 255,255,0,255,
		255,0,0,255, 0,255,0,255, 255,0,0,255, 0,255,0,255, 0,0,255,255, 255,255,0,255, 0,0,255,255, 255,255,0,255,
	};
	static const float id_mat[16] = { 1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1 };
	glBindVertexArray(vao);
	glBindBuffer(GL_ARRAY_BUFFER, bufs[0]); glBufferData(GL_ARRAY_BUFFER, sizeof verts, verts, GL_STATIC_DRAW);
	glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, bufs[1]); glBufferData(GL_ELEMENT_ARRAY_BUFFER, sizeof idx, idx, GL_STATIC_DRAW);
	glEnableVertexAttribArray(0); glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 20, (const void *)0);
	glEnableVertexAttribArray(1); glVertexAttribPointer(1, 2, GL_FLOAT, GL_FALSE, 20, (const void *)12);
	glBindTexture(GL_TEXTURE_2D, texs[0]);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 4, 4, 0, GL_RGBA, GL_UNSIGNED_BYTE, texels);
	glUniform1iv(u_tex, 1, &zero); glUniformMatrix4fv(u_mvp, 1, GL_FALSE, id_mat);
	glBindTexture(GL_TEXTURE_2D, texs[1]);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 64, 64, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
	glBindFramebuffer(GL_FRAMEBUFFER, rtt_fbo);
	glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, texs[1], 0);
	CHECK(glCheckFramebufferStatus(GL_FRAMEBUFFER) == GL_FRAMEBUFFER_COMPLETE, "fbo incomplete");
	glViewport(0, 0, 64, 64); glClearColor(0.2f, 0.4f, 0.6f, 1.0f); glClear(GL_COLOR_BUFFER_BIT);
	glBindTexture(GL_TEXTURE_2D, texs[0]); glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, (const void *)0);
	glBindFramebuffer(GL_FRAMEBUFFER, 0);
	glViewport(0, 0, 320, 240); glClearColor(0.05f, 0.05f, 0.08f, 1.0f); glClear(GL_COLOR_BUFFER_BIT);
	glBindTexture(GL_TEXTURE_2D, texs[1]); glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, (const void *)0);
	glGetIntegerv(GL_VIEWPORT, vp); CHECK(vp[2] == 320 && vp[3] == 240, "viewport query mismatch");
	glFinish();
	CHECK(glGetError() == GL_NO_ERROR, "core gl error");
	CHECK(CGLFlushDrawable(ctx) == kCGLNoError, "core flush");
	CHECK(g_swap_notified == 1 && sc.calls == 1 && sc.w == 320 && sc.h == 240 && sc.opaque == 0, "core swap callbacks");

	uint8_t *ref = load_file(ref_path, 320 * 240 * 4);
	CHECK(memcmp(sc.last, ref, 320 * 240 * 4) == 0, "core 3.2 BGRA mismatch");
	dh_event ev = { 0 }; int got_done = 0;
	for (int i = 0; i < 8; i++) {
		CHECK(dh_next_event(wconn, dwin, &ev, 2000000) == DH_OK, "dh_next_event");
		if (ev.type == DH_EV_PRESENT_DONE && ev.code == 1) { got_done = 1; break; }
	}
	CHECK(got_done, "missing DH_EV_PRESENT_DONE");
	printf("gl_cgl_test: core-3.2-rtt-resize exact 320x240 OK fnv=%016llx\n", (unsigned long long)fnv1a64(sc.last, 320 * 240 * 4));

	/* Regression (MUST #2): tightly-sized 1x1 GL_RED (1B) and GL_RGB (3B) under default alignment 4 */
	uint8_t *r1 = malloc(1), *rgb3 = malloc(3), *t1 = malloc(1), *t3 = malloc(3);
	CHECK(r1 && rgb3 && t1 && t3, "tight alloc");
	t1[0] = 0x7f; t3[0] = 10; t3[1] = 20; t3[2] = 30;
	GLuint tmp_tex = 0; glGenTextures(1, &tmp_tex); glBindTexture(GL_TEXTURE_2D, tmp_tex);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_R8, 1, 1, 0, GL_RED, GL_UNSIGNED_BYTE, t1);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGB8, 1, 1, 0, GL_RGB, GL_UNSIGNED_BYTE, t3);
	glReadPixels(0, 0, 1, 1, GL_RED, GL_UNSIGNED_BYTE, r1);
	glReadPixels(0, 0, 1, 1, GL_RGB, GL_UNSIGNED_BYTE, rgb3);
	CHECK(glGetError() == GL_NO_ERROR, "tight 1B/3B error");
	free(r1); free(rgb3); free(t1); free(t3);

	/* Regression (MUST #1): 1024x1024 RGBA8 (4 MiB) and 2048x1024 RGBA8 (8 MiB chunked) uploads */
	uint8_t *big4 = calloc(1, 1024u * 1024u * 4u);
	uint8_t *big8 = calloc(1, 2048u * 1024u * 4u);
	CHECK(big4 && big8, "big tex alloc");
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 1024, 1024, 0, GL_RGBA, GL_UNSIGNED_BYTE, big4);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 2048, 1024, 0, GL_RGBA, GL_UNSIGNED_BYTE, big8);
	CHECK(glGetError() == GL_NO_ERROR, "large 4MiB/8MiB glTexImage2D failed");
	free(big4); free(big8);

	/* Regression (SHOULD #9, gen/del > 1024, transitive share chain) */
	glRenderbufferStorage(GL_RENDERBUFFER, GL_RGBA8, -1, 16);
	CHECK(glGetError() == GL_INVALID_VALUE, "renderbuffer neg dim");
	GLuint *many = calloc(1100, sizeof(GLuint));
	glGenBuffers(1100, many);
	CHECK(many[0] != 0 && many[1099] != 0 && glGetError() == GL_NO_ERROR, "gen 1100 buffers");
	glDeleteBuffers(1100, many); free(many);
	CGLContextObj c2 = NULL, c3 = NULL;
	CHECK(CGLCreateContext(pf, ctx, &c2) == kCGLNoError && CGLCreateContext(pf, c2, &c3) == kCGLNoError, "share chain");
	CHECK(CGLAreContextsShared(ctx, c3) == 1, "transitive share A->B->C");
	CGLDestroyContext(c3); CGLDestroyContext(c2);

	CFNotificationCenterRemoveObserver(CFNotificationCenterGetLocalCenter(), &surf, kCGLWindowDidSwapNotification, &surf);
	CGLClearDrawable(ctx); CGLDestroyWindow(win); CGLSetCurrentContext(NULL); CGLDestroyContext(ctx); CGLReleasePixelFormat(pf);
	CHECK(dh_window_destroy(wconn, dwin) == DH_OK, "dh_window_destroy");
	CHECK(dh_disconnect(wconn) == DH_OK, "win dh_disconnect");
	free(sc.last); free(ref);
	printf("gl_cgl_test: regressions (cgs_surface, tight 1B/3B, 4M/8M tex, gen 1100, share chain, UAF) OK\n");
}

int main(int argc, char **argv)
{
	CHECK(argc == 3, "usage: gl_cgl_test legacy.bgra core.bgra");
	CHECK(dh_host_resolve() == DH_OK, "dh_host_resolve");
	test_legacy_cube(argv[1]);
	test_core_rtt_and_window(argv[2]);
	printf("gl_cgl_test OK\n");
	return 0;
}
