/* SPDX-License-Identifier: GPL-3.0-only */
/* Reference host macOS CGL renderer producing top-down BGRA8 buffers for gl_cube_e2e.sh. */
#import <Foundation/Foundation.h>
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl.h>
#include <OpenGL/glext.h>
#include <OpenGL/CGLRenderers.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern void glGenVertexArrays(GLsizei n, GLuint *arrays);
extern void glDeleteVertexArrays(GLsizei n, const GLuint *arrays);
extern void glBindVertexArray(GLuint array);

static uint64_t fnv1a(const uint8_t *p, size_t n)
{
	uint64_t h = 14695981039346656037ull;
	for (size_t i = 0; i < n; i++) { h ^= p[i]; h *= 1099511628211ull; }
	return h;
}

static CGLContextObj make_ctx(int core, uint32_t w, uint32_t h, GLuint *fbo, GLuint *color, GLuint *depth)
{
	CGLOpenGLProfile prof = core ? kCGLOGLPVersion_3_2_Core : kCGLOGLPVersion_Legacy;
	CGLPixelFormatAttribute a[] = {
		kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)prof,
		kCGLPFAColorSize, (CGLPixelFormatAttribute)32,
		kCGLPFAAlphaSize, (CGLPixelFormatAttribute)8,
		kCGLPFADepthSize, (CGLPixelFormatAttribute)24,
		kCGLPFAAccelerated, kCGLPFAAllowOfflineRenderers, 0
	};
	CGLPixelFormatObj pix = NULL; GLint np = 0;
	if (CGLChoosePixelFormat(a, &pix, &np) != kCGLNoError || !pix) {
		CGLPixelFormatAttribute sw[] = {
			kCGLPFAOpenGLProfile, (CGLPixelFormatAttribute)prof,
			kCGLPFAColorSize, (CGLPixelFormatAttribute)32,
			kCGLPFAAlphaSize, (CGLPixelFormatAttribute)8,
			kCGLPFADepthSize, (CGLPixelFormatAttribute)24,
			kCGLPFARendererID, (CGLPixelFormatAttribute)kCGLRendererGenericFloatID,
			kCGLPFAAllowOfflineRenderers, 0
		};
		if (CGLChoosePixelFormat(sw, &pix, &np) != kCGLNoError || !pix) abort();
	}
	CGLContextObj ctx = NULL;
	if (CGLCreateContext(pix, NULL, &ctx) != kCGLNoError || !ctx) abort();
	CGLDestroyPixelFormat(pix);
	CGLSetCurrentContext(ctx);
	glGenFramebuffers(1, fbo);
	glGenRenderbuffers(1, color);
	glGenRenderbuffers(1, depth);
	glBindFramebuffer(GL_FRAMEBUFFER, *fbo);
	glBindRenderbuffer(GL_RENDERBUFFER, *color);
	glRenderbufferStorage(GL_RENDERBUFFER, GL_RGBA8, (GLsizei)w, (GLsizei)h);
	glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_RENDERBUFFER, *color);
	glBindRenderbuffer(GL_RENDERBUFFER, *depth);
	glRenderbufferStorage(GL_RENDERBUFFER, GL_DEPTH_COMPONENT24, (GLsizei)w, (GLsizei)h);
	glFramebufferRenderbuffer(GL_FRAMEBUFFER, GL_DEPTH_ATTACHMENT, GL_RENDERBUFFER, *depth);
	if (glCheckFramebufferStatus(GL_FRAMEBUFFER) != GL_FRAMEBUFFER_COMPLETE) abort();
	return ctx;
}

static void dump_topdown(uint32_t w, uint32_t h, const char *path)
{
	size_t row = (size_t)w * 4, n = row * h;
	uint8_t *tmp = malloc(n), *out = malloc(n);
	glPixelStorei(GL_PACK_ALIGNMENT, 1);
	glReadPixels(0, 0, (GLsizei)w, (GLsizei)h, GL_BGRA, GL_UNSIGNED_INT_8_8_8_8_REV, tmp);
	for (uint32_t y = 0; y < h; y++) memcpy(out + y * row, tmp + (h - 1 - y) * row, row);
	FILE *f = fopen(path, "wb");
	if (!f || fwrite(out, 1, n, f) != n) abort();
	fclose(f);
	printf("ref %ux%u fnv=%016llx\n", w, h, (unsigned long long)fnv1a(out, n));
	free(tmp); free(out);
}

