/* SPDX-License-Identifier: GPL-3.0-only */
/* Core 3.2/4.1 and OpenLara GL ops: buffers, VAOs, shaders, programs, uniforms, textures, FBOs/RBOs, draws, queries. */
#import <Foundation/Foundation.h>
#include <OpenGL/gl.h>
#include <OpenGL/glext.h>
/* macOS gl.h+glext.h expose Legacy and APPLE VAO entry points; declare Core 3.2 VAO calls explicitly. */
extern void glGenVertexArrays(GLsizei n, GLuint *arrays);
extern void glDeleteVertexArrays(GLsizei n, const GLuint *arrays);
extern void glBindVertexArray(GLuint array);
#include <stdlib.h>
#include <string.h>
#include "gl_internal.h"

#define GL_MAX_GEN_IDS 1024u

static int gl_buf_target_ok(uint32_t target)
{
	switch (target) {
	case GL_ARRAY_BUFFER:
	case GL_ELEMENT_ARRAY_BUFFER:
		return 1;
	default:
		return 0; /* blocks GL_PIXEL_PACK_BUFFER / GL_PIXEL_UNPACK_BUFFER */
	}
}

static uint32_t gl_integerv_max_count(uint32_t pname)
{
	switch (pname) {
	case GL_VIEWPORT:
	case GL_SCISSOR_BOX:
	case GL_COLOR_WRITEMASK:
		return 4;
	case GL_MAX_VIEWPORT_DIMS:
		return 2;
	case 0x821Bu: /* GL_MAJOR_VERSION */
	case 0x821Cu: /* GL_MINOR_VERSION */
	case 0x821Du: /* GL_NUM_EXTENSIONS */
	case 0x85B5u: /* GL_VERTEX_ARRAY_BINDING */
	case GL_MAX_TEXTURE_SIZE:
	case GL_MAX_3D_TEXTURE_SIZE:
	case GL_MAX_CUBE_MAP_TEXTURE_SIZE:
	case GL_MAX_RENDERBUFFER_SIZE:
	case GL_MAX_VERTEX_ATTRIBS:
	case GL_MAX_COMBINED_TEXTURE_IMAGE_UNITS:
	case GL_MAX_TEXTURE_IMAGE_UNITS:
	case GL_MAX_VERTEX_TEXTURE_IMAGE_UNITS:
	case GL_MAX_COLOR_ATTACHMENTS:
	case GL_MAX_DRAW_BUFFERS:
	case GL_PACK_ALIGNMENT:
	case GL_UNPACK_ALIGNMENT:
	case GL_CURRENT_PROGRAM:
	case GL_ARRAY_BUFFER_BINDING:
	case GL_ELEMENT_ARRAY_BUFFER_BINDING:
	case GL_FRAMEBUFFER_BINDING:
	case GL_READ_FRAMEBUFFER_BINDING:
	case GL_RENDERBUFFER_BINDING:
	case GL_TEXTURE_BINDING_2D:
	case GL_ACTIVE_TEXTURE:
	case GL_DEPTH_WRITEMASK:
		return 1;
	default:
		return 0;
	}
}

static int gl_pixel_bytes(uint32_t fmt, uint32_t type, uint32_t w, uint32_t h, uint32_t d, uint32_t align, uint64_t *out)
{
	uint32_t comp = 0;
	switch (fmt) {
	case GL_RED: case GL_ALPHA: case GL_LUMINANCE: case GL_DEPTH_COMPONENT: comp = 1; break;
	case GL_RG: case GL_LUMINANCE_ALPHA: comp = 2; break;
	case GL_RGB: case GL_BGR: comp = 3; break;
	case GL_RGBA: case GL_BGRA: comp = 4; break;
	default: return 0;
	}
	uint32_t bpp = 0;
	switch (type) {
	case GL_UNSIGNED_SHORT_5_6_5: case GL_UNSIGNED_SHORT_4_4_4_4: case GL_UNSIGNED_SHORT_5_5_5_1: bpp = 2; break;
	case GL_UNSIGNED_INT_8_8_8_8: case GL_UNSIGNED_INT_8_8_8_8_REV: case GL_UNSIGNED_INT_24_8: bpp = 4; break;
	case GL_UNSIGNED_BYTE: bpp = comp; break;
	case GL_UNSIGNED_SHORT: case GL_HALF_FLOAT: bpp = comp * 2u; break;
	case GL_FLOAT: bpp = comp * 4u; break;
	default: return 0;
	}
	if (!align || (align & (align - 1)) || align > 8) return 0;
	if (!w || !h || !d) { *out = 0; return 1; }
	uint64_t raw = (uint64_t)w * bpp;
	uint64_t row = (raw + (align - 1u)) & ~(uint64_t)(align - 1u);
	uint64_t rows = (uint64_t)(d - 1u) * h + (h - 1u);
	if (rows && row > UINT64_MAX / rows) return 0;
	uint64_t prefix = rows * row;
	if (raw > UINT64_MAX - prefix) return 0;
	*out = prefix + raw;
	return 1;
}

