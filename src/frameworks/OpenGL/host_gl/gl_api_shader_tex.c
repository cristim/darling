/* SPDX-License-Identifier: GPL-3.0-only */
/* DARLING_HOST_GL shaders, programs, uniforms, textures, FBOs, and RBOs (incl. *EXT aliases). */
#include "dh_host_gl.h"
#include <stdlib.h>
#include <string.h>

#define CUR() CGLContextObj ctx = dh_gl_ctx_current(); if (!ctx) return
#define CUR_RET(v) CGLContextObj ctx = dh_gl_ctx_current(); if (!ctx) return (v)
#define LOCK() pthread_mutex_lock(&ctx->lock)
#define UNLOCK() pthread_mutex_unlock(&ctx->lock)

extern void dh_gl_gen_ids_pub(uint16_t op, GLsizei n, GLuint *ids);
extern void dh_gl_del_ids_pub(uint16_t op, GLsizei n, const GLuint *ids);

/* Shaders & programs */
GLuint glCreateShader(GLenum type)
{
	CUR_RET(0); LOCK();
	uint32_t id = 0, got = 0;
	if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_append_u32(ctx, DH_GL_OP_CREATE_SHADER, type) != 0 ||
	    dh_gl_cmd_sync(ctx, &id, 4, &got) != 0 || got != 4) id = 0;
	UNLOCK(); return id;
}

void glDeleteShader(GLuint s) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_DELETE_SHADER, s); UNLOCK(); }

void glShaderSource(GLuint s, GLsizei count, const GLchar *const *strings, const GLint *lengths)
{
	CUR(); LOCK();
	if (count < 0 || !strings) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	uint64_t total = 0;
	for (GLsizei i = 0; i < count; i++) {
		if (!strings[i]) continue;
		size_t n = (lengths && lengths[i] >= 0) ? (size_t)lengths[i] : strlen(strings[i]);
		if (n > DH_GL_MAX_LOG - total) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
		total += n;
	}
	uint8_t *buf = malloc(8u + (size_t)total);
	if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t hdr[2] = { s, (uint32_t)total };
	memcpy(buf, hdr, 8);
	size_t off = 8;
	for (GLsizei i = 0; i < count; i++) {
		if (!strings[i]) continue;
		size_t n = (lengths && lengths[i] >= 0) ? (size_t)lengths[i] : strlen(strings[i]);
		if (n) { memcpy(buf + off, strings[i], n); off += n; }
	}
	dh_gl_cmd_append(ctx, DH_GL_OP_SHADER_SOURCE, buf, (uint32_t)off);
	free(buf);
	UNLOCK();
}

void glCompileShader(GLuint s) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_COMPILE_SHADER, s); UNLOCK(); }

static void get_obj_iv(uint16_t op, GLuint obj, GLenum pname, GLint *params)
{
	CUR(); if (!params) return;
	LOCK();
	int32_t val = 0; uint32_t got = 0;
	if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_append_u32x2(ctx, op, obj, pname) != 0 ||
	    dh_gl_cmd_sync(ctx, &val, 4, &got) != 0 || got != 4) val = 0;
	*params = val;
	UNLOCK();
}

static void get_obj_log(uint16_t op, GLuint obj, GLsizei max_len, GLsizei *out_len, GLchar *log)
{
	CUR(); LOCK();
	if (max_len < 0) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	if (out_len) *out_len = 0;
	if (!max_len || !log) { UNLOCK(); return; }
	uint32_t ask = (uint32_t)max_len > DH_GL_MAX_LOG ? DH_GL_MAX_LOG : (uint32_t)max_len;
	uint8_t *rep = malloc(4u + ask);
	if (!rep) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t got = 0, len = 0;
	if (dh_gl_cmd_flush(ctx) == 0 && dh_gl_append_u32x2(ctx, op, obj, ask) == 0 &&
	    dh_gl_cmd_sync(ctx, rep, 4u + ask, &got) == 0 && got >= 4) {
		memcpy(&len, rep, 4);
		if (len > ask) len = ask;
		if (got >= 4 + len) {
			uint32_t cp = len < (uint32_t)max_len ? len : (uint32_t)max_len - 1u;
			if (cp) memcpy(log, rep + 4, cp);
			log[cp] = '\0';
			if (out_len) *out_len = (GLsizei)cp;
		}
	}
	free(rep);
	UNLOCK();
}

void glGetShaderiv(GLuint s, GLenum pname, GLint *p) { get_obj_iv(DH_GL_OP_GET_SHADER_IV, s, pname, p); }
void glGetShaderInfoLog(GLuint s, GLsizei m, GLsizei *l, GLchar *buf) { get_obj_log(DH_GL_OP_GET_SHADER_LOG, s, m, l, buf); }

