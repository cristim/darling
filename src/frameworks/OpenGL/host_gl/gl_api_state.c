/* SPDX-License-Identifier: GPL-3.0-only */
/* DARLING_HOST_GL state, viewport, legacy 2.1 matrix/immediate, buffer, VAO, draw, and query entry points. */
#include "dh_host_gl.h"
#include <stdlib.h>
#include <string.h>

#define CUR() CGLContextObj ctx = dh_gl_ctx_current(); if (!ctx) return
#define LOCK() pthread_mutex_lock(&ctx->lock)
#define UNLOCK() pthread_mutex_unlock(&ctx->lock)

void glViewport(GLint x, GLint y, GLsizei w, GLsizei h)
{
	CUR(); int32_t v[4] = { x, y, w, h }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_VIEWPORT, v, sizeof v); UNLOCK();
}
void glScissor(GLint x, GLint y, GLsizei w, GLsizei h)
{
	CUR(); int32_t v[4] = { x, y, w, h }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_SCISSOR, v, sizeof v); UNLOCK();
}
void glClearColor(GLclampf r, GLclampf g, GLclampf b, GLclampf a)
{
	CUR(); float v[4] = { r, g, b, a }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_CLEAR_COLOR, v, sizeof v); UNLOCK();
}
void glClear(GLbitfield mask) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_CLEAR, mask); UNLOCK(); }
void glEnable(GLenum cap) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_ENABLE, cap); UNLOCK(); }
void glDisable(GLenum cap) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_DISABLE, cap); UNLOCK(); }
void glBlendFunc(GLenum s, GLenum d) { CUR(); LOCK(); dh_gl_append_u32x2(ctx, DH_GL_OP_BLEND_FUNC, s, d); UNLOCK(); }
void glCullFace(GLenum m) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_CULL_FACE, m); UNLOCK(); }
void glDepthFunc(GLenum f) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_DEPTH_FUNC, f); UNLOCK(); }
void glDepthMask(GLboolean flag) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_DEPTH_MASK, flag != 0); UNLOCK(); }
void glColorMask(GLboolean r, GLboolean g, GLboolean b, GLboolean a)
{
	CUR(); uint32_t v[4] = { r != 0, g != 0, b != 0, a != 0 }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_COLOR_MASK, v, sizeof v); UNLOCK();
}
void glPixelStorei(GLenum pname, GLint param)
{
	CUR(); LOCK();
	if (pname != GL_UNPACK_ALIGNMENT && pname != GL_PACK_ALIGNMENT) { dh_gl_set_err(ctx, GL_INVALID_ENUM); UNLOCK(); return; }
	if (param != 1 && param != 2 && param != 4 && param != 8) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	if (pname == GL_UNPACK_ALIGNMENT) ctx->unpack_align = (uint32_t)param;
	else ctx->pack_align = (uint32_t)param;
	uint32_t v[2] = { pname, (uint32_t)param };
	dh_gl_cmd_append(ctx, DH_GL_OP_PIXEL_STOREI, v, sizeof v);
	UNLOCK();
}
void glFlush(void) { CUR(); LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_FLUSH, NULL, 0); (void)dh_gl_cmd_flush(ctx); UNLOCK(); }
void glFinish(void) { CUR(); LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_FINISH, NULL, 0); (void)dh_gl_cmd_flush(ctx); UNLOCK(); }