static int is_internal_fbo(const dh_gl_ctx *ctx, GLuint fb)
{
	return fb != 0 && fb == ctx->fbo;
}

static int is_internal_rbo(const dh_gl_ctx *ctx, GLuint rb)
{
	return rb != 0 && (rb == ctx->color_rbo || rb == ctx->depth_rbo);
}

static void host_gen_vaos(const dh_gl_ctx *ctx, GLsizei n, GLuint *ids)
{
	if (ctx->profile == DH_GL_PROFILE_LEGACY) glGenVertexArraysAPPLE(n, ids);
	else glGenVertexArrays(n, ids);
}

static void host_del_vaos(const dh_gl_ctx *ctx, GLsizei n, const GLuint *ids)
{
	if (ctx->profile == DH_GL_PROFILE_LEGACY) glDeleteVertexArraysAPPLE(n, ids);
	else glDeleteVertexArrays(n, ids);
}

static void host_bind_vao(const dh_gl_ctx *ctx, GLuint vao)
{
	if (ctx->profile == DH_GL_PROFILE_LEGACY) glBindVertexArrayAPPLE(vao);
	else glBindVertexArray(vao);
}

static int32_t exec_fbo_bind(dh_gl_ctx *ctx, uint32_t target, uint32_t fb)
{
	GLuint real = fb ? fb : ctx->fbo;
	if (target == GL_DRAW_FRAMEBUFFER) ctx->bound_draw_fbo = real;
	else if (target == GL_READ_FRAMEBUFFER) ctx->bound_read_fbo = real;
	else if (target == GL_FRAMEBUFFER) { ctx->bound_draw_fbo = real; ctx->bound_read_fbo = real; }
	else return DH_E_INVAL;
	glBindFramebuffer(target, real);
	return DH_OK;
}

static int32_t exec_gen_ids(uint16_t op, dh_gl_ctx *ctx, const uint8_t *p, uint32_t end, uint32_t *off, dh_gl_batch *b)
{
	uint32_t n = 0;
	if (!gl_read_u32(p, end, off, &n) || !n || n > GL_MAX_GEN_IDS) return DH_E_INVAL;
	GLuint ids[GL_MAX_GEN_IDS];
	memset(ids, 0, (size_t)n * 4u);
	switch (op) {
	case DH_GL_OP_GEN_BUFFERS: glGenBuffers((GLsizei)n, ids); break;
	case DH_GL_OP_GEN_VAOS: host_gen_vaos(ctx, (GLsizei)n, ids); break;
	case DH_GL_OP_GEN_TEXTURES: glGenTextures((GLsizei)n, ids); break;
	case DH_GL_OP_GEN_FBOS: glGenFramebuffers((GLsizei)n, ids); break;
	case DH_GL_OP_GEN_RBOS: glGenRenderbuffers((GLsizei)n, ids); break;
	default: return DH_E_INVAL;
	}
	return gl_write_bytes(b, ids, n * 4u) ? DH_OK : DH_E_TOO_BIG;
}

