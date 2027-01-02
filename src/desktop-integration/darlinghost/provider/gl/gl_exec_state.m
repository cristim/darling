/* SPDX-License-Identifier: GPL-3.0-only */
/* Host CGL context/FBO lifecycle, bounded batch loop, state ops, and OpenGL 2.1 compatibility ops. */
#import <Foundation/Foundation.h>
#include <OpenGL/gl.h>
#include <OpenGL/glext.h>
#include <OpenGL/CGLRenderers.h>
#include <stdlib.h>
#include <string.h>
#include "gl_internal.h"

static GLuint make_depth_fmt(const dh_gl_ctx *ctx)
{
	if (ctx->stencil_bits) return GL_DEPTH24_STENCIL8;
	return ctx->depth_bits == 16 ? GL_DEPTH_COMPONENT16 : GL_DEPTH_COMPONENT24;
}

static GLuint make_depth_attach(const dh_gl_ctx *ctx)
{
	return ctx->stencil_bits ? GL_DEPTH_STENCIL_ATTACHMENT : GL_DEPTH_ATTACHMENT;
}

static int32_t alloc_backing_fbo(dh_gl_ctx *ctx, uint32_t w, uint32_t h)
{
	glGenFramebuffers(1, &ctx->fbo);
	glGenRenderbuffers(1, &ctx->color_rbo);
	glBindFramebuffer(GL_FRAMEBUFFER, ctx->fbo);
	glBindRenderbuffer(GL_RENDERBUFFER, ctx->color_rbo);
	glRenderbufferStorage(GL_RENDERBUFFER, GL_RGBA8, (GLsizei)w, (GLsizei)h);
	glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, ctx->color_rbo);
	if (ctx->depth_bits || ctx->stencil_bits) {
		glGenRenderbuffers(1, &ctx->depth_rbo);
		glBindRenderbuffer(GL_RENDERBUFFER, ctx->depth_rbo);
		glRenderbufferStorage(GL_RENDERBUFFER, make_depth_fmt(ctx), (GLsizei)w, (GLsizei)h);
		glFramebufferRenderbuffer(GL_FRAMEBUFFER, make_depth_attach(ctx), GL_RENDERBUFFER, ctx->depth_rbo);
	}
	glBindRenderbuffer(GL_RENDERBUFFER, 0);
	GLenum st = glCheckFramebufferStatus(GL_FRAMEBUFFER);
	ctx->bound_draw_fbo = ctx->fbo;
	ctx->bound_read_fbo = ctx->fbo;
	ctx->bound_rbo = 0;
	if (st != GL_FRAMEBUFFER_COMPLETE) return DH_E_PROVIDER;
	glViewport(0, 0, (GLsizei)w, (GLsizei)h);
	return DH_OK;
}

int32_t dh_gl_host_init(dh_gl_ctx *ctx, CGLContextObj share)
{
	CGLOpenGLProfile prof = kCGLOGLPVersion_Legacy;
	if (ctx->profile == DH_GL_PROFILE_CORE32) prof = kCGLOGLPVersion_3_2_Core;
	else if (ctx->profile == DH_GL_PROFILE_CORE41) prof = kCGLOGLPVersion_GL4_Core;

	CGLPixelFormatAttribute attrs[] = {
		kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)prof,
		kCGLPFAColorSize, (CGLPixelFormatAttribute)ctx->color_bits,
		kCGLPFAAlphaSize, (CGLPixelFormatAttribute)(ctx->color_bits == 32 ? 8 : 0),
		kCGLPFADepthSize, (CGLPixelFormatAttribute)ctx->depth_bits,
		kCGLPFAStencilSize, (CGLPixelFormatAttribute)ctx->stencil_bits,
		kCGLPFAAccelerated,
		kCGLPFAAllowOfflineRenderers,
		0
	};
	CGLPixelFormatObj pix = NULL;
	GLint npix = 0;
	CGLError err = CGLChoosePixelFormat(attrs, &pix, &npix);
	if (err != kCGLNoError || !pix) {
		CGLPixelFormatAttribute sw_attrs[] = {
			kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)prof,
			kCGLPFAColorSize, (CGLPixelFormatAttribute)ctx->color_bits,
			kCGLPFAAlphaSize, (CGLPixelFormatAttribute)(ctx->color_bits == 32 ? 8 : 0),
			kCGLPFADepthSize, (CGLPixelFormatAttribute)ctx->depth_bits,
			kCGLPFAStencilSize, (CGLPixelFormatAttribute)ctx->stencil_bits,
			kCGLPFARendererID, (CGLPixelFormatAttribute)kCGLRendererGenericFloatID,
			kCGLPFAAllowOfflineRenderers,
			0
		};
		err = CGLChoosePixelFormat(sw_attrs, &pix, &npix);
	}
	if (err != kCGLNoError || !pix) return DH_E_PROVIDER;
	err = CGLCreateContext(pix, share, &ctx->cgl);
	CGLDestroyPixelFormat(pix);
	if (err != kCGLNoError || !ctx->cgl) return DH_E_PROVIDER;
	if (CGLSetCurrentContext(ctx->cgl) != kCGLNoError) return DH_E_PROVIDER;
	return alloc_backing_fbo(ctx, ctx->width, ctx->height);
}