/* Legacy OpenGL 2.1 matrix stack and immediate mode */
void glMatrixMode(GLenum mode) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_MATRIX_MODE, mode); UNLOCK(); }
void glLoadIdentity(void) { CUR(); LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_LOAD_IDENTITY, NULL, 0); UNLOCK(); }
void glLoadMatrixf(const GLfloat *m) { CUR(); if (!m) return; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_LOAD_MATRIXF, m, 64); UNLOCK(); }
void glMultMatrixf(const GLfloat *m) { CUR(); if (!m) return; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_MULT_MATRIXF, m, 64); UNLOCK(); }
void glPushMatrix(void) { CUR(); LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_PUSH_MATRIX, NULL, 0); UNLOCK(); }
void glPopMatrix(void) { CUR(); LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_POP_MATRIX, NULL, 0); UNLOCK(); }
void glOrtho(GLdouble l, GLdouble r, GLdouble b, GLdouble t, GLdouble n, GLdouble f)
{
	CUR(); double v[6] = { l, r, b, t, n, f }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_ORTHO, v, sizeof v); UNLOCK();
}
void glFrustum(GLdouble l, GLdouble r, GLdouble b, GLdouble t, GLdouble n, GLdouble f)
{
	CUR(); double v[6] = { l, r, b, t, n, f }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_FRUSTUM, v, sizeof v); UNLOCK();
}
void glTranslatef(GLfloat x, GLfloat y, GLfloat z)
{
	CUR(); float v[3] = { x, y, z }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_TRANSLATEF, v, sizeof v); UNLOCK();
}
void glRotatef(GLfloat a, GLfloat x, GLfloat y, GLfloat z)
{
	CUR(); float v[4] = { a, x, y, z }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_ROTATEF, v, sizeof v); UNLOCK();
}
void glScalef(GLfloat x, GLfloat y, GLfloat z)
{
	CUR(); float v[3] = { x, y, z }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_SCALEF, v, sizeof v); UNLOCK();
}
void glBegin(GLenum mode) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_BEGIN, mode); UNLOCK(); }
void glEnd(void) { CUR(); LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_END, NULL, 0); UNLOCK(); }
void glVertex2f(GLfloat x, GLfloat y) { glVertex3f(x, y, 0.0f); }
void glVertex3f(GLfloat x, GLfloat y, GLfloat z)
{
	CUR(); float v[3] = { x, y, z }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_VERTEX3F, v, sizeof v); UNLOCK();
}
void glColor3f(GLfloat r, GLfloat g, GLfloat b) { glColor4f(r, g, b, 1.0f); }
void glColor4f(GLfloat r, GLfloat g, GLfloat b, GLfloat a)
{
	CUR(); float v[4] = { r, g, b, a }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_COLOR4F, v, sizeof v); UNLOCK();
}
void glNormal3f(GLfloat x, GLfloat y, GLfloat z)
{
	CUR(); float v[3] = { x, y, z }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_NORMAL3F, v, sizeof v); UNLOCK();
}
void glTexCoord2f(GLfloat s, GLfloat t)
{
	CUR(); float v[2] = { s, t }; LOCK(); dh_gl_cmd_append(ctx, DH_GL_OP_TEXCOORD2F, v, sizeof v); UNLOCK();
}

/* Chunked gen/delete helpers shared across buffers, VAOs, textures, FBOs, and RBOs. */
static void gen_ids(uint16_t op, GLsizei n, GLuint *ids)
{
	CUR(); LOCK();
	if (n < 0) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	if (!ids || n == 0) { UNLOCK(); return; }
	GLsizei done = 0;
	while (done < n) {
		uint32_t batch = (uint32_t)(n - done) > DH_GL_MAX_GEN_IDS ? DH_GL_MAX_GEN_IDS : (uint32_t)(n - done);
		uint32_t got = 0;
		if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_append_u32(ctx, op, batch) != 0 ||
		    dh_gl_cmd_sync(ctx, ids + done, batch * 4u, &got) != 0 || got != batch * 4u) {
			memset(ids + done, 0, (size_t)(n - done) * 4u);
			dh_gl_set_err(ctx, GL_INVALID_OPERATION);
			break;
		}
		done += (GLsizei)batch;
	}
	UNLOCK();
}

static void del_ids(uint16_t op, GLsizei n, const GLuint *ids)
{
	CUR(); LOCK();
	if (n < 0) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	if (!ids || n == 0) { UNLOCK(); return; }
	GLsizei done = 0;
	while (done < n) {
		uint32_t batch = (uint32_t)(n - done) > DH_GL_MAX_GEN_IDS ? DH_GL_MAX_GEN_IDS : (uint32_t)(n - done);
		uint8_t tmp[4 + DH_GL_MAX_GEN_IDS * 4u];
		dh_gl_pack_u32(tmp, batch);
		memcpy(tmp + 4, ids + done, (size_t)batch * 4u);
		if (dh_gl_cmd_append(ctx, op, tmp, 4u + batch * 4u) != 0) break;
		done += (GLsizei)batch;
	}
	UNLOCK();
}

