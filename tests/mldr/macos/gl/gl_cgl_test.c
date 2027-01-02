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

static int g_swap_notified;
static uint32_t g_present_calls;
static uint32_t g_present_w, g_present_h, g_present_opaque;
static uint8_t *g_last_presented;
static uint32_t g_dh_conn_for_win;

static void on_swap_note(CFNotificationCenterRef c, void *obs, CFNotificationName name, const void *obj, CFDictionaryRef info)
{
	(void)c; (void)obs; (void)name; (void)obj; (void)info;
	g_swap_notified++;
}

static void on_surface_present(dh_cgl_surface *self, const void *bgra, uint32_t w, uint32_t h, uint32_t stride, uint32_t opaque)
{
	g_present_calls++; g_present_w = w; g_present_h = h; g_present_opaque = opaque;
	g_last_presented = realloc(g_last_presented, (size_t)w * h * 4u);
	CHECK(g_last_presented != NULL && stride == w * 4u, "surface present stride/alloc");
	memcpy(g_last_presented, bgra, (size_t)w * h * 4u);
	if (self->dh_win) {
		dh_present_desc pd = { w, h, w, 100, DH_PRESENT_NOTIFY };
		CHECK(dh_present(g_dh_conn_for_win, self->dh_win, &pd, bgra, w * h * 4u, NULL, 0) == DH_OK, "dh_present");
	}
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
	dh_cgl_surface surf = { DH_CGL_SURFACE_MAGIC, 0, 0, 256, 256, 1, on_surface_present, NULL };
	CGLWindowRef win = CGLGetWindowForContext(ctx, &surf);
	CHECK(win != NULL, "legacy win");
	g_swap_notified = 0; g_present_calls = 0;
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
	CHECK(g_swap_notified == 1 && g_present_calls == 1 && g_present_w == 256 && g_present_h == 256 && g_present_opaque == 1, "legacy swap callbacks");

	uint8_t *ref = load_file(ref_path, 256 * 256 * 4);
	uint8_t *pulled = malloc(256 * 256 * 4);
	uint32_t pw = 0, ph = 0, po = 0;
	CHECK(CGLCopyWindowLastSwapBGRA(win, pulled, 256 * 256 * 4, &pw, &ph, &po) == DH_OK && pw == 256 && ph == 256 && po == 1, "copy last swap");
	CHECK(memcmp(g_last_presented, ref, 256 * 256 * 4) == 0 && memcmp(pulled, ref, 256 * 256 * 4) == 0, "legacy 2.1 BGRA mismatch");
	printf("gl_cgl_test: legacy-2.1-cube exact 256x256 OK fnv=%016llx\n", (unsigned long long)fnv1a64(pulled, 256 * 256 * 4));

	/* Verify CGLSetOffScreen/GetOffScreen readback path */
	uint8_t *off = calloc(1, 256 * 256 * 4);
	GLsizei ow = 0, oh = 0; GLint orb = 0; void *ob = NULL;
	CHECK(CGLSetOffScreen(ctx, 256, 256, 256 * 4, off) == kCGLNoError, "set offscreen");
	CHECK(CGLGetOffScreen(ctx, &ow, &oh, &orb, &ob) == kCGLNoError && ow == 256 && oh == 256 && ob == off, "get offscreen");
	CHECK(CGLFlushDrawable(ctx) == kCGLNoError && memcmp(off, ref, 256 * 256 * 4) == 0, "offscreen flush mismatch");

	CFNotificationCenterRemoveObserver(CFNotificationCenterGetLocalCenter(), &surf, kCGLWindowDidSwapNotification, &surf);
	CGLClearDrawable(ctx);
	CGLDestroyWindow(win);
	CGLSetCurrentContext(NULL);
	CGLDestroyContext(ctx);
	CGLReleasePixelFormat(pf);
	free(ref); free(pulled); free(off);
}