static void render_legacy(const char *out_path)
{
	const uint32_t w = 256, h = 256;
	GLuint fbo = 0, col = 0, dep = 0;
	CGLContextObj ctx = make_ctx(0, w, h, &fbo, &col, &dep);
	glViewport(0, 0, w, h);
	glClearColor(0.1f, 0.12f, 0.18f, 1.0f);
	glEnable(GL_DEPTH_TEST);
	glClear(GL_COLOR_BUFFER_BIT | GL_DEPTH_BUFFER_BIT);
	glMatrixMode(GL_PROJECTION); glLoadIdentity(); glFrustum(-1, 1, -1, 1, 2, 10);
	glMatrixMode(GL_MODELVIEW); glLoadIdentity(); glTranslatef(0, 0, -4.0f);
	glRotatef(25.0f, 1.0f, 0.0f, 0.0f); glRotatef(35.0f, 0.0f, 1.0f, 0.0f);
	glBegin(GL_QUADS);
	glColor4f(1, 0, 0, 1); glVertex3f(-1, -1, 1); glVertex3f(1, -1, 1); glVertex3f(1, 1, 1); glVertex3f(-1, 1, 1);
	glColor4f(0, 1, 0, 1); glVertex3f(1, -1, -1); glVertex3f(-1, -1, -1); glVertex3f(-1, 1, -1); glVertex3f(1, 1, -1);
	glColor4f(0, 0, 1, 1); glVertex3f(-1, -1, -1); glVertex3f(-1, -1, 1); glVertex3f(-1, 1, 1); glVertex3f(-1, 1, -1);
	glColor4f(1, 1, 0, 1); glVertex3f(1, -1, 1); glVertex3f(1, -1, -1); glVertex3f(1, 1, -1); glVertex3f(1, 1, 1);
	glColor4f(0, 1, 1, 1); glVertex3f(-1, 1, 1); glVertex3f(1, 1, 1); glVertex3f(1, 1, -1); glVertex3f(-1, 1, -1);
	glColor4f(1, 0, 1, 1); glVertex3f(-1, -1, -1); glVertex3f(1, -1, -1); glVertex3f(1, -1, 1); glVertex3f(-1, -1, 1);
	glEnd();
	glFinish();
	dump_topdown(w, h, out_path);
	CGLDestroyContext(ctx);
}