void dh_gl_gen_ids_pub(uint16_t op, GLsizei n, GLuint *ids) { gen_ids(op, n, ids); }
void dh_gl_del_ids_pub(uint16_t op, GLsizei n, const GLuint *ids) { del_ids(op, n, ids); }

/* Buffers and VAOs */
void glGenBuffers(GLsizei n, GLuint *ids) { gen_ids(DH_GL_OP_GEN_BUFFERS, n, ids); }
void glDeleteBuffers(GLsizei n, const GLuint *ids) { del_ids(DH_GL_OP_DELETE_BUFFERS, n, ids); }
void glBindBuffer(GLenum target, GLuint buf) { CUR(); LOCK(); dh_gl_append_u32x2(ctx, DH_GL_OP_BIND_BUFFER, target, buf); UNLOCK(); }

static void append_buf_subdata_chunked(CGLContextObj ctx, GLenum target, uint32_t off, uint32_t sz, const uint8_t *data)
{
	uint32_t done = 0;
	while (done < sz) {
		uint32_t n = sz - done > DH_GL_UPLOAD_CHUNK ? DH_GL_UPLOAD_CHUNK : sz - done;
		uint8_t *buf = malloc(12u + n);
		if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); return; }
		uint32_t hdr[3] = { target, off + done, n };
		memcpy(buf, hdr, 12);
		memcpy(buf + 12, data + done, n);
		int rc = dh_gl_cmd_append(ctx, DH_GL_OP_BUFFER_SUB_DATA, buf, 12u + n);
		free(buf);
		if (rc != 0) return;
		done += n;
	}
}

void glBufferData(GLenum target, GLsizeiptr size, const void *data, GLenum usage)
{
	CUR(); LOCK();
	if (size < 0 || (uint64_t)size > DH_GL_MAX_BUF_BYTES) {
		dh_gl_set_err(ctx, size < 0 ? GL_INVALID_VALUE : GL_OUT_OF_MEMORY);
		UNLOCK(); return;
	}
	uint32_t sz = (uint32_t)size;
	uint32_t cmax = ctx->cmd_max ? ctx->cmd_max : DH_GL_CMD_DEFAULT;
	if (!data || sz == 0 || (uint64_t)16u + sz > cmax - 64u) {
		uint32_t hdr[4] = { target, sz, usage, 0 };
		if (dh_gl_cmd_append(ctx, DH_GL_OP_BUFFER_DATA, hdr, 16) == 0 && data && sz)
			append_buf_subdata_chunked(ctx, target, 0, sz, (const uint8_t *)data);
		UNLOCK(); return;
	}
	uint8_t *buf = malloc(16u + sz);
	if (!buf) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	uint32_t hdr[4] = { target, sz, usage, 1u };
	memcpy(buf, hdr, 16);
	memcpy(buf + 16, data, sz);
	dh_gl_cmd_append(ctx, DH_GL_OP_BUFFER_DATA, buf, 16u + sz);
	free(buf);
	UNLOCK();
}

void glBufferSubData(GLenum target, GLintptr off, GLsizeiptr size, const void *data)
{
	CUR(); LOCK();
	if (off < 0 || size < 0 || (uint64_t)off > UINT32_MAX || (uint64_t)size > DH_GL_MAX_BUF_BYTES ||
	    (uint64_t)off + (uint64_t)size > UINT32_MAX) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	if (!size || !data) { UNLOCK(); return; }
	append_buf_subdata_chunked(ctx, target, (uint32_t)off, (uint32_t)size, (const uint8_t *)data);
	UNLOCK();
}

void glGenVertexArrays(GLsizei n, GLuint *ids) { gen_ids(DH_GL_OP_GEN_VAOS, n, ids); }
void glGenVertexArraysAPPLE(GLsizei n, GLuint *ids) { gen_ids(DH_GL_OP_GEN_VAOS, n, ids); }
void glDeleteVertexArrays(GLsizei n, const GLuint *ids) { del_ids(DH_GL_OP_DELETE_VAOS, n, ids); }
void glDeleteVertexArraysAPPLE(GLsizei n, const GLuint *ids) { del_ids(DH_GL_OP_DELETE_VAOS, n, ids); }
void glBindVertexArray(GLuint vao) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_BIND_VAO, vao); UNLOCK(); }
void glBindVertexArrayAPPLE(GLuint vao) { glBindVertexArray(vao); }
void glEnableVertexAttribArray(GLuint index) { CUR(); LOCK(); dh_gl_append_u32(ctx, DH_GL_OP_ENABLE_ATTRIB, index); UNLOCK(); }