static int32_t exec_del_ids(uint16_t op, dh_gl_ctx *ctx, const uint8_t *p, uint32_t end, uint32_t *off)
{
	uint32_t n = 0;
	if (!gl_read_u32(p, end, off, &n) || n > GL_MAX_GEN_IDS) return DH_E_INVAL;
	if (n == 0) return DH_OK;
	GLuint ids[GL_MAX_GEN_IDS];
	if (!gl_read_bytes(p, end, off, ids, n * 4u)) return DH_E_INVAL;
	for (uint32_t k = 0; k < n; k++) {
		if (op == DH_GL_OP_DELETE_BUFFERS && ids[k]) {
			if (ctx->bound_array_buf == ids[k]) ctx->bound_array_buf = 0;
			if (ctx->bound_elem_buf == ids[k]) ctx->bound_elem_buf = 0;
		}
		if (op == DH_GL_OP_DELETE_FBOS && is_internal_fbo(ctx, ids[k])) ids[k] = 0;
		if (op == DH_GL_OP_DELETE_RBOS && is_internal_rbo(ctx, ids[k])) ids[k] = 0;
		if (op == DH_GL_OP_DELETE_FBOS && ids[k]) {
			if (ctx->bound_draw_fbo == ids[k]) {
				ctx->bound_draw_fbo = ctx->fbo;
				glBindFramebuffer(GL_DRAW_FRAMEBUFFER, ctx->fbo);
			}
			if (ctx->bound_read_fbo == ids[k]) {
				ctx->bound_read_fbo = ctx->fbo;
				glBindFramebuffer(GL_READ_FRAMEBUFFER, ctx->fbo);
			}
		}
		if (op == DH_GL_OP_DELETE_RBOS && ids[k] && ctx->bound_rbo == ids[k]) ctx->bound_rbo = 0;
	}
	switch (op) {
	case DH_GL_OP_DELETE_BUFFERS: glDeleteBuffers((GLsizei)n, ids); break;
	case DH_GL_OP_DELETE_VAOS: host_del_vaos(ctx, (GLsizei)n, ids); break;
	case DH_GL_OP_DELETE_TEXTURES: glDeleteTextures((GLsizei)n, ids); break;
	case DH_GL_OP_DELETE_FBOS: glDeleteFramebuffers((GLsizei)n, ids); break;
	case DH_GL_OP_DELETE_RBOS: glDeleteRenderbuffers((GLsizei)n, ids); break;
	default: return DH_E_INVAL;
	}
	return DH_OK;
}

