/* SPDX-License-Identifier: GPL-3.0-only */
/* E2E client test for DH_KIND_GL: Legacy 2.1 cube, Core 3.2 RTT+textured quad+resize, dh_present, and hostile inputs. */
#include <OpenGL/gl.h>
#include <OpenGL/glext.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "darlinghost.h"
#include "darlinghost_host.h"
#include "dh_gl_proto.h"

#define DIE(fmt, ...) do { fprintf(stderr, "gl_cube_test: " fmt "\n", ##__VA_ARGS__); exit(1); } while (0)
#define CHECK(c, fmt, ...) do { if (!(c)) DIE(fmt, ##__VA_ARGS__); } while (0)

typedef struct { uint8_t *buf; uint32_t len, cap; } cmdbuf;

static void cb_put(cmdbuf *c, uint16_t op, const void *pay, uint32_t plen)
{
	uint32_t pad = (plen + 3u) & ~3u;
	uint32_t total = sizeof(dh_gl_cmd_hdr) + pad;
	CHECK(c->len + total <= c->cap, "cmdbuf overflow");
	dh_gl_cmd_hdr h = { op, 0, total };
	memcpy(c->buf + c->len, &h, sizeof h);
	if (plen) memcpy(c->buf + c->len + sizeof h, pay, plen);
	if (pad > plen) memset(c->buf + c->len + sizeof h + plen, 0, pad - plen);
	c->len += total;
}

static void cb_u32(cmdbuf *c, uint16_t op, uint32_t a) { cb_put(c, op, &a, 4); }
static void cb_u32x2(cmdbuf *c, uint16_t op, uint32_t a, uint32_t b) { uint32_t v[2] = { a, b }; cb_put(c, op, v, 8); }
static void cb_u32x4(cmdbuf *c, uint16_t op, uint32_t a, uint32_t b, uint32_t d, uint32_t e) { uint32_t v[4] = { a, b, d, e }; cb_put(c, op, v, 16); }
static void cb_i32x4(cmdbuf *c, uint16_t op, int32_t a, int32_t b, int32_t d, int32_t e) { int32_t v[4] = { a, b, d, e }; cb_put(c, op, v, 16); }
static void cb_f32x3(cmdbuf *c, uint16_t op, float a, float b, float d) { float v[3] = { a, b, d }; cb_put(c, op, v, 12); }
static void cb_f32x4(cmdbuf *c, uint16_t op, float a, float b, float d, float e) { float v[4] = { a, b, d, e }; cb_put(c, op, v, 16); }
static void cb_f64x6(cmdbuf *c, uint16_t op, double a, double b, double d, double e, double f, double g) { double v[6] = { a, b, d, e, f, g }; cb_put(c, op, v, 48); }

static uint8_t *load_file(const char *path, size_t want)
{
	FILE *f = fopen(path, "rb");
	CHECK(f != NULL, "open %s", path);
	uint8_t *p = malloc(want);
	CHECK(p && fread(p, 1, want, f) == want, "read %s", path);
	fclose(f);
	return p;
}

static void check_present_exact(uint32_t conn, uint32_t w, uint32_t h, const uint8_t *bgra, const uint8_t *ref, const char *label)
{
	CHECK(memcmp(bgra, ref, (size_t)w * h * 4) == 0, "%s: gl_swap BGRA mismatch vs host ref", label);
	dh_window_desc wd = { 0, 0, w, h, w, h, DH_STYLE_TITLED, 100, DH_PIX_BGRA_LE, DH_ALPHA_PREMUL };
	uint32_t win = 0;
	CHECK(dh_window_create(conn, &wd, &win) == DH_OK, "%s: dh_window_create", label);
	dh_present_desc pd = { w, h, w, 100, DH_PRESENT_NOTIFY };
	CHECK(dh_present(conn, win, &pd, bgra, w * h * 4, NULL, 0) == DH_OK, "%s: dh_present", label);
	dh_event ev = { 0 };
	int got_done = 0;
	for (int i = 0; i < 8; i++) {
		int32_t st = dh_next_event(conn, win, &ev, 2000000);
		if (st == DH_OK && ev.type == DH_EV_PRESENT_DONE && ev.code == 1) { got_done = 1; break; }
		CHECK(st == DH_OK, "%s: dh_next_event=%d", label, st);
	}
	CHECK(got_done, "%s: missing DH_EV_PRESENT_DONE", label);
	CHECK(dh_window_destroy(conn, win) == DH_OK, "%s: dh_window_destroy", label);
	printf("gl_cube_test: %s exact %ux%u OK\n", label, w, h);
}