GLuint glCreateProgram(void)
{
	CUR_RET(0); LOCK();
	uint32_t id = 0, got = 0;
	if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_cmd_append(ctx, DH_GL_OP_CREATE_PROGRAM, NULL, 0) != 0 ||
	    dh_gl_cmd_sync(ctx, &id, 4, &got) != 0 || got != 4) id = 0;
	UNLOCK(); return id;
}

void glDeleteProgram(GLuint p) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_DELETE_PROGRAM, p); UNLOCK(); }
void glAttachShader(GLuint p, GLuint s) { CUR(); LOCK(); dh_gl_append_u32x2(ctx, DH_GL_OP_ATTACH_SHADER, p, s); UNLOCK(); }

void glBindAttribLocation(GLuint p, GLuint idx, const GLchar *name)
{
	CUR(); if (!name) return;
	LOCK();
	size_t nl = strlen(name);
	if (nl >= DH_GL_MAX_STR) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	uint8_t buf[12 + DH_GL_MAX_STR];
	uint32_t hdr[3] = { p, idx, (uint32_t)nl };
	memcpy(buf, hdr, 12);
	if (nl) memcpy(buf + 12, name, nl);
	dh_gl_cmd_append(ctx, DH_GL_OP_BIND_ATTRIB_LOC, buf, 12u + (uint32_t)nl);
	UNLOCK();
}

void glLinkProgram(GLuint p) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_LINK_PROGRAM, p); UNLOCK(); }
void glUseProgram(GLuint p) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_USE_PROGRAM, p); UNLOCK(); }
void glGetProgramiv(GLuint p, GLenum pname, GLint *params) { get_obj_iv(DH_GL_OP_GET_PROGRAM_IV, p, pname, params); }
void glGetProgramInfoLog(GLuint p, GLsizei m, GLsizei *l, GLchar *buf) { get_obj_log(DH_GL_OP_GET_PROGRAM_LOG, p, m, l, buf); }

GLint glGetUniformLocation(GLuint p, const GLchar *name)
{
	CUR_RET(-1); if (!name) return -1;
	LOCK();
	size_t nl = strlen(name);
	if (nl >= DH_GL_MAX_STR) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return -1; }
	uint8_t buf[8 + DH_GL_MAX_STR];
	uint32_t hdr[2] = { p, (uint32_t)nl };
	memcpy(buf, hdr, 8);
	if (nl) memcpy(buf + 8, name, nl);
	int32_t loc = -1; uint32_t got = 0;
	if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_cmd_append(ctx, DH_GL_OP_GET_UNIFORM_LOC, buf, 8u + (uint32_t)nl) != 0 ||
	    dh_gl_cmd_sync(ctx, &loc, 4, &got) != 0 || got != 4) loc = -1;
	UNLOCK(); return loc;
}

void glUniform1iv(GLint loc, GLsizei count, const GLint *val)
{
	CUR(); LOCK();
	if (count < 0 || (uint64_t)count * 4u > DH_GL_CMD_DEFAULT - 32u) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	if (!count || !val) { UNLOCK(); return; }
	uint32_t bytes = (uint32_t)count * 4u;
	uint8_t *buf = malloc(8u + bytes);
	if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t hdr[2] = { (uint32_t)loc, (uint32_t)count };
	memcpy(buf, hdr, 8); memcpy(buf + 8, val, bytes);
	dh_gl_cmd_append(ctx, DH_GL_OP_UNIFORM_1IV, buf, 8u + bytes);
	free(buf); UNLOCK();
}
void glUniform1i(GLint loc, GLint v0) { glUniform1iv(loc, 1, &v0); }

void glUniform4fv(GLint loc, GLsizei count, const GLfloat *val)
{
	CUR(); LOCK();
	if (count < 0 || (uint64_t)count * 16u > DH_GL_CMD_DEFAULT - 32u) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	if (!count || !val) { UNLOCK(); return; }
	uint32_t bytes = (uint32_t)count * 16u;
	uint8_t *buf = malloc(8u + bytes);
	if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t hdr[2] = { (uint32_t)loc, (uint32_t)count };
	memcpy(buf, hdr, 8); memcpy(buf + 8, val, bytes);
	dh_gl_cmd_append(ctx, DH_GL_OP_UNIFORM_4FV, buf, 8u + bytes);
	free(buf); UNLOCK();
}
void glUniform4f(GLint loc, GLfloat x, GLfloat y, GLfloat z, GLfloat w) { GLfloat v[4] = { x, y, z, w }; glUniform4fv(loc, 1, v); }