int32_t dh_gl_host_resize(dh_gl_ctx *ctx, uint32_t w, uint32_t h)
{
	if (!ctx->cgl || CGLSetCurrentContext(ctx->cgl) != kCGLNoError) return DH_E_PROVIDER;
	/* Build replacement RBOs and verify completeness before mutating ctx->fbo. */
	GLuint new_col = 0, new_dep = 0, test_fbo = 0;
	glGenFramebuffers(1, &test_fbo);
	glGenRenderbuffers(1, &new_col);
	glBindFramebuffer(GL_FRAMEBUFFER, test_fbo);
	glBindRenderbuffer(GL_RENDERBUFFER, new_col);
	glRenderbufferStorage(GL_RENDERBUFFER, GL_RGBA8, (GLsizei)w, (GLsizei)h);
	glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, new_col);
	if (ctx->depth_bits || ctx->stencil_bits) {
		glGenRenderbuffers(1, &new_dep);
		glBindRenderbuffer(GL_RENDERBUFFER, new_dep);
		glRenderbufferStorage(GL_RENDERBUFFER, make_depth_fmt(ctx), (GLsizei)w, (GLsizei)h);
		glFramebufferRenderbuffer(GL_FRAMEBUFFER, make_depth_attach(ctx), GL_RENDERBUFFER, new_dep);
	}
	GLenum st = glCheckFramebufferStatus(GL_FRAMEBUFFER);
	glBindFramebuffer(GL_FRAMEBUFFER, ctx->fbo);
	if (st != GL_FRAMEBUFFER_COMPLETE) {
		glBindRenderbuffer(GL_RENDERBUFFER, ctx->bound_rbo);
		glBindFramebuffer(GL_DRAW_FRAMEBUFFER, ctx->bound_draw_fbo ? ctx->bound_draw_fbo : ctx->fbo);
		glBindFramebuffer(GL_READ_FRAMEBUFFER, ctx->bound_read_fbo ? ctx->bound_read_fbo : ctx->fbo);
		glDeleteFramebuffers(1, &test_fbo);
		if (new_dep) glDeleteRenderbuffers(1, &new_dep);
		if (new_col) glDeleteRenderbuffers(1, &new_col);
		return DH_E_PROVIDER;
	}
	glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, new_col);
	if (new_dep) glFramebufferRenderbuffer(GL_FRAMEBUFFER, make_depth_attach(ctx), GL_RENDERBUFFER, new_dep);
	GLuint old_col = ctx->color_rbo, old_dep = ctx->depth_rbo;
	ctx->color_rbo = new_col;
	ctx->depth_rbo = new_dep;
	glDeleteFramebuffers(1, &test_fbo);
	if (old_dep) glDeleteRenderbuffers(1, &old_dep);
	if (old_col) glDeleteRenderbuffers(1, &old_col);
	glBindRenderbuffer(GL_RENDERBUFFER, ctx->bound_rbo);
	glBindFramebuffer(GL_DRAW_FRAMEBUFFER, ctx->bound_draw_fbo ? ctx->bound_draw_fbo : ctx->fbo);
	glBindFramebuffer(GL_READ_FRAMEBUFFER, ctx->bound_read_fbo ? ctx->bound_read_fbo : ctx->fbo);
	return DH_OK;
}