static int32_t exec_shader_prog(uint16_t op, const uint8_t *p, uint32_t end, uint32_t *off, dh_gl_batch *b)
{
	uint32_t u[4] = { 0 };
	int32_t loc = 0;
	switch (op) {
	case DH_GL_OP_CREATE_SHADER:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		return gl_write_u32(b, glCreateShader(u[0])) ? DH_OK : DH_E_TOO_BIG;
	case DH_GL_OP_DELETE_SHADER:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glDeleteShader(u[0]); return DH_OK;
	case DH_GL_OP_SHADER_SOURCE: {
		if (!gl_read_bytes(p, end, off, u, 8) || u[1] > DH_GL_MAX_LOG || u[1] > end - *off) return DH_E_INVAL;
		const GLchar *src = (const GLchar *)(p + *off);
		GLint len = (GLint)u[1];
		*off += u[1];
		glShaderSource(u[0], 1, &src, &len);
		return DH_OK;
	}
	case DH_GL_OP_COMPILE_SHADER:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glCompileShader(u[0]); return DH_OK;
	case DH_GL_OP_GET_SHADER_IV: {
		GLint v = 0;
		if (!gl_read_bytes(p, end, off, u, 8)) return DH_E_INVAL;
		glGetShaderiv(u[0], u[1], &v);
		return gl_write_i32(b, v) ? DH_OK : DH_E_TOO_BIG;
	}
	case DH_GL_OP_GET_SHADER_LOG:
	case DH_GL_OP_GET_PROGRAM_LOG: {
		if (!gl_read_bytes(p, end, off, u, 8) || u[1] > DH_GL_MAX_LOG) return DH_E_INVAL;
		char *log = calloc(1, u[1] ? u[1] : 1);
		if (!log) return DH_E_PROVIDER;
		GLsizei got = 0;
		if (u[1]) {
			if (op == DH_GL_OP_GET_SHADER_LOG) glGetShaderInfoLog(u[0], (GLsizei)u[1], &got, log);
			else glGetProgramInfoLog(u[0], (GLsizei)u[1], &got, log);
		}
		int ok = gl_write_u32(b, (uint32_t)got) && gl_write_bytes(b, log, (uint32_t)got);
		free(log);
		return ok ? DH_OK : DH_E_TOO_BIG;
	}
	case DH_GL_OP_CREATE_PROGRAM:
		return gl_write_u32(b, glCreateProgram()) ? DH_OK : DH_E_TOO_BIG;
	case DH_GL_OP_DELETE_PROGRAM:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glDeleteProgram(u[0]); return DH_OK;
	case DH_GL_OP_ATTACH_SHADER:
		if (!gl_read_bytes(p, end, off, u, 8)) return DH_E_INVAL;
		glAttachShader(u[0], u[1]); return DH_OK;
	case DH_GL_OP_BIND_ATTRIB_LOC: {
		if (!gl_read_bytes(p, end, off, u, 12) || u[2] >= DH_GL_MAX_STR || u[2] > end - *off) return DH_E_INVAL;
		char name[DH_GL_MAX_STR];
		memcpy(name, p + *off, u[2]); name[u[2]] = '\0'; *off += u[2];
		glBindAttribLocation(u[0], u[1], name);
		return DH_OK;
	}
	case DH_GL_OP_LINK_PROGRAM:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glLinkProgram(u[0]); return DH_OK;
	case DH_GL_OP_USE_PROGRAM:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glUseProgram(u[0]); return DH_OK;
	case DH_GL_OP_GET_PROGRAM_IV: {
		GLint v = 0;
		if (!gl_read_bytes(p, end, off, u, 8)) return DH_E_INVAL;
		glGetProgramiv(u[0], u[1], &v);
		return gl_write_i32(b, v) ? DH_OK : DH_E_TOO_BIG;
	}
	case DH_GL_OP_GET_UNIFORM_LOC: {
		if (!gl_read_bytes(p, end, off, u, 8) || u[1] >= DH_GL_MAX_STR || u[1] > end - *off) return DH_E_INVAL;
		char name[DH_GL_MAX_STR];
		memcpy(name, p + *off, u[1]); name[u[1]] = '\0'; *off += u[1];
		return gl_write_i32(b, glGetUniformLocation(u[0], name)) ? DH_OK : DH_E_TOO_BIG;
	}
	case DH_GL_OP_UNIFORM_1IV: {
		if (!gl_read_i32(p, end, off, &loc) || !gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		if ((uint64_t)u[0] * 4u > end - *off) return DH_E_INVAL;
		glUniform1iv(loc, (GLsizei)u[0], (const GLint *)(p + *off));
		*off += u[0] * 4u;
		return DH_OK;
	}
	case DH_GL_OP_UNIFORM_4FV: {
		if (!gl_read_i32(p, end, off, &loc) || !gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		if ((uint64_t)u[0] * 16u > end - *off) return DH_E_INVAL;
		glUniform4fv(loc, (GLsizei)u[0], (const GLfloat *)(p + *off));
		*off += u[0] * 16u;
		return DH_OK;
	}
	case DH_GL_OP_UNIFORM_MAT4FV: {
		if (!gl_read_i32(p, end, off, &loc) || !gl_read_bytes(p, end, off, u, 8)) return DH_E_INVAL;
		if ((uint64_t)u[0] * 64u > end - *off) return DH_E_INVAL;
		glUniformMatrix4fv(loc, (GLsizei)u[0], u[1] != 0, (const GLfloat *)(p + *off));
		*off += u[0] * 64u;
		return DH_OK;
	}
	case DH_GL_OP_GET_PROG_BINARY:
	case DH_GL_OP_PROGRAM_BINARY:
		return DH_E_UNSUPPORTED; /* macOS OpenGL <= 4.1 does not expose ARB_get_program_binary */
	default:
		return DH_E_UNSUPPORTED;
	}
}

static int32_t exec_tex_buf(dh_gl_ctx *ctx, uint16_t op, const uint8_t *p, uint32_t end, uint32_t *off)
{
	uint32_t u[10] = { 0 };
	int32_t i[6] = { 0 };
	switch (op) {
	case DH_GL_OP_BIND_BUFFER:
		if (!gl_read_bytes(p, end, off, u, 8) || !gl_buf_target_ok(u[0])) return DH_E_INVAL;
		if (u[0] == GL_ARRAY_BUFFER) ctx->bound_array_buf = u[1];
		else if (u[0] == GL_ELEMENT_ARRAY_BUFFER) ctx->bound_elem_buf = u[1];
		glBindBuffer(u[0], u[1]); return DH_OK;
	case DH_GL_OP_BUFFER_DATA: {
		if (!gl_read_bytes(p, end, off, u, 16) || !gl_buf_target_ok(u[0]) || u[1] > DH_GL_MAX_BUF_BYTES) return DH_E_INVAL;
		const void *data = NULL;
		if (u[3]) {
			if (u[1] > end - *off) return DH_E_INVAL;
			data = p + *off; *off += u[1];
		}
		glBufferData(u[0], (GLsizeiptr)u[1], data, u[2]);
		return DH_OK;
	}
	case DH_GL_OP_BUFFER_SUB_DATA:
		if (!gl_read_bytes(p, end, off, u, 12) || !gl_buf_target_ok(u[0]) || u[2] > DH_GL_MAX_BUF_BYTES || u[2] > end - *off) return DH_E_INVAL;
		glBufferSubData(u[0], (GLintptr)u[1], (GLsizeiptr)u[2], p + *off);
		*off += u[2]; return DH_OK;
	case DH_GL_OP_BIND_VAO:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		host_bind_vao(ctx, u[0]); return DH_OK;
	case DH_GL_OP_ENABLE_ATTRIB:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glEnableVertexAttribArray(u[0]); return DH_OK;
	case DH_GL_OP_ATTRIB_PTR: {
		GLint ab = 0;
		if (!gl_read_bytes(p, end, off, u, 20) || !gl_read_i32(p, end, off, &i[0])) return DH_E_INVAL;
		glGetIntegerv(GL_ARRAY_BUFFER_BINDING, &ab);
		if (!ab) return DH_E_INVAL;
		glVertexAttribPointer(u[0], i[0], u[1], u[2] != 0, (GLsizei)u[3], (const void *)(uintptr_t)u[4]);
		return DH_OK;
	}
	case DH_GL_OP_ACTIVE_TEXTURE:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glActiveTexture(u[0]); return DH_OK;
	case DH_GL_OP_BIND_TEXTURE:
		if (!gl_read_bytes(p, end, off, u, 8)) return DH_E_INVAL;
		glBindTexture(u[0], u[1]); return DH_OK;
	case DH_GL_OP_TEX_PARAM_I:
		if (!gl_read_bytes(p, end, off, u, 8) || !gl_read_i32(p, end, off, &i[0])) return DH_E_INVAL;
		glTexParameteri(u[0], u[1], i[0]); return DH_OK;
	case DH_GL_OP_TEX_IMAGE_2D: {
		uint64_t need = 0;
		if (!gl_read_bytes(p, end, off, u, 32) || u[3] > DH_GL_MAX_TEX_DIM || u[4] > DH_GL_MAX_TEX_DIM ||
		    u[7] > DH_GL_MAX_TEX_BYTES || u[7] > end - *off) return DH_E_INVAL;
		if (u[7] && (!gl_pixel_bytes(u[5], u[6], u[3], u[4], 1, ctx->unpack_align, &need) || u[7] < need || need > DH_GL_MAX_TEX_BYTES))
			return DH_E_INVAL;
		glTexImage2D(u[0], (GLint)u[1], (GLint)u[2], (GLsizei)u[3], (GLsizei)u[4], 0, u[5], u[6],
		             u[7] ? p + *off : NULL);
		*off += u[7]; return DH_OK;
	}
	case DH_GL_OP_TEX_SUB_IMAGE_2D: {
		uint64_t need = 0;
		if (!gl_read_bytes(p, end, off, u, 36) || u[4] > DH_GL_MAX_TEX_DIM || u[5] > DH_GL_MAX_TEX_DIM ||
		    u[8] > DH_GL_MAX_TEX_BYTES || u[8] > end - *off) return DH_E_INVAL;
		if (!gl_pixel_bytes(u[6], u[7], u[4], u[5], 1, ctx->unpack_align, &need) || u[8] < need || need > DH_GL_MAX_TEX_BYTES)
			return DH_E_INVAL;
		glTexSubImage2D(u[0], (GLint)u[1], (GLint)u[2], (GLint)u[3], (GLsizei)u[4], (GLsizei)u[5], u[6], u[7], p + *off);
		*off += u[8]; return DH_OK;
	}
	case DH_GL_OP_TEX_IMAGE_3D: {
		uint64_t need = 0;
		if (!gl_read_bytes(p, end, off, u, 36) || u[3] > DH_GL_MAX_TEX_DIM || u[4] > DH_GL_MAX_TEX_DIM ||
		    u[5] > DH_GL_MAX_TEX_DEPTH || u[8] > DH_GL_MAX_TEX_BYTES || u[8] > end - *off) return DH_E_INVAL;
		if (u[8] && (!gl_pixel_bytes(u[6], u[7], u[3], u[4], u[5], ctx->unpack_align, &need) || u[8] < need || need > DH_GL_MAX_TEX_BYTES))
			return DH_E_INVAL;
		glTexImage3D(u[0], (GLint)u[1], (GLint)u[2], (GLsizei)u[3], (GLsizei)u[4], (GLsizei)u[5], 0, u[6], u[7],
		             u[8] ? p + *off : NULL);
		*off += u[8]; return DH_OK;
	}
	case DH_GL_OP_COPY_TEX_SUB_2D:
		if (!gl_read_bytes(p, end, off, u, 8) || !gl_read_bytes(p, end, off, i, 24)) return DH_E_INVAL;
		glCopyTexSubImage2D(u[0], (GLint)u[1], i[0], i[1], i[2], i[3], i[4], i[5]); return DH_OK;
	case DH_GL_OP_GEN_MIPMAP:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glGenerateMipmap(u[0]); return DH_OK;
	default:
		return DH_E_UNSUPPORTED;
	}
}

int32_t dh_gl_exec_core_op(dh_gl_ctx *ctx, uint16_t op, const uint8_t *p, uint32_t end, uint32_t *off, dh_gl_batch *b)
{
	switch (op) {
	case DH_GL_OP_GEN_BUFFERS: case DH_GL_OP_GEN_VAOS: case DH_GL_OP_GEN_TEXTURES:
	case DH_GL_OP_GEN_FBOS: case DH_GL_OP_GEN_RBOS:
		return exec_gen_ids(op, ctx, p, end, off, b);
	case DH_GL_OP_DELETE_BUFFERS: case DH_GL_OP_DELETE_VAOS: case DH_GL_OP_DELETE_TEXTURES:
	case DH_GL_OP_DELETE_FBOS: case DH_GL_OP_DELETE_RBOS:
		return exec_del_ids(op, ctx, p, end, off);
	case DH_GL_OP_BIND_FBO: {
		uint32_t u[2];
		if (!gl_read_bytes(p, end, off, u, 8) || is_internal_fbo(ctx, u[1])) return DH_E_INVAL;
		return exec_fbo_bind(ctx, u[0], u[1]);
	}
	case DH_GL_OP_BIND_RBO: {
		uint32_t u[2];
		if (!gl_read_bytes(p, end, off, u, 8) || is_internal_rbo(ctx, u[1])) return DH_E_INVAL;
		ctx->bound_rbo = u[1];
		glBindRenderbuffer(u[0], u[1]);
		return DH_OK;
	}
	case DH_GL_OP_RBO_STORAGE: {
		uint32_t u[4];
		if (!gl_read_bytes(p, end, off, u, 16) || u[2] > DH_GL_MAX_TEX_DIM || u[3] > DH_GL_MAX_TEX_DIM) return DH_E_INVAL;
		glRenderbufferStorage(u[0], u[1], (GLsizei)u[2], (GLsizei)u[3]); return DH_OK;
	}
	case DH_GL_OP_FBO_RBO: {
		uint32_t u[4];
		if (!gl_read_bytes(p, end, off, u, 16) || is_internal_rbo(ctx, u[3])) return DH_E_INVAL;
		glFramebufferRenderbuffer(u[0], u[1], u[2], u[3]); return DH_OK;
	}
	case DH_GL_OP_FBO_TEX_2D: {
		uint32_t u[4]; int32_t lvl = 0;
		if (!gl_read_bytes(p, end, off, u, 16) || !gl_read_i32(p, end, off, &lvl)) return DH_E_INVAL;
		glFramebufferTexture2D(u[0], u[1], u[2], u[3], lvl); return DH_OK;
	}
	case DH_GL_OP_CHECK_FBO: {
		uint32_t target = 0;
		if (!gl_read_u32(p, end, off, &target)) return DH_E_INVAL;
		return gl_write_u32(b, glCheckFramebufferStatus(target)) ? DH_OK : DH_E_TOO_BIG;
	}
	case DH_GL_OP_DRAW_ARRAYS: {
		uint32_t mode = 0; int32_t first = 0, cnt = 0;
		if (!gl_read_u32(p, end, off, &mode) || !gl_read_i32(p, end, off, &first) || !gl_read_i32(p, end, off, &cnt)) return DH_E_INVAL;
		if (first < 0 || cnt < 0 || (uint32_t)cnt > DH_GL_MAX_VERTICES) return DH_E_INVAL;
		glDrawArrays(mode, first, cnt); return DH_OK;
	}
	case DH_GL_OP_DRAW_ELEMENTS: {
		uint32_t u[4]; GLint eb = 0;
		if (!gl_read_bytes(p, end, off, u, 16) || u[1] > DH_GL_MAX_VERTICES) return DH_E_INVAL;
		glGetIntegerv(GL_ELEMENT_ARRAY_BUFFER_BINDING, &eb);
		if (!eb) return DH_E_INVAL;
		glDrawElements(u[0], (GLsizei)u[1], u[2], (const void *)(uintptr_t)u[3]); return DH_OK;
	}
	case DH_GL_OP_GET_ERROR:
		return gl_write_u32(b, glGetError()) ? DH_OK : DH_E_TOO_BIG;
	case DH_GL_OP_GET_STRING: {
		uint32_t name = 0;
		if (!gl_read_u32(p, end, off, &name)) return DH_E_INVAL;
		const char *s = (const char *)glGetString(name);
		uint32_t len = s ? (uint32_t)strlen(s) : 0;
		if (len > DH_GL_MAX_STR) len = DH_GL_MAX_STR;
		return (gl_write_u32(b, len) && gl_write_bytes(b, s, len)) ? DH_OK : DH_E_TOO_BIG;
	}
	case DH_GL_OP_GET_INTEGERV: {
		uint32_t pname = 0, cnt = 0, max_cnt = 0;
		if (!gl_read_u32(p, end, off, &pname) || !gl_read_u32(p, end, off, &cnt)) return DH_E_INVAL;
		max_cnt = gl_integerv_max_count(pname);
		if (!max_cnt || !cnt || cnt > max_cnt) return DH_E_INVAL;
		GLint vals[4] = { 0 };
		glGetIntegerv(pname, vals);
		if ((pname == GL_FRAMEBUFFER_BINDING || pname == GL_READ_FRAMEBUFFER_BINDING) && (GLuint)vals[0] == ctx->fbo)
			vals[0] = 0;
		return gl_write_bytes(b, vals, cnt * 4u) ? DH_OK : DH_E_TOO_BIG;
	}
	case DH_GL_OP_READ_PIXELS: {
		int32_t i[4]; uint32_t u[3]; uint64_t need = 0;
		if (!gl_read_bytes(p, end, off, i, 16) || !gl_read_bytes(p, end, off, u, 12)) return DH_E_INVAL;
		if (i[2] < 0 || i[3] < 0 || (uint32_t)i[2] > DH_GL_MAX_DIM || (uint32_t)i[3] > DH_GL_MAX_DIM) return DH_E_INVAL;
		if (!i[2] || !i[3]) return gl_write_u32(b, 0) ? DH_OK : DH_E_TOO_BIG;
		if (!gl_pixel_bytes(u[0], u[1], (uint32_t)i[2], (uint32_t)i[3], 1, ctx->pack_align, &need)) return DH_E_INVAL;
		if (need > u[2] || b->reply_cap - b->reply_len < 4 || need > (uint64_t)(b->reply_cap - b->reply_len) - 4u || need > DH_GL_REPLY_BYTES)
			return DH_E_TOO_BIG;
		uint8_t *tmp = calloc(1, (size_t)need);
		if (!tmp) return DH_E_PROVIDER;
		while (glGetError() != GL_NO_ERROR) {}
		glReadPixels(i[0], i[1], i[2], i[3], u[0], u[1], tmp);
		GLenum err = glGetError();
		if (err != GL_NO_ERROR) { free(tmp); return DH_E_INVAL; }
		int ok = gl_write_u32(b, (uint32_t)need) && gl_write_bytes(b, tmp, (uint32_t)need);
		free(tmp);
		return ok ? DH_OK : DH_E_TOO_BIG;
	}
	default: {
		int32_t st = exec_shader_prog(op, p, end, off, b);
		if (st == DH_E_UNSUPPORTED) st = exec_tex_buf(ctx, op, p, end, off);
		return st;
	}
	}
}