static void render_core(const char *out_path)
{
	const uint32_t w = 320, h = 240;
	GLuint fbo = 0, col = 0, dep = 0;
	CGLContextObj ctx = make_ctx(1, w, h, &fbo, &col, &dep);
	const char *vs_src =
		"#version 150\n"
		"in vec3 aPos; in vec2 aUV; out vec2 vUV; uniform mat4 uMVP;\n"
		"void main(){ vUV = aUV; gl_Position = uMVP * vec4(aPos, 1.0); }\n";
	const char *fs_src =
		"#version 150\n"
		"in vec2 vUV; out vec4 oCol; uniform sampler2D uTex;\n"
		"void main(){ oCol = texture(uTex, vUV); }\n";
	GLuint vs = glCreateShader(GL_VERTEX_SHADER), fs = glCreateShader(GL_FRAGMENT_SHADER);
	glShaderSource(vs, 1, &vs_src, NULL); glCompileShader(vs);
	glShaderSource(fs, 1, &fs_src, NULL); glCompileShader(fs);
	GLuint prog = glCreateProgram();
	glAttachShader(prog, vs); glAttachShader(prog, fs);
	glBindAttribLocation(prog, 0, "aPos"); glBindAttribLocation(prog, 1, "aUV");
	glLinkProgram(prog); glUseProgram(prog);
	static const float verts[] = {
		-0.75f, -0.75f, 0.0f, 0.0f, 0.0f,
		 0.75f, -0.75f, 0.0f, 1.0f, 0.0f,
		 0.75f,  0.75f, 0.0f, 1.0f, 1.0f,
		-0.75f,  0.75f, 0.0f, 0.0f, 1.0f,
	};
	static const uint16_t idx[] = { 0, 1, 2, 0, 2, 3 };
	static const uint8_t texels[4 * 4 * 4] = {
		255,0,0,255, 0,255,0,255, 255,0,0,255, 0,255,0,255,
		0,0,255,255, 255,255,0,255, 0,0,255,255, 255,255,0,255,
		255,0,0,255, 0,255,0,255, 255,0,0,255, 0,255,0,255,
		0,0,255,255, 255,255,0,255, 0,0,255,255, 255,255,0,255,
	};
	static const float id_mat[16] = { 1,0,0,0, 0,1,0,0, 0,0,1,0, 0,0,0,1 };
	GLuint vao = 0, vbo = 0, ebo = 0, tex = 0, rtt_fbo = 0, rtt_tex = 0;
	glGenVertexArrays(1, &vao); glBindVertexArray(vao);
	glGenBuffers(1, &vbo); glBindBuffer(GL_ARRAY_BUFFER, vbo);
	glBufferData(GL_ARRAY_BUFFER, sizeof verts, verts, GL_STATIC_DRAW);
	glGenBuffers(1, &ebo); glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, ebo);
	glBufferData(GL_ELEMENT_ARRAY_BUFFER, sizeof idx, idx, GL_STATIC_DRAW);
	glEnableVertexAttribArray(0); glVertexAttribPointer(0, 3, GL_FLOAT, GL_FALSE, 20, (void *)0);
	glEnableVertexAttribArray(1); glVertexAttribPointer(1, 2, GL_FLOAT, GL_FALSE, 20, (void *)12);
	glGenTextures(1, &tex); glBindTexture(GL_TEXTURE_2D, tex);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 4, 4, 0, GL_RGBA, GL_UNSIGNED_BYTE, texels);
	glUniform1i(glGetUniformLocation(prog, "uTex"), 0);
	glUniformMatrix4fv(glGetUniformLocation(prog, "uMVP"), 1, GL_FALSE, id_mat);
	glGenTextures(1, &rtt_tex); glBindTexture(GL_TEXTURE_2D, rtt_tex);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MAG_FILTER, GL_NEAREST);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA8, 64, 64, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
	glGenFramebuffers(1, &rtt_fbo); glBindFramebuffer(GL_FRAMEBUFFER, rtt_fbo);
	glFramebufferTexture2D(GL_FRAMEBUFFER, GL_COLOR_ATTACHMENT0, GL_TEXTURE_2D, rtt_tex, 0);
	glViewport(0, 0, 64, 64); glClearColor(0.2f, 0.4f, 0.6f, 1.0f); glClear(GL_COLOR_BUFFER_BIT);
	glBindTexture(GL_TEXTURE_2D, tex); glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, 0);
	glBindFramebuffer(GL_FRAMEBUFFER, fbo); glViewport(0, 0, w, h);
	glClearColor(0.05f, 0.05f, 0.08f, 1.0f); glClear(GL_COLOR_BUFFER_BIT);
	glBindTexture(GL_TEXTURE_2D, rtt_tex); glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, 0);
	glFinish();
	dump_topdown(w, h, out_path);
	glDeleteFramebuffers(1, &rtt_fbo); glDeleteTextures(1, &rtt_tex); glDeleteTextures(1, &tex);
	glDeleteBuffers(1, &ebo); glDeleteBuffers(1, &vbo); glDeleteVertexArrays(1, &vao);
	glDeleteProgram(prog); glDeleteShader(fs); glDeleteShader(vs);
	CGLDestroyContext(ctx);
}

int main(int argc, char **argv)
{
	if (argc != 3) return 2;
	if (!strcmp(argv[1], "legacy")) render_legacy(argv[2]);
	else if (!strcmp(argv[1], "core")) render_core(argv[2]);
	else return 2;
	return 0;
}