int32_t dh_gl_host_swap(dh_gl_ctx *ctx, uint8_t *out_topdown_bgra)
{
	if (!ctx->cgl || CGLSetCurrentContext(ctx->cgl) != kCGLNoError) return DH_E_PROVIDER;
	size_t row = (size_t)ctx->width * 4u;
	uint8_t *row_buf = malloc(row);
	if (!row_buf) return DH_E_PROVIDER;
	while (glGetError() != GL_NO_ERROR) {}
	GLint prev_pack = 4;
	glGetIntegerv(GL_PACK_ALIGNMENT, &prev_pack);
	glBindFramebuffer(GL_READ_FRAMEBUFFER, ctx->fbo);
	glPixelStorei(GL_PACK_ALIGNMENT, 1);
	glReadPixels(0, 0, (GLsizei)ctx->width, (GLsizei)ctx->height, GL_BGRA, GL_UNSIGNED_INT_8_8_8_8_REV, out_topdown_bgra);
	GLenum err = glGetError();
	glPixelStorei(GL_PACK_ALIGNMENT, prev_pack);
	glBindFramebuffer(GL_READ_FRAMEBUFFER, ctx->bound_read_fbo ? ctx->bound_read_fbo : ctx->fbo);
	if (err != GL_NO_ERROR) {
		memset(out_topdown_bgra, 0, row * (size_t)ctx->height);
		free(row_buf);
		return DH_E_PROVIDER;
	}
	for (uint32_t y = 0; y < ctx->height / 2u; y++) {
		uint8_t *a = out_topdown_bgra + (size_t)y * row;
		uint8_t *b = out_topdown_bgra + (size_t)(ctx->height - 1u - y) * row;
		memcpy(row_buf, a, row);
		memcpy(a, b, row);
		memcpy(b, row_buf, row);
	}
	free(row_buf);
	return DH_OK;
}

void dh_gl_host_destroy(dh_gl_ctx *ctx)
{
	if (!ctx->cgl) return;
	CGLSetCurrentContext(ctx->cgl);
	if (ctx->fbo) { glDeleteFramebuffers(1, &ctx->fbo); ctx->fbo = 0; }
	if (ctx->color_rbo) { glDeleteRenderbuffers(1, &ctx->color_rbo); ctx->color_rbo = 0; }
	if (ctx->depth_rbo) { glDeleteRenderbuffers(1, &ctx->depth_rbo); ctx->depth_rbo = 0; }
	CGLSetCurrentContext(NULL);
	CGLDestroyContext(ctx->cgl);
	ctx->cgl = NULL;
}