static void test_core_rtt_and_window(const char *ref_path)
{
	uint32_t wconn = 0, ver = 0, mode = 0, dwin = 0;
	CHECK(dh_connect(DH_API_VERSION, DH_OFFSCREEN, &wconn, &ver, &mode) == DH_OK, "win dh_connect");
	g_dh_conn_for_win = wconn;
	dh_window_desc wd = { 0, 0, 320, 240, 320, 240, DH_STYLE_TITLED, 100, DH_PIX_BGRA_LE, DH_ALPHA_PREMUL };
	CHECK(dh_window_create(wconn, &wd, &dwin) == DH_OK, "dh_window_create");

	CGLPixelFormatAttribute attrs[] = {
		kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)kCGLOGLPVersion_3_2_Core,
		kCGLPFAColorSize, 32, kCGLPFADepthSize, 24, kCGLPFADoubleBuffer, 0
	};
	CGLPixelFormatObj pf = NULL; CGLContextObj ctx = NULL;
	CHECK(CGLChoosePixelFormat(attrs, &pf, NULL) == kCGLNoError, "core pf");
	CHECK(CGLCreateContext(pf, NULL, &ctx) == kCGLNoError, "core ctx");
	GLint zero = 0;
	CHECK(CGLSetParameter(ctx, kCGLCPSurfaceOpacity, &zero) == kCGLNoError, "set opacity 0");
	dh_cgl_surface surf = { DH_CGL_SURFACE_MAGIC, wconn, dwin, 256, 256, 0, on_surface_present, NULL };
	CGLWindowRef win = CGLGetWindowForContext(ctx, &surf);
	g_swap_notified = 0; g_present_calls = 0;
	CFNotificationCenterAddObserver(CFNotificationCenterGetLocalCenter(), &surf, on_swap_note,
	                                kCGLWindowDidSwapNotification, &surf, CFNotificationSuspensionBehaviorDeliverImmediately);
	CHECK(CGLContextMakeCurrentAndAttachToWindow(ctx, win) == kCGLNoError, "core attach");
	surf.width = 320; surf.height = 240;
	CHECK(CGLUpdateContext(ctx) == kCGLNoError, "core resize via CGLUpdateContext");

	const char *vsrc = "#version 150\nin vec3 aPos; in vec2 aUV; out vec2 vUV; uniform mat4 uMVP;\nvoid main(){ vUV = aUV; gl_Position = uMVP * vec4(aPos, 1.0); }\n";
	const char *fsrc = "#version 150\nin vec2 vUV; out vec4 oCol; uniform sampler2D uTex;\nvoid main(){ oCol = texture(uTex, vUV); }\n";
	const GLubyte *ver_s = glGetString(GL_VERSION);
	CHECK(ver_s && strlen((const char *)ver_s) > 0, "glGetString(GL_VERSION)");
	GLint max_tex = 0, vp[4] = { 0 };
	glGetIntegerv(GL_MAX_TEXTURE_SIZE, &max_tex);
	CHECK(max_tex >= 1024, "GL_MAX_TEXTURE_SIZE");
	GLuint vs = glCreateShader(GL_VERTEX_SHADER), fs = glCreateShader(GL_FRAGMENT_SHADER), prog = glCreateProgram();
	glShaderSource(vs, 1, &vsrc, NULL); glCompileShader(vs);
	glShaderSource(fs, 1, &fsrc, NULL); glCompileShader(fs);
	glAttachShader(prog, vs); glAttachShader(prog, fs);
	glBindAttribLocation(prog, 0, "aPos"); glBindAttribLocation(prog, 1, "aUV");
	glLinkProgram(prog); glUseProgram(prog);
	GLint linked = 0; glGetProgramiv(prog, GL_LINK_STATUS, &linked); CHECK(linked == GL_TRUE, "link failed");
	/* OpenLara binary cache fallback must report length=0 and GL_INVALID_OPERATION without poisoning state */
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
	glUniform1iv(u_tex, 1, &zero);
	glUniformMatrix4fv(u_mvp, 1, GL_FALSE, id_mat);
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
	CHECK(g_swap_notified == 1 && g_present_calls == 1 && g_present_w == 320 && g_present_h == 240 && g_present_opaque == 0, "core swap callbacks");

	uint8_t *ref = load_file(ref_path, 320 * 240 * 4);
	CHECK(memcmp(g_last_presented, ref, 320 * 240 * 4) == 0, "core 3.2 BGRA mismatch");
	dh_event ev = { 0 }; int got_done = 0;
	for (int i = 0; i < 8; i++) {
		CHECK(dh_next_event(wconn, dwin, &ev, 2000000) == DH_OK, "dh_next_event");
		if (ev.type == DH_EV_PRESENT_DONE && ev.code == 1) { got_done = 1; break; }
	}
	CHECK(got_done, "missing DH_EV_PRESENT_DONE");
	printf("gl_cgl_test: core-3.2-rtt-resize exact 320x240 OK fnv=%016llx\n", (unsigned long long)fnv1a64(g_last_presented, 320 * 240 * 4));

	uint8_t px[4] = { 0 };
	glReadPixels(0, 0, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, px);
	CHECK(glGetError() == GL_NO_ERROR && px[3] == 255, "glReadPixels failed");

	CFNotificationCenterRemoveObserver(CFNotificationCenterGetLocalCenter(), &surf, kCGLWindowDidSwapNotification, &surf);
	CGLClearDrawable(ctx); CGLDestroyWindow(win); CGLSetCurrentContext(NULL); CGLDestroyContext(ctx); CGLReleasePixelFormat(pf);
	CHECK(dh_window_destroy(wconn, dwin) == DH_OK, "dh_window_destroy");
	CHECK(dh_disconnect(wconn) == DH_OK, "win dh_disconnect");
	free(ref);
}

int main(int argc, char **argv)
{
	CHECK(argc == 3, "usage: gl_cgl_test legacy.bgra core.bgra");
	CHECK(dh_host_resolve() == DH_OK, "dh_host_resolve");
	test_legacy_cube(argv[1]);
	test_core_rtt_and_window(argv[2]);
	free(g_last_presented);
	printf("gl_cgl_test OK\n");
	return 0;
}