void glUniformMatrix4fv(GLint loc, GLsizei count, GLboolean transpose, const GLfloat *val)
{
	CUR(); LOCK();
	if (count < 0 || (uint64_t)count * 64u > DH_GL_CMD_DEFAULT - 32u) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	if (!count || !val) { UNLOCK(); return; }
	uint32_t bytes = (uint32_t)count * 64u;
	uint8_t *buf = malloc(12u + bytes);
	if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t hdr[3] = { (uint32_t)loc, (uint32_t)count, transpose != 0 };
	memcpy(buf, hdr, 12); memcpy(buf + 12, val, bytes);
	dh_gl_cmd_append(ctx, DH_GL_OP_UNIFORM_MAT4FV, buf, 12u + bytes);
	free(buf); UNLOCK();
}

void glGetProgramBinary(GLuint prog, GLsizei bufSize, GLsizei *length, GLenum *fmt, void *bin)
{
	(void)prog; (void)bufSize; (void)fmt; (void)bin;
	if (length) *length = 0;
	CUR(); LOCK();
	/* macOS OpenGL <= 4.1 lacks ARB_get_program_binary; report locally without poisoning the stream. */
	dh_gl_set_err(ctx, GL_INVALID_OPERATION);
	UNLOCK();
}

void glProgramBinary(GLuint prog, GLenum fmt, const void *bin, GLsizei len)
{
	(void)prog; (void)fmt; (void)bin; (void)len;
	CUR(); LOCK();
	dh_gl_set_err(ctx, GL_INVALID_OPERATION);
	UNLOCK();
}

/* Textures */
void glActiveTexture(GLenum unit) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_ACTIVE_TEXTURE, unit); UNLOCK(); }
void glGenTextures(GLsizei n, GLuint *ids) { dh_gl_gen_ids_pub(DH_GL_OP_GEN_TEXTURES, n, ids); }
void glDeleteTextures(GLsizei n, const GLuint *ids) { dh_gl_del_ids_pub(DH_GL_OP_DELETE_TEXTURES, n, ids); }
void glBindTexture(GLenum target, GLuint tex) { CUR(); LOCK(); dh_gl_append_u32x2(ctx, DH_GL_OP_BIND_TEXTURE, target, tex); UNLOCK(); }

void glTexParameteri(GLenum target, GLenum pname, GLint param)
{
	CUR(); uint32_t pay[3] = { target, pname, (uint32_t)param };
	LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_TEX_PARAM_I, pay, sizeof pay); UNLOCK();
}

static void append_tex_sub_chunked(CGLContextObj ctx, GLenum target, GLint level, GLint x, GLint y,
                                   GLsizei w, GLsizei h, GLenum fmt, GLenum type, const uint8_t *pixels)
{
	uint64_t raw = 0, stride = 0;
	if (!dh_gl_pixel_row_info(fmt, type, (uint32_t)w, ctx->unpack_align, &raw, &stride) || !h) return;
	if (stride > DH_GL_UPLOAD_CHUNK) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); return; }
	GLsizei max_rows = stride ? (GLsizei)(DH_GL_UPLOAD_CHUNK / stride) : h;
	if (max_rows < 1) max_rows = 1;
	GLsizei done = 0;
	while (done < h) {
		GLsizei rows = h - done > max_rows ? max_rows : h - done;
		uint64_t len64 = (uint64_t)(rows - 1) * stride + raw;
		uint32_t len = (uint32_t)len64;
		uint8_t *buf = malloc(36u + len);
		if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); return; }
		uint32_t hdr[9] = { target, (uint32_t)level, (uint32_t)x, (uint32_t)(y + done),
		                    (uint32_t)w, (uint32_t)rows, fmt, type, len };
		memcpy(buf, hdr, 36);
		if (len) memcpy(buf + 36, pixels + (size_t)done * (size_t)stride, len);
		int rc = dh_gl_cmd_append(ctx, DH_GL_OP_TEX_SUB_IMAGE_2D, buf, 36u + len);
		free(buf);
		if (rc != 0) return;
		done += rows;
	}
}