int32_t dh_gl_exec_state_op(dh_gl_ctx *ctx, uint16_t op, const uint8_t *p, uint32_t end, uint32_t *off)
{
	int32_t i[4];
	uint32_t u[4];
	float f[16];
	double d[6];
	switch (op) {
	case DH_GL_OP_VIEWPORT:
		if (!gl_read_bytes(p, end, off, i, 16)) return DH_E_INVAL;
		glViewport(i[0], i[1], i[2], i[3]);
		return DH_OK;
	case DH_GL_OP_SCISSOR:
		if (!gl_read_bytes(p, end, off, i, 16)) return DH_E_INVAL;
		glScissor(i[0], i[1], i[2], i[3]);
		return DH_OK;
	case DH_GL_OP_CLEAR_COLOR:
		if (!gl_read_bytes(p, end, off, f, 16)) return DH_E_INVAL;
		glClearColor(f[0], f[1], f[2], f[3]);
		return DH_OK;
	case DH_GL_OP_CLEAR:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glClear(u[0]);
		return DH_OK;
	case DH_GL_OP_ENABLE:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glEnable(u[0]);
		return DH_OK;
	case DH_GL_OP_DISABLE:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glDisable(u[0]);
		return DH_OK;
	case DH_GL_OP_BLEND_FUNC:
		if (!gl_read_bytes(p, end, off, u, 8)) return DH_E_INVAL;
		glBlendFunc(u[0], u[1]);
		return DH_OK;
	case DH_GL_OP_CULL_FACE:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glCullFace(u[0]);
		return DH_OK;
	case DH_GL_OP_DEPTH_FUNC:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glDepthFunc(u[0]);
		return DH_OK;
	case DH_GL_OP_DEPTH_MASK:
		if (!gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glDepthMask((GLboolean)(u[0] != 0));
		return DH_OK;
	case DH_GL_OP_COLOR_MASK:
		if (!gl_read_bytes(p, end, off, u, 16)) return DH_E_INVAL;
		glColorMask(u[0] != 0, u[1] != 0, u[2] != 0, u[3] != 0);
		return DH_OK;
	case DH_GL_OP_PIXEL_STOREI:
		if (!gl_read_u32(p, end, off, &u[0]) || !gl_read_i32(p, end, off, &i[0])) return DH_E_INVAL;
		if (i[0] != 1 && i[0] != 2 && i[0] != 4 && i[0] != 8) return DH_E_INVAL;
		if (u[0] == GL_UNPACK_ALIGNMENT) ctx->unpack_align = (uint32_t)i[0];
		else if (u[0] == GL_PACK_ALIGNMENT) ctx->pack_align = (uint32_t)i[0];
		else return DH_E_INVAL;
		glPixelStorei(u[0], i[0]);
		return DH_OK;
	case DH_GL_OP_FLUSH: glFlush(); return DH_OK;
	case DH_GL_OP_FINISH: glFinish(); return DH_OK;
	case DH_GL_OP_MATRIX_MODE:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glMatrixMode(u[0]);
		return DH_OK;
	case DH_GL_OP_LOAD_IDENTITY:
		if (ctx->profile != DH_GL_PROFILE_LEGACY) return DH_E_INVAL;
		glLoadIdentity();
		return DH_OK;
	case DH_GL_OP_LOAD_MATRIXF:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 64)) return DH_E_INVAL;
		glLoadMatrixf(f);
		return DH_OK;
	case DH_GL_OP_MULT_MATRIXF:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 64)) return DH_E_INVAL;
		glMultMatrixf(f);
		return DH_OK;
	case DH_GL_OP_PUSH_MATRIX:
		if (ctx->profile != DH_GL_PROFILE_LEGACY) return DH_E_INVAL;
		glPushMatrix();
		return DH_OK;
	case DH_GL_OP_POP_MATRIX:
		if (ctx->profile != DH_GL_PROFILE_LEGACY) return DH_E_INVAL;
		glPopMatrix();
		return DH_OK;
	case DH_GL_OP_ORTHO:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, d, 48)) return DH_E_INVAL;
		glOrtho(d[0], d[1], d[2], d[3], d[4], d[5]);
		return DH_OK;
	case DH_GL_OP_FRUSTUM:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, d, 48)) return DH_E_INVAL;
		glFrustum(d[0], d[1], d[2], d[3], d[4], d[5]);
		return DH_OK;
	case DH_GL_OP_TRANSLATEF:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 12)) return DH_E_INVAL;
		glTranslatef(f[0], f[1], f[2]);
		return DH_OK;
	case DH_GL_OP_ROTATEF:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 16)) return DH_E_INVAL;
		glRotatef(f[0], f[1], f[2], f[3]);
		return DH_OK;
	case DH_GL_OP_SCALEF:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 12)) return DH_E_INVAL;
		glScalef(f[0], f[1], f[2]);
		return DH_OK;
	case DH_GL_OP_BEGIN:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_u32(p, end, off, &u[0])) return DH_E_INVAL;
		glBegin(u[0]);
		return DH_OK;
	case DH_GL_OP_END:
		if (ctx->profile != DH_GL_PROFILE_LEGACY) return DH_E_INVAL;
		glEnd();
		return DH_OK;
	case DH_GL_OP_VERTEX3F:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 12)) return DH_E_INVAL;
		glVertex3f(f[0], f[1], f[2]);
		return DH_OK;
	case DH_GL_OP_COLOR4F:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 16)) return DH_E_INVAL;
		glColor4f(f[0], f[1], f[2], f[3]);
		return DH_OK;
	case DH_GL_OP_NORMAL3F:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 12)) return DH_E_INVAL;
		glNormal3f(f[0], f[1], f[2]);
		return DH_OK;
	case DH_GL_OP_TEXCOORD2F:
		if (ctx->profile != DH_GL_PROFILE_LEGACY || !gl_read_bytes(p, end, off, f, 8)) return DH_E_INVAL;
		glTexCoord2f(f[0], f[1]);
		return DH_OK;
	default:
		return DH_E_UNSUPPORTED;
	}
}

int32_t dh_gl_exec_batch(dh_gl_ctx *ctx, dh_gl_batch *b)
{
	if (!ctx->cgl || CGLSetCurrentContext(ctx->cgl) != kCGLNoError) return DH_E_PROVIDER;
	uint32_t pos = 0, count = 0;
	while (pos < b->cmd_bytes) {
		if (++count > DH_GL_MAX_CMDS) return DH_E_LIMIT;
		if (b->cmd_bytes - pos < sizeof(dh_gl_cmd_hdr)) return DH_E_INVAL;
		dh_gl_cmd_hdr hdr;
		__builtin_memcpy(&hdr, b->cmds + pos, sizeof hdr);
		if (hdr.flags != 0 || hdr.size < sizeof hdr || (hdr.size & 3) || hdr.size > b->cmd_bytes - pos)
			return DH_E_INVAL;
		uint32_t off = sizeof hdr;
		int32_t st = dh_gl_exec_state_op(ctx, hdr.op, b->cmds + pos, hdr.size, &off);
		if (st == DH_E_UNSUPPORTED) st = dh_gl_exec_core_op(ctx, hdr.op, b->cmds + pos, hdr.size, &off, b);
		if (st != DH_OK) return st;
		pos += hdr.size;
	}
	return DH_OK;
}