void glVertexAttribPointer(GLuint index, GLint size, GLenum type, GLboolean norm, GLsizei stride, const void *ptr)
{
	CUR(); LOCK();
	uintptr_t off = (uintptr_t)ptr;
	if (stride < 0 || off > UINT32_MAX) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	/* Wire order matches gl_exec_core.m: u32 index, type, normalized, stride, offset; i32 size. */
	uint32_t pay[6] = { index, type, norm != 0, (uint32_t)stride, (uint32_t)off, (uint32_t)size };
	dh_gl_cmd_append(ctx, DH_GL_OP_ATTRIB_PTR, pay, sizeof pay);
	UNLOCK();
}

/* Draws and queries */
void glDrawArrays(GLenum mode, GLint first, GLsizei count)
{
	CUR(); LOCK();
	if (first < 0 || count < 0 || (uint32_t)count > DH_GL_MAX_VERTICES) { dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return; }
	int32_t pay[3] = { (int32_t)mode, first, count };
	dh_gl_cmd_append(ctx, DH_GL_OP_DRAW_ARRAYS, pay, sizeof pay);
	UNLOCK();
}

void glDrawElements(GLenum mode, GLsizei count, GLenum type, const void *indices)
{
	CUR(); LOCK();
	uintptr_t off = (uintptr_t)indices;
	if (count < 0 || (uint32_t)count > DH_GL_MAX_VERTICES || off > UINT32_MAX) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	uint32_t pay[4] = { mode, (uint32_t)count, type, (uint32_t)off };
	dh_gl_cmd_append(ctx, DH_GL_OP_DRAW_ELEMENTS, pay, sizeof pay);
	UNLOCK();
}

GLenum glGetError(void)
{
	CGLContextObj ctx = dh_gl_ctx_current();
	if (!ctx) return GL_NO_ERROR;
	LOCK();
	if (ctx->local_error != GL_NO_ERROR) {
		GLenum e = ctx->local_error; ctx->local_error = GL_NO_ERROR; UNLOCK(); return e;
	}
	uint32_t err = GL_NO_ERROR, got = 0;
	if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_cmd_append(ctx, DH_GL_OP_GET_ERROR, NULL, 0) != 0 ||
	    dh_gl_cmd_sync(ctx, &err, 4, &got) != 0 || got != 4) {
		err = GL_INVALID_OPERATION;
	}
	UNLOCK();
	return (GLenum)err;
}

static char **string_slot(CGLContextObj ctx, GLenum name)
{
	switch (name) {
	case GL_VENDOR: return &ctx->str_vendor;
	case GL_RENDERER: return &ctx->str_renderer;
	case GL_VERSION: return &ctx->str_version;
	case GL_SHADING_LANGUAGE_VERSION: return &ctx->str_glsl;
	case GL_EXTENSIONS: return &ctx->str_ext;
	default: return NULL;
	}
}

const GLubyte *glGetString(GLenum name)
{
	CGLContextObj ctx = dh_gl_ctx_current();
	if (!ctx) return NULL;
	LOCK();
	char **slot = string_slot(ctx, name);
	if (!slot) { dh_gl_set_err(ctx, GL_INVALID_ENUM); UNLOCK(); return NULL; }
	if (*slot) { const GLubyte *s = (const GLubyte *)*slot; UNLOCK(); return s; }
	uint8_t rep[4 + DH_GL_MAX_STR];
	uint32_t got = 0, len = 0;
	if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_append_u32(ctx, DH_GL_OP_GET_STRING, name) != 0 ||
	    dh_gl_cmd_sync(ctx, rep, sizeof rep, &got) != 0 || got < 4) {
		UNLOCK(); return NULL;
	}
	memcpy(&len, rep, 4);
	if (len > DH_GL_MAX_STR || got < 4 + len) { UNLOCK(); return NULL; }
	char *copy = malloc((size_t)len + 1u);
	if (!copy) { UNLOCK(); return NULL; }
	if (len) memcpy(copy, rep + 4, len);
	copy[len] = '\0';
	*slot = copy;
	UNLOCK();
	return (const GLubyte *)copy;
}