void glTexImage2D(GLenum target, GLint level, GLint ifmt, GLsizei w, GLsizei h, GLint border, GLenum fmt, GLenum type, const void *pixels)
{
	(void)border; CUR(); LOCK();
	if (w < 0 || h < 0 || (uint32_t)w > DH_GL_MAX_TEX_DIM || (uint32_t)h > DH_GL_MAX_TEX_DIM) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	uint64_t need = 0;
	if (pixels && (!dh_gl_pixel_bytes(fmt, type, (uint32_t)w, (uint32_t)h, 1, ctx->unpack_align, &need) || need > DH_GL_MAX_TEX_BYTES)) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	uint32_t cmax = ctx->cmd_max ? ctx->cmd_max : DH_GL_CMD_DEFAULT;
	if (!pixels || need == 0 || 32u + need > cmax - 64u) {
		uint32_t hdr[8] = { target, (uint32_t)level, (uint32_t)ifmt, (uint32_t)w, (uint32_t)h, fmt, type, 0u };
		if (dh_gl_cmd_append(ctx, DH_GL_OP_TEX_IMAGE_2D, hdr, 32) == 0 && pixels && need)
			append_tex_sub_chunked(ctx, target, level, 0, 0, w, h, fmt, type, (const uint8_t *)pixels);
		UNLOCK(); return;
	}
	uint32_t len = (uint32_t)need;
	uint8_t *buf = malloc(32u + len);
	if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t hdr[8] = { target, (uint32_t)level, (uint32_t)ifmt, (uint32_t)w, (uint32_t)h, fmt, type, len };
	memcpy(buf, hdr, 32); memcpy(buf + 32, pixels, len);
	dh_gl_cmd_append(ctx, DH_GL_OP_TEX_IMAGE_2D, buf, 32u + len);
	free(buf); UNLOCK();
}

void glTexSubImage2D(GLenum target, GLint level, GLint x, GLint y, GLsizei w, GLsizei h, GLenum fmt, GLenum type, const void *pixels)
{
	CUR(); if (!pixels) return;
	LOCK();
	if (w < 0 || h < 0 || (uint32_t)w > DH_GL_MAX_TEX_DIM || (uint32_t)h > DH_GL_MAX_TEX_DIM) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	uint64_t need = 0;
	if (!dh_gl_pixel_bytes(fmt, type, (uint32_t)w, (uint32_t)h, 1, ctx->unpack_align, &need) || need > DH_GL_MAX_TEX_BYTES) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	if (need == 0) { UNLOCK(); return; }
	uint32_t cmax = ctx->cmd_max ? ctx->cmd_max : DH_GL_CMD_DEFAULT;
	if (36u + need > cmax - 64u) {
		append_tex_sub_chunked(ctx, target, level, x, y, w, h, fmt, type, (const uint8_t *)pixels);
		UNLOCK(); return;
	}
	uint32_t len = (uint32_t)need;
	uint8_t *buf = malloc(36u + len);
	if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t hdr[9] = { target, (uint32_t)level, (uint32_t)x, (uint32_t)y, (uint32_t)w, (uint32_t)h, fmt, type, len };
	memcpy(buf, hdr, 36); memcpy(buf + 36, pixels, len);
	dh_gl_cmd_append(ctx, DH_GL_OP_TEX_SUB_IMAGE_2D, buf, 36u + len);
	free(buf); UNLOCK();
}

void glTexImage3D(GLenum target, GLint level, GLint ifmt, GLsizei w, GLsizei h, GLsizei d, GLint border, GLenum fmt, GLenum type, const void *pixels)
{
	(void)border; CUR(); LOCK();
	if (w < 0 || h < 0 || d < 0 || (uint32_t)w > DH_GL_MAX_TEX_DIM || (uint32_t)h > DH_GL_MAX_TEX_DIM || (uint32_t)d > DH_GL_MAX_TEX_DEPTH) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	uint64_t need = 0;
	if (pixels && (!dh_gl_pixel_bytes(fmt, type, (uint32_t)w, (uint32_t)h, (uint32_t)d, ctx->unpack_align, &need) || need > DH_GL_MAX_TEX_BYTES)) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	uint32_t cmax = ctx->cmd_max ? ctx->cmd_max : DH_GL_CMD_DEFAULT;
	if (pixels && 36u + need > cmax - 64u) {
		dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return;
	}
	uint32_t len = pixels ? (uint32_t)need : 0u;
	uint8_t *buf = malloc(36u + len);
	if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t hdr[9] = { target, (uint32_t)level, (uint32_t)ifmt, (uint32_t)w, (uint32_t)h, (uint32_t)d, fmt, type, len };
	memcpy(buf, hdr, 36); if (len) memcpy(buf + 36, pixels, len);
	dh_gl_cmd_append(ctx, DH_GL_OP_TEX_IMAGE_3D, buf, 36u + len);
	free(buf); UNLOCK();
}