static void test_legacy(uint32_t conn, const char *ref_path)
{
	dh_gl_desc d = { 256, 256, DH_GL_PROFILE_LEGACY, 32, 24, 0, 0, 0, 0, 0 };
	uint32_t ctx = 0;
	CHECK(dh_gl_create(conn, &d, &ctx) == DH_OK, "legacy create");
	uint8_t raw[65536]; cmdbuf cb = { raw, 0, sizeof raw };
	cb_i32x4(&cb, DH_GL_OP_VIEWPORT, 0, 0, 256, 256);
	cb_f32x4(&cb, DH_GL_OP_CLEAR_COLOR, 0.1f, 0.12f, 0.18f, 1.0f);
	cb_u32(&cb, DH_GL_OP_ENABLE, GL_DEPTH_TEST);
	cb_u32(&cb, DH_GL_OP_CLEAR, GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
	cb_u32(&cb, DH_GL_OP_MATRIX_MODE, GL_PROJECTION); cb_put(&cb, DH_GL_OP_LOAD_IDENTITY, NULL, 0);
	cb_f64x6(&cb, DH_GL_OP_FRUSTUM, -1, 1, -1, 1, 2, 10);
	cb_u32(&cb, DH_GL_OP_MATRIX_MODE, GL_MODELVIEW); cb_put(&cb, DH_GL_OP_LOAD_IDENTITY, NULL, 0);
	cb_f32x3(&cb, DH_GL_OP_TRANSLATEF, 0, 0, -4.0f);
	cb_f32x4(&cb, DH_GL_OP_ROTATEF, 25.0f, 1.0f, 0.0f, 0.0f);
	cb_f32x4(&cb, DH_GL_OP_ROTATEF, 35.0f, 0.0f, 1.0f, 0.0f);
	cb_u32(&cb, DH_GL_OP_BEGIN, GL_QUADS);
	cb_f32x4(&cb, DH_GL_OP_COLOR4F, 1,0,0,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,-1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,-1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,1,1);
	cb_f32x4(&cb, DH_GL_OP_COLOR4F, 0,1,0,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,-1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,-1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,1,-1);
	cb_f32x4(&cb, DH_GL_OP_COLOR4F, 0,0,1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,-1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,-1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,1,-1);
	cb_f32x4(&cb, DH_GL_OP_COLOR4F, 1,1,0,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,-1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,-1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,1,1);
	cb_f32x4(&cb, DH_GL_OP_COLOR4F, 0,1,1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,1,-1);
	cb_f32x4(&cb, DH_GL_OP_COLOR4F, 1,0,1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,-1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,-1,-1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,1,-1,1); cb_f32x3(&cb, DH_GL_OP_VERTEX3F,-1,-1,1);
	cb_put(&cb, DH_GL_OP_END, NULL, 0);
	cb_put(&cb, DH_GL_OP_FINISH, NULL, 0);
	CHECK(dh_gl_submit(conn, ctx, cb.buf, cb.len, NULL, 0, NULL) == DH_OK, "legacy submit");

	uint32_t ow = 0, oh = 0;
	uint8_t *bgra = malloc(256 * 256 * 4);
	CHECK(dh_gl_swap(conn, ctx, bgra, 16, &ow, &oh) == DH_E_TOO_BIG && ow == 256 && oh == 256, "swap too_big");
	CHECK(dh_gl_swap(conn, ctx, bgra, 256 * 256 * 4, &ow, &oh) == DH_OK && ow == 256 && oh == 256, "legacy swap");
	uint8_t *ref = load_file(ref_path, 256 * 256 * 4);
	check_present_exact(conn, 256, 256, bgra, ref, "legacy-2.1-cube");
	free(bgra); free(ref);
	CHECK(dh_gl_destroy(conn, ctx) == DH_OK, "legacy destroy");
}

static void submit_src(uint32_t conn, uint32_t ctx, uint32_t shader, const char *src)
{
	uint8_t raw[4096]; cmdbuf cb = { raw, 0, sizeof raw };
	uint32_t sl = (uint32_t)strlen(src);
	uint8_t pay[1024]; memcpy(pay, &shader, 4); memcpy(pay + 4, &sl, 4); memcpy(pay + 8, src, sl);
	cb_put(&cb, DH_GL_OP_SHADER_SOURCE, pay, 8 + sl);
	cb_u32(&cb, DH_GL_OP_COMPILE_SHADER, shader);
	CHECK(dh_gl_submit(conn, ctx, cb.buf, cb.len, NULL, 0, NULL) == DH_OK, "shader source/compile");
}

static void submit_name_op(uint32_t conn, uint32_t ctx, uint16_t op, uint32_t prog, uint32_t idx, const char *name, int has_idx, int32_t *out)
{
	uint8_t raw[4096], rep[64]; cmdbuf cb = { raw, 0, sizeof raw };
	uint32_t nl = (uint32_t)strlen(name), rlen = 0;
	uint8_t pay[256]; memcpy(pay, &prog, 4);
	if (has_idx) { memcpy(pay + 4, &idx, 4); memcpy(pay + 8, &nl, 4); memcpy(pay + 12, name, nl); cb_put(&cb, op, pay, 12 + nl); }
	else { memcpy(pay + 4, &nl, 4); memcpy(pay + 8, name, nl); cb_put(&cb, op, pay, 8 + nl); }
	CHECK(dh_gl_submit(conn, ctx, cb.buf, cb.len, rep, out ? 4 : 0, &rlen) == DH_OK, "name op %u", op);
	if (out) { CHECK(rlen == 4, "name op reply len"); memcpy(out, rep, 4); }
}

static void test_core(uint32_t conn, const char *ref_path)
{
	dh_gl_desc d = { 256, 256, DH_GL_PROFILE_CORE32, 32, 24, 0, 0, 0, 0, 0 };
	uint32_t ctx = 0;
	CHECK(dh_gl_create(conn, &d, &ctx) == DH_OK, "core create");
	CHECK(dh_gl_resize(conn, ctx, 320, 240) == DH_OK, "core resize 320x240");

	uint8_t raw[65536], rep[4096]; cmdbuf cb = { raw, 0, sizeof raw };
	uint32_t rlen = 0, ids[6] = { 0 };
	cb_u32(&cb, DH_GL_OP_GET_STRING, GL_VERSION);
	cb_u32x2(&cb, DH_GL_OP_GET_INTEGERV, GL_MAX_TEXTURE_SIZE, 1);
	cb_u32(&cb, DH_GL_OP_CREATE_SHADER, GL_VERTEX_SHADER);
	cb_u32(&cb, DH_GL_OP_CREATE_SHADER, GL_FRAGMENT_SHADER);
	cb_put(&cb, DH_GL_OP_CREATE_PROGRAM, NULL, 0);
	CHECK(dh_gl_submit(conn, ctx, cb.buf, cb.len, rep, sizeof rep, &rlen) == DH_OK && rlen > 20, "core query+create");
	uint32_t vlen = 0; memcpy(&vlen, rep, 4);
	CHECK(vlen > 0 && rlen == 4 + vlen + 4 + 12, "core query reply size");
	uint32_t vs = 0, fs = 0, prog = 0;
	memcpy(&vs, rep + 4 + vlen + 4, 4); memcpy(&fs, rep + 4 + vlen + 8, 4); memcpy(&prog, rep + 4 + vlen + 12, 4);
	submit_src(conn, ctx, vs, "#version 150\nin vec3 aPos; in vec2 aUV; out vec2 vUV; uniform mat4 uMVP;\nvoid main(){ vUV = aUV; gl_Position = uMVP * vec4(aPos, 1.0); }\n");
	submit_src(conn, ctx, fs, "#version 150\nin vec2 vUV; out vec4 oCol; uniform sampler2D uTex;\nvoid main(){ oCol = texture(uTex, vUV); }\n");
	cb.len = 0; cb_u32x2(&cb, DH_GL_OP_ATTACH_SHADER, prog, vs); cb_u32x2(&cb, DH_GL_OP_ATTACH_SHADER, prog, fs);
	CHECK(dh_gl_submit(conn, ctx, cb.buf, cb.len, NULL, 0, NULL) == DH_OK, "attach");
	submit_name_op(conn, ctx, DH_GL_OP_BIND_ATTRIB_LOC, prog, 0, "aPos", 1, NULL);
	submit_name_op(conn, ctx, DH_GL_OP_BIND_ATTRIB_LOC, prog, 1, "aUV", 1, NULL);
	cb.len = 0; cb_u32(&cb, DH_GL_OP_LINK_PROGRAM, prog); cb_u32(&cb, DH_GL_OP_USE_PROGRAM, prog);
	cb_u32x2(&cb, DH_GL_OP_GET_PROGRAM_IV, prog, GL_LINK_STATUS);
	CHECK(dh_gl_submit(conn, ctx, cb.buf, cb.len, rep, 4, &rlen) == DH_OK && rlen == 4, "link");
	int32_t linked = 0, u_tex = -1, u_mvp = -1; memcpy(&linked, rep, 4); CHECK(linked == GL_TRUE, "link failed");
	submit_name_op(conn, ctx, DH_GL_OP_GET_UNIFORM_LOC, prog, 0, "uTex", 0, &u_tex);
	submit_name_op(conn, ctx, DH_GL_OP_GET_UNIFORM_LOC, prog, 0, "uMVP", 0, &u_mvp);

	cb.len = 0;
	cb_u32(&cb, DH_GL_OP_GEN_VAOS, 1); cb_u32(&cb, DH_GL_OP_GEN_BUFFERS, 2);
	cb_u32(&cb, DH_GL_OP_GEN_TEXTURES, 2); cb_u32(&cb, DH_GL_OP_GEN_FBOS, 1);
	CHECK(dh_gl_submit(conn, ctx, cb.buf, cb.len, ids, sizeof ids, &rlen) == DH_OK && rlen == 24, "gen objects");
	uint32_t vao = ids[0], vbo = ids[1], ebo = ids[2], tex = ids[3], rtt_tex = ids[4], rtt_fbo = ids[5];

	static const float verts[] = { -0.75f,-0.75f,0,0,0, 0.75f,-0.75f,0,1,0, 0.75f,0.75f,0,1,1, -0.75f,0.75f,0,0,1 };
	static const uint16_t idx[] = { 0, 1, 2, 0, 2, 3 };
	static const uint8_t texels[64] = {
		255,0,0,255, 0,255,0,255, 255,0,0,255, 0,255,0,255, 0,0,255,255, 255,255,0,255, 0,0,255,255, 255,255,0,255,
		255,0,0,255, 0,255,0,255, 255,0,0,255, 0,255,0,255, 0,0,255,255, 255,255,0,255, 0,0,255,255, 255,255,0,255,
	};
	static const float id_mat[16] = { 1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1 };
	cb.len = 0;
	cb_u32(&cb, DH_GL_OP_BIND_VAO, vao);
	cb_u32x2(&cb, DH_GL_OP_BIND_BUFFER, GL_ARRAY_BUFFER, vbo);
	uint8_t bd[16 + sizeof verts]; uint32_t bh[4] = { GL_ARRAY_BUFFER, sizeof verts, GL_STATIC_DRAW, 1 };
	memcpy(bd, bh, 16); memcpy(bd + 16, verts, sizeof verts); cb_put(&cb, DH_GL_OP_BUFFER_DATA, bd, sizeof bd);
	cb_u32x2(&cb, DH_GL_OP_BIND_BUFFER, GL_ELEMENT_ARRAY_BUFFER, ebo);
	uint8_t ed[16 + sizeof idx]; uint32_t eh[4] = { GL_ELEMENT_ARRAY_BUFFER, sizeof idx, GL_STATIC_DRAW, 1 };
	memcpy(ed, eh, 16); memcpy(ed + 16, idx, sizeof idx); cb_put(&cb, DH_GL_OP_BUFFER_DATA, ed, sizeof ed);
	cb_u32(&cb, DH_GL_OP_ENABLE_ATTRIB, 0);
	uint32_t ap0[6] = { 0, GL_FLOAT, 0, 20, 0, 3 }; cb_put(&cb, DH_GL_OP_ATTRIB_PTR, ap0, sizeof ap0);
	cb_u32(&cb, DH_GL_OP_ENABLE_ATTRIB, 1);
	uint32_t ap1[6] = { 1, GL_FLOAT, 0, 20, 12, 2 }; cb_put(&cb, DH_GL_OP_ATTRIB_PTR, ap1, sizeof ap1);
	cb_u32x2(&cb, DH_GL_OP_BIND_TEXTURE, GL_TEXTURE_2D, tex);
	uint32_t tp[3] = { GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST }; cb_put(&cb, DH_GL_OP_TEX_PARAM_I, tp, 12);
	tp[1] = GL_TEXTURE_MAG_FILTER; cb_put(&cb, DH_GL_OP_TEX_PARAM_I, tp, 12);
	uint8_t tx[32 + sizeof texels]; uint32_t th[8] = { GL_TEXTURE_2D, 0, GL_RGBA8, 4, 4, GL_RGBA, GL_UNSIGNED_BYTE, 64 };
	memcpy(tx, th, 32); memcpy(tx + 32, texels, 64); cb_put(&cb, DH_GL_OP_TEX_IMAGE_2D, tx, sizeof tx);
	int32_t u1[3] = { u_tex, 1, 0 }; cb_put(&cb, DH_GL_OP_UNIFORM_1IV, u1, 12);
	uint8_t um[12 + 64]; memcpy(um, &u_mvp, 4); uint32_t c1 = 1, tr0 = 0; memcpy(um + 4, &c1, 4); memcpy(um + 8, &tr0, 4); memcpy(um + 12, id_mat, 64);
	cb_put(&cb, DH_GL_OP_UNIFORM_MAT4FV, um, sizeof um);
	cb_u32x2(&cb, DH_GL_OP_BIND_TEXTURE, GL_TEXTURE_2D, rtt_tex);
	tp[1] = GL_TEXTURE_MIN_FILTER; cb_put(&cb, DH_GL_OP_TEX_PARAM_I, tp, 12);
	tp[1] = GL_TEXTURE_MAG_FILTER; cb_put(&cb, DH_GL_OP_TEX_PARAM_I, tp, 12);
	uint32_t rt[8] = { GL_TEXTURE_2D, 0, GL_RGBA8, 64, 64, GL_RGBA, GL_UNSIGNED_BYTE, 0 };
	cb_put(&cb, DH_GL_OP_TEX_IMAGE_2D, rt, 32);
	cb_u32x2(&cb, DH_GL_OP_BIND_FBO, GL_FRAMEBUFFER, rtt_fbo);
	uint32_t ft[5] = { GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, rtt_tex, 0 }; cb_put(&cb, DH_GL_OP_FBO_TEX_2D, ft, 20);
	cb_i32x4(&cb, DH_GL_OP_VIEWPORT, 0, 0, 64, 64); cb_f32x4(&cb, DH_GL_OP_CLEAR_COLOR, 0.2f, 0.4f, 0.6f, 1.0f);
	cb_u32(&cb, DH_GL_OP_CLEAR, GL_COLOR_BUFFER_BIT); cb_u32x2(&cb, DH_GL_OP_BIND_TEXTURE, GL_TEXTURE_2D, tex);
	cb_u32x4(&cb, DH_GL_OP_DRAW_ELEMENTS, GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, 0);
	cb_u32x2(&cb, DH_GL_OP_BIND_FBO, GL_FRAMEBUFFER, 0);
	cb_i32x4(&cb, DH_GL_OP_VIEWPORT, 0, 0, 320, 240); cb_f32x4(&cb, DH_GL_OP_CLEAR_COLOR, 0.05f, 0.05f, 0.08f, 1.0f);
	cb_u32(&cb, DH_GL_OP_CLEAR, GL_COLOR_BUFFER_BIT); cb_u32x2(&cb, DH_GL_OP_BIND_TEXTURE, GL_TEXTURE_2D, rtt_tex);
	cb_u32x4(&cb, DH_GL_OP_DRAW_ELEMENTS, GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, 0);
	cb_put(&cb, DH_GL_OP_FINISH, NULL, 0);
	CHECK(dh_gl_submit(conn, ctx, cb.buf, cb.len, NULL, 0, NULL) == DH_OK, "core draw submit");

	uint32_t ow = 0, oh = 0; uint8_t *bgra = malloc(320 * 240 * 4);
	CHECK(dh_gl_swap(conn, ctx, bgra, 320 * 240 * 4, &ow, &oh) == DH_OK && ow == 320 && oh == 240, "core swap");
	uint8_t *ref = load_file(ref_path, 320 * 240 * 4);
	check_present_exact(conn, 320, 240, bgra, ref, "core-3.2-rtt-resize");
	free(bgra); free(ref);
	CHECK(dh_gl_destroy(conn, ctx) == DH_OK, "core destroy");
}

static void test_hostile(uint32_t conn)
{
	uint32_t ctx = 0;
	dh_gl_desc bad = { 0, 64, 0, 32, 24, 0, 0, 0, 0, 0 };
	CHECK(dh_gl_create(conn, &bad, &ctx) == DH_E_INVAL, "bad dim 0");
	bad = (dh_gl_desc){ 64, 64, 9, 32, 24, 0, 0, 0, 0, 0 };
	CHECK(dh_gl_create(conn, &bad, &ctx) == DH_E_INVAL, "bad profile");
	bad = (dh_gl_desc){ 64, 64, 0, 32, 24, 0, 0, 0, 0, 1 };
	CHECK(dh_gl_create(conn, &bad, &ctx) == DH_E_INVAL, "bad flags");

	dh_gl_desc ok = { 64, 64, DH_GL_PROFILE_CORE32, 32, 24, 0, 0, 0, 0, 0 };
	CHECK(dh_gl_create(conn, &ok, &ctx) == DH_OK, "hostile ctx");
	uint8_t pkt[16] = { 0 };
	dh_gl_cmd_hdr h = { DH_GL_OP_CLEAR, 0, 4 }; memcpy(pkt, &h, 8);
	CHECK(dh_gl_submit(conn, ctx, pkt, 8, NULL, 0, NULL) == DH_E_INVAL, "hdr size < 8");
	h = (dh_gl_cmd_hdr){ DH_GL_OP_CLEAR, 0, 10 }; memcpy(pkt, &h, 8);
	CHECK(dh_gl_submit(conn, ctx, pkt, 12, NULL, 0, NULL) == DH_E_INVAL, "unaligned size");
	h = (dh_gl_cmd_hdr){ 9999, 0, 8 }; memcpy(pkt, &h, 8);
	CHECK(dh_gl_submit(conn, ctx, pkt, 8, NULL, 0, NULL) == DH_E_UNSUPPORTED, "unknown op");
	h = (dh_gl_cmd_hdr){ DH_GL_OP_TEX_IMAGE_2D, 0, 40 };
	uint32_t bad_tex[8] = { GL_TEXTURE_2D, 0, GL_RGBA8, 8192, 64, GL_RGBA, GL_UNSIGNED_BYTE, 0 };
	uint8_t tp[40]; memcpy(tp, &h, 8); memcpy(tp + 8, bad_tex, 32);
	CHECK(dh_gl_submit(conn, ctx, tp, sizeof tp, NULL, 0, NULL) == DH_E_INVAL, "oversized tex");
	uint32_t bad_fbo[2] = { GL_FRAMEBUFFER, 1 };
	h = (dh_gl_cmd_hdr){ DH_GL_OP_BIND_FBO, 0, 16 }; memcpy(tp, &h, 8); memcpy(tp + 8, bad_fbo, 8);
	CHECK(dh_gl_submit(conn, ctx, tp, 16, NULL, 0, NULL) == DH_E_INVAL, "bind internal fbo 1");
	h = (dh_gl_cmd_hdr){ DH_GL_OP_TEX_IMAGE_2D, 0, 44 };
	uint32_t short_tex[9] = { GL_TEXTURE_2D, 0, GL_RGBA8, 4, 4, GL_RGBA, GL_UNSIGNED_BYTE, 4, 0xdeadbeefu };
	uint8_t stp[44]; memcpy(stp, &h, 8); memcpy(stp + 8, short_tex, 36);
	CHECK(dh_gl_submit(conn, ctx, stp, sizeof stp, NULL, 0, NULL) == DH_E_INVAL, "undersized tex payload");
	h = (dh_gl_cmd_hdr){ DH_GL_OP_READ_PIXELS, 0, 36 };
	uint32_t rpx[7] = { 0, 0, 4, 4, GL_RGBA, GL_FLOAT, 64 };
	uint8_t rep[512];
	memcpy(stp, &h, 8); memcpy(stp + 8, rpx, 28);
	CHECK(dh_gl_submit(conn, ctx, stp, 36, rep, 64, NULL) == DH_E_TOO_BIG, "undersized float readpixels");
	/* reply_cap == need leaves no room for the 4-byte length prefix */
	uint32_t rpx_exact[7] = { 0, 0, 4, 4, GL_RGBA, GL_UNSIGNED_BYTE, 64 };
	memcpy(stp, &h, 8); memcpy(stp + 8, rpx_exact, 28);
	CHECK(dh_gl_submit(conn, ctx, stp, 36, rep, 64, NULL) == DH_E_TOO_BIG, "readpixels missing len prefix");
	/* invalid fmt/type rejected after glReadPixels error check */
	uint32_t rpx_bad[7] = { 0, 0, 4, 4, GL_RED, GL_UNSIGNED_INT_24_8, 64 };
	memcpy(stp, &h, 8); memcpy(stp + 8, rpx_bad, 28);
	CHECK(dh_gl_submit(conn, ctx, stp, 36, rep, 128, NULL) == DH_E_INVAL, "invalid readpixels fmt/type");
	/* PBO bind blocked */
	uint32_t pbo[2] = { GL_PIXEL_PACK_BUFFER, 1 };
	h = (dh_gl_cmd_hdr){ DH_GL_OP_BIND_BUFFER, 0, 16 }; memcpy(tp, &h, 8); memcpy(tp + 8, pbo, 8);
	CHECK(dh_gl_submit(conn, ctx, tp, 16, NULL, 0, NULL) == DH_E_INVAL, "bind pixel pack buffer");
	pbo[0] = GL_PIXEL_UNPACK_BUFFER; memcpy(tp + 8, pbo, 8);
	CHECK(dh_gl_submit(conn, ctx, tp, 16, NULL, 0, NULL) == DH_E_INVAL, "bind pixel unpack buffer");
	/* array pname rejected in GET_INTEGERV */
	uint32_t gi[2] = { GL_COMPRESSED_TEXTURE_FORMATS, 1 };
	h = (dh_gl_cmd_hdr){ DH_GL_OP_GET_INTEGERV, 0, 16 }; memcpy(tp, &h, 8); memcpy(tp + 8, gi, 8);
	CHECK(dh_gl_submit(conn, ctx, tp, 16, rep, 64, NULL) == DH_E_INVAL, "getintegerv array pname");
	/* GET_STRING(0) returns NULL safely with len=0 */
	uint32_t gs = 0, rlen = 99;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_GET_STRING, 0, 12 }; memcpy(tp, &h, 8); memcpy(tp + 8, &gs, 4);
	CHECK(dh_gl_submit(conn, ctx, tp, 12, rep, 64, &rlen) == DH_OK && rlen == 4, "get_string(0)");
	/* unallocated Core32 buffer ID must not pass EBO check */
	uint32_t bad_ebo[2] = { GL_ELEMENT_ARRAY_BUFFER, 99999 };
	uint8_t mix[40];
	h = (dh_gl_cmd_hdr){ DH_GL_OP_BIND_BUFFER, 0, 16 }; memcpy(mix, &h, 8); memcpy(mix + 8, bad_ebo, 8);
	h = (dh_gl_cmd_hdr){ DH_GL_OP_DRAW_ELEMENTS, 0, 24 };
	uint32_t de_bad[4] = { GL_TRIANGLES, 3, GL_UNSIGNED_SHORT, 0 };
	memcpy(mix + 16, &h, 8); memcpy(mix + 24, de_bad, 16);
	CHECK(dh_gl_submit(conn, ctx, mix, 40, NULL, 0, NULL) == DH_E_INVAL, "unallocated ebo drawelements");
	/* VAO switch clears real EBO binding */
	uint32_t gen2[1] = { 2 }, gen1[1] = { 1 }, ids[3] = { 0 };
	h = (dh_gl_cmd_hdr){ DH_GL_OP_GEN_VAOS, 0, 12 }; memcpy(mix, &h, 8); memcpy(mix + 8, gen2, 4);
	h = (dh_gl_cmd_hdr){ DH_GL_OP_GEN_BUFFERS, 0, 12 }; memcpy(mix + 12, &h, 8); memcpy(mix + 20, gen1, 4);
	CHECK(dh_gl_submit(conn, ctx, mix, 24, ids, 12, &rlen) == DH_OK && rlen == 12, "gen vaos+ebo");
	uint8_t vsw[64]; uint32_t vp = 0;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_BIND_VAO, 0, 12 }; memcpy(vsw + vp, &h, 8); memcpy(vsw + vp + 8, &ids[0], 4); vp += 12;
	uint32_t eb_ok[2] = { GL_ELEMENT_ARRAY_BUFFER, ids[2] };
	h = (dh_gl_cmd_hdr){ DH_GL_OP_BIND_BUFFER, 0, 16 }; memcpy(vsw + vp, &h, 8); memcpy(vsw + vp + 8, eb_ok, 8); vp += 16;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_BIND_VAO, 0, 12 }; memcpy(vsw + vp, &h, 8); memcpy(vsw + vp + 8, &ids[1], 4); vp += 12;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_DRAW_ELEMENTS, 0, 24 }; memcpy(vsw + vp, &h, 8); memcpy(vsw + vp + 8, de_bad, 16); vp += 24;
	CHECK(dh_gl_submit(conn, ctx, vsw, vp, NULL, 0, NULL) == DH_E_INVAL, "vao switch clears ebo");
	/* deleting currently bound FBO rebinds backing FBO */
	uint32_t fb_id = 0, fb_del[2] = { 1, 0 }, cur_fb = 0;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_GEN_FBOS, 0, 12 }; memcpy(tp, &h, 8); memcpy(tp + 8, gen1, 4);
	CHECK(dh_gl_submit(conn, ctx, tp, 12, &fb_id, 4, &rlen) == DH_OK && rlen == 4 && fb_id != 0, "gen fbo");
	fb_del[1] = fb_id;
	uint32_t bf[2] = { GL_FRAMEBUFFER, fb_id };
	vp = 0;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_BIND_FBO, 0, 16 }; memcpy(vsw + vp, &h, 8); memcpy(vsw + vp + 8, bf, 8); vp += 16;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_DELETE_FBOS, 0, 16 }; memcpy(vsw + vp, &h, 8); memcpy(vsw + vp + 8, fb_del, 8); vp += 16;
	uint32_t qfb[2] = { GL_FRAMEBUFFER_BINDING, 1 }, fbst = 0;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_GET_INTEGERV, 0, 16 }; memcpy(vsw + vp, &h, 8); memcpy(vsw + vp + 8, qfb, 8); vp += 16;
	CHECK(dh_gl_submit(conn, ctx, vsw, vp, &cur_fb, 4, &rlen) == DH_OK && rlen == 4 && cur_fb == 0, "delete bound fbo reports default 0");
	uint32_t chk_fb = GL_FRAMEBUFFER;
	h = (dh_gl_cmd_hdr){ DH_GL_OP_CHECK_FBO, 0, 12 }; memcpy(tp, &h, 8); memcpy(tp + 8, &chk_fb, 4);
	CHECK(dh_gl_submit(conn, ctx, tp, 12, &fbst, 4, &rlen) == DH_OK && rlen == 4 && fbst == GL_FRAMEBUFFER_COMPLETE, "backing fbo complete");
	h = (dh_gl_cmd_hdr){ DH_GL_OP_PIXEL_STOREI, 0, 16 };
	uint32_t ps[2] = { GL_UNPACK_ROW_LENGTH, 16 }; memcpy(tp, &h, 8); memcpy(tp + 8, ps, 8);
	CHECK(dh_gl_submit(conn, ctx, tp, 16, NULL, 0, NULL) == DH_E_INVAL, "disallowed pixelstorei");
	h = (dh_gl_cmd_hdr){ DH_GL_OP_DRAW_ELEMENTS, 0, 24 };
	uint32_t de[4] = { GL_TRIANGLES, 3, GL_UNSIGNED_SHORT, 0 }; memcpy(tp, &h, 8); memcpy(tp + 8, de, 16);
	CHECK(dh_gl_submit(conn, ctx, tp, 24, NULL, 0, NULL) == DH_E_INVAL, "drawelements without ebo");
	CHECK(dh_gl_submit(conn, ctx, pkt, 3, NULL, 0, NULL) == DH_E_INVAL, "unaligned cmd_bytes");
	CHECK(dh_gl_destroy(conn, ctx) == DH_OK, "hostile destroy");
	printf("gl_cube_test: hostile checks OK\n");
}

int main(int argc, char **argv)
{
	CHECK(argc == 3, "usage: gl_cube_test legacy.bgra core.bgra");
	CHECK(dh_host_resolve() == DH_OK, "dh_host_resolve");
	uint32_t conn = 0, ver = 0, mode = 0;
	CHECK(dh_connect(DH_API_VERSION, DH_OFFSCREEN, &conn, &ver, &mode) == DH_OK, "dh_connect");
	test_legacy(conn, argv[1]);
	test_core(conn, argv[2]);
	test_hostile(conn);
	CHECK(dh_disconnect(conn) == DH_OK, "dh_disconnect");
	printf("gl_cube_test OK\n");
	return 0;
}