static uint32_t integerv_count(GLenum pname)
{
	switch (pname) {
	case GL_VIEWPORT: case GL_SCISSOR_BOX: case GL_COLOR_WRITEMASK: return 4;
	case GL_MAX_VIEWPORT_DIMS: return 2;
	case 0x821Bu: case 0x821Cu: case 0x821Du: case 0x85B5u:
	case GL_MAX_TEXTURE_SIZE: case GL_MAX_3D_TEXTURE_SIZE: case GL_MAX_CUBE_MAP_TEXTURE_SIZE:
	case GL_MAX_RENDERBUFFER_SIZE: case GL_MAX_VERTEX_ATTRIBS: case GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS:
	case GL_MAX_TEXTURE_IMAGE_UNITS: case GL_MAX_VERTEX_TEXTURE_IMAGE_UNITS: case GL_MAX_COLOR_ATTACHMENTS:
	case GL_MAX_DRAW_BUFFERS: case GL_PACK_ALIGNMENT: case GL_UNPACK_ALIGNMENT: case GL_CURRENT_PROGRAM:
	case GL_ARRAY_BUFFER_BINDING: case GL_ELEMENT_ARRAY_BUFFER_BINDING: case GL_FRAMEBUFFER_BINDING:
	case GL_READ_FRAMEBUFFER_BINDING: case GL_RENDERBUFFER_BINDING: case GL_TEXTURE_BINDING_2D:
	case GL_ACTIVE_TEXTURE: case GL_DEPTH_WRITEMASK:
		return 1;
	default: return 0;
	}
}

void glGetIntegerv(GLenum pname, GLint *params)
{
	CUR(); if (!params) return;
	LOCK();
	uint32_t cnt = integerv_count(pname);
	if (!cnt) { *params = 0; dh_gl_set_err(ctx, GL_INVALID_ENUM); UNLOCK(); return; }
	uint32_t got = 0;
	uint32_t pay[2] = { pname, cnt };
	if (dh_gl_cmd_flush(ctx) != 0 || dh_gl_cmd_append(ctx, DH_GL_OP_GET_INTEGERV, pay, sizeof pay) != 0 ||
	    dh_gl_cmd_sync(ctx, params, cnt * 4u, &got) != 0 || got != cnt * 4u) {
		memset(params, 0, (size_t)cnt * 4u);
	}
	UNLOCK();
}

void glReadPixels(GLint x, GLint y, GLsizei w, GLsizei h, GLenum fmt, GLenum type, void *pixels)
{
	CUR(); if (!pixels) return;
	LOCK();
	uint64_t need = 0;
	if (w < 0 || h < 0 || (uint32_t)w > DH_GL_MAX_DIM || (uint32_t)h > DH_GL_MAX_DIM ||
	    !dh_gl_pixel_bytes(fmt, type, (uint32_t)w, (uint32_t)h, 1, ctx->pack_align, &need) ||
	    need > DH_GL_REPLY_BYTES - 4u) {
		dh_gl_set_err(ctx, GL_INVALID_VALUE); UNLOCK(); return;
	}
	if (w == 0 || h == 0) { UNLOCK(); return; }
	uint32_t cap = 4u + (uint32_t)need, got = 0, len = 0;
	uint8_t *rep = malloc(cap);
	if (!rep) { dh_gl_set_err(ctx, GL_OUT_OF_MEMORY); UNLOCK(); return; }
	int32_t pay[7] = { x, y, w, h, (int32_t)fmt, (int32_t)type, (int32_t)need };
	if (dh_gl_cmd_flush(ctx) == 0 && dh_gl_cmd_append(ctx, DH_GL_OP_READ_PIXELS, pay, sizeof pay) == 0 &&
	    dh_gl_cmd_sync(ctx, rep, cap, &got) == 0 && got >= 4) {
		memcpy(&len, rep, 4);
		if (len <= need && got == 4u + len) memcpy(pixels, rep + 4, len);
	}
	free(rep);
	UNLOCK();
}