void glCopyTexSubImage2D(GLenum target, GLint level, GLint xoff, GLint yoff, GLint x, GLint y, GLsizei w, GLsizei h)
{
	CUR(); int32_t pay[8] = { (int32_t)target, level, xoff, yoff, x, y, w, h };
	LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_COPY_TEX_SUB_2D, pay, sizeof pay); UNLOCK();
}
void glGenerateMipmap(GLenum target) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_GEN_MIPMAP, target); UNLOCK(); }

/* FBOs & RBOs + EXT aliases */
void glGenFramebuffers(GLsizei n, GLuint *ids) { dh_gl_gen_ids_pub(DH_GL_OP_GEN_FBOS, n, ids); }
void glDeleteFramebuffers(GLsizei n, const GLuint *ids) { dh_gl_del_ids_pub(DH_GL_OP_DELETE_FBOS, n, ids); }
void glBindFramebuffer(GLenum t, GLuint fb) { CUR(); LOCK(); dh_gl_append_u32x2(ctx, DH_GL_OP_BIND_FBO, t, fb); UNLOCK(); }
void glGenRenderbuffers(GLsizei n, GLuint *ids) { dh_gl_gen_ids_pub(DH_GL_OP_GEN_RBOS, n, ids); }
void glDeleteRenderbuffers(GLsizei n, const GLuint *ids) { dh_gl_del_ids_pub(DH_GL_OP_DELETE_RBOS, n, ids); }
void glBindRenderbuffer(GLenum t, GLuint rb) { CUR(); LOCK(); dh_gl_append_u32x2(ctx, DH_GL_OP_BIND_RBO, t, rb); UNLOCK(); }

void glRenderbufferStorage(GLenum t, GLenum ifmt, GLsizei w, GLsizei h)
{
	CUR(); LOCK();
	if (w < 0 || h < 0 || (uint32_t)w > DH_GL_MAX_TEX_DIM || (uint32_t)h > DH_GL_MAX_TEX_DIM) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	uint32_t pay[4] = { t, ifmt, (uint32_t)w, (uint32_t)h };
	dh_gl_cmd_append(ctx, DH_GL_OP_RBO_STORAGE, pay, sizeof pay); UNLOCK();
}
void glFramebufferRenderbuffer(GLenum t, GLenum a, GLenum rbt, GLuint rb)
{
	CUR(); uint32_t pay[4] = { t, a, rbt, rb };
	LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_FBO_RBO, pay, sizeof pay); UNLOCK();
}
void glFramebufferTexture2D(GLenum t, GLenum a, GLenum tt, GLuint tex, GLint lvl)
{
	CUR(); uint32_t pay[5] = { t, a, tt, tex, (uint32_t)lvl };
	LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_FBO_TEX_2D, pay, sizeof pay); UNLOCK();
}
GLenum glCheckFramebufferStatus(GLenum t)
{
	CUR_RET(0); LOCK();
	uint32_t st = 0, got = 0;
	if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_append_u32(ctx, DH_GL_OP_CHECK_FBO, t) != 0 ||
	    dh_gl_cmd_sync(ctx, &st, 4, &got) != 0 || got != 4) st = 0;
	UNLOCK(); return (GLenum)st;
}

void glGenFramebuffersEXT(GLsizei n, GLuint *ids) { glGenFramebuffers(n, ids); }
void glDeleteFramebuffersEXT(GLsizei n, const GLuint *ids) { glDeleteFramebuffers(n, ids); }
void glBindFramebufferEXT(GLenum t, GLuint fb) { glBindFramebuffer(t, fb); }
void glGenRenderbuffersEXT(GLsizei n, GLuint *ids) { glGenRenderbuffers(n, ids); }
void glDeleteRenderbuffersEXT(GLsizei n, const GLuint *ids) { glDeleteRenderbuffers(n, ids); }
void glBindRenderbufferEXT(GLenum t, GLuint rb) { glBindRenderbuffer(t, rb); }
void glRenderbufferStorageEXT(GLenum t, GLenum ifmt, GLsizei w, GLsizei h) { glRenderbufferStorage(t, ifmt, w, h); }
void glFramebufferRenderbufferEXT(GLenum t, GLenum a, GLenum rbt, GLuint rb) { glFramebufferRenderbuffer(t, a, rbt, rb); }
void glFramebufferTexture2DEXT(GLenum t, GLenum a, GLenum tt, GLuint tex, GLint lvl) { glFramebufferTexture2D(t, a, tt, tex, lvl); }
GLenum glCheckFramebufferStatusEXT(GLenum t) { return glCheckFramebufferStatus(t); }
