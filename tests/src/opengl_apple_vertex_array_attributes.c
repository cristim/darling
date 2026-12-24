// CFLAGS: -framework OpenGL
// Copyright (C) 2026 Darling Team
//
// GL_APPLE_vertex_array_object as cocos2d uses it: an array object records the generic vertex attributes and the
// element array buffer, a new one has neither, and what is bound belongs to the context, not to the thread that bound
// it: applications set up on the main thread and draw on the CVDisplayLink thread. Same results on macOS.
// Draws into a framebuffer object, so no window is needed.
#define GL_GLEXT_PROTOTYPES 1
#include <OpenGL/OpenGL.h>
#include <OpenGL/gl.h>
#include <OpenGL/glext.h>
#include <pthread.h>
#include <stdio.h>
#include <string.h>

static int failures;
#define CHECK(what, ok) do { int good = (ok); printf("%s %s\n", good ? "ok  " : "FAIL", what); failures += !good; } while (0)

static const GLfloat left[] = {-1, -1, -0.1f, -1, -0.1f, 1, -1, 1};
static const GLfloat right[] = {0.1f, -1, 1, -1, 1, 1, 0.1f, 1};
static const GLushort quad[] = {0, 1, 2, 0, 2, 3};
static CGLPixelFormatObj format;
static CGLContextObj context;
static GLuint objects[2], buffers[4], color;

static CGLContextObj make_current(void) {
	CGLContextObj c = NULL;
	GLuint fbo, texture;
	if (CGLCreateContext(format, NULL, &c) || CGLSetCurrentContext(c))
		return NULL;
	glGenFramebuffersEXT(1, &fbo);
	glBindFramebufferEXT(GL_FRAMEBUFFER_EXT, fbo);
	glGenTextures(1, &texture);
	glBindTexture(GL_TEXTURE_2D, texture);
	glTexImage2D(GL_TEXTURE_2D, 0, GL_RGBA, 16, 16, 0, GL_RGBA, GL_UNSIGNED_BYTE, NULL);
	glTexParameteri(GL_TEXTURE_2D, GL_TEXTURE_MIN_FILTER, GL_NEAREST);
	glFramebufferTexture2DEXT(GL_FRAMEBUFFER_EXT, GL_COLOR_ATTACHMENT0_EXT, GL_TEXTURE_2D, texture, 0);
	glViewport(0, 0, 16, 16);
	return c;
}

static GLuint program(void) {
	const char *vertex = "attribute vec2 position; void main() { gl_Position = vec4(position, 0.0, 1.0); }";
	const char *fragment = "uniform vec4 color; void main() { gl_FragColor = color; }";
	GLuint p = glCreateProgram(), v = glCreateShader(GL_VERTEX_SHADER), f = glCreateShader(GL_FRAGMENT_SHADER);
	GLint linked = 0;
	glShaderSource(v, 1, &vertex, NULL);
	glShaderSource(f, 1, &fragment, NULL);
	glCompileShader(v);
	glCompileShader(f);
	glAttachShader(p, v);
	glAttachShader(p, f);
	glBindAttribLocation(p, 0, "position");
	glLinkProgram(p);
	glGetProgramiv(p, GL_LINK_STATUS, &linked);
	return linked ? p : 0;
}

static GLint integer(GLenum name) {
	GLint value = -1;
	glGetIntegerv(name, &value);
	return value;
}

static GLint attribute_of(GLuint index, GLenum name) {
	GLint value = -1;
	glGetVertexAttribiv(index, name, &value);
	return value;
}

static GLint attribute(GLenum name) {
	return attribute_of(0, name);
}

// Draws with the array object only when it has an index buffer: without one the draw would read address 0.
static int draw(GLuint object) {
	glBindVertexArrayAPPLE(object);
	if (integer(GL_ELEMENT_ARRAY_BUFFER_BINDING) == 0)
		return 0;
	glDrawElements(GL_TRIANGLES, 6, GL_UNSIGNED_SHORT, NULL);
	return 1;
}

static int only(int is_left) {
	unsigned char l[4], r[4];
	glReadPixels(3, 8, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, l);
	glReadPixels(12, 8, 1, 1, GL_RGBA, GL_UNSIGNED_BYTE, r);
	return is_left ? l[0] > 200 && r[0] < 50 : l[0] < 50 && r[0] > 200;
}

static void draw_both(const char *first, const char *second) {
	glClear(GL_COLOR_BUFFER_BIT);
	CHECK(first, draw(objects[0]) && only(1));
	glClear(GL_COLOR_BUFFER_BIT);
	CHECK(second, draw(objects[1]) && only(0));
}

// Every property of an array comes back after another object was bound, and binding leaves the rest alone.
static void properties(void) {
	static const GLbyte memory[64];
	const char *extensions = (const char *)glGetString(GL_EXTENSIONS);
	int integers = strstr(extensions, "GL_EXT_gpu_shader4") != NULL, divisors = strstr(extensions, "GL_ARB_instanced_arrays") != NULL;
	GLuint object;
	GLvoid *pointer = NULL, *coordinates = NULL;
	glGenVertexArraysAPPLE(1, &object);
	glBindVertexArrayAPPLE(object);
	glBindBuffer(GL_ARRAY_BUFFER, 0);
	glVertexAttribPointer(2, 3, GL_BYTE, GL_TRUE, 8, memory + 4);
	glEnableVertexAttribArray(2);
	glBindBuffer(GL_ARRAY_BUFFER, buffers[0]);
	if (integers)
		glVertexAttribIPointerEXT(3, 2, GL_SHORT, 12, (GLvoid *)4);
	if (divisors)
		glVertexAttribDivisorARB(3, 5);
	glBindBuffer(GL_ARRAY_BUFFER, 0);
	glClientActiveTexture(GL_TEXTURE1);
	glTexCoordPointer(2, GL_FLOAT, 16, memory + 8);
	glBindBuffer(GL_ARRAY_BUFFER, buffers[2]);
	glBindVertexArrayAPPLE(0);
	CHECK("binding keeps the array buffer", integer(GL_ARRAY_BUFFER_BINDING) == (GLint)buffers[2]);
	CHECK("binding keeps the client texture unit", integer(GL_CLIENT_ACTIVE_TEXTURE) == GL_TEXTURE1);
	CHECK("the attribute is not in the default object", attribute_of(2, GL_VERTEX_ATTRIB_ARRAY_ENABLED) == 0);
	glBindVertexArrayAPPLE(object);
	glGetVertexAttribPointerv(2, GL_VERTEX_ATTRIB_ARRAY_POINTER, &pointer);
	CHECK("an attribute in client memory comes back", pointer == memory + 4 && attribute_of(2, GL_VERTEX_ATTRIB_ARRAY_ENABLED) == 1 &&
		attribute_of(2, GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING) == 0 && attribute_of(2, GL_VERTEX_ATTRIB_ARRAY_SIZE) == 3 &&
		attribute_of(2, GL_VERTEX_ATTRIB_ARRAY_TYPE) == GL_BYTE && attribute_of(2, GL_VERTEX_ATTRIB_ARRAY_STRIDE) == 8 &&
		attribute_of(2, GL_VERTEX_ATTRIB_ARRAY_NORMALIZED) == 1);
	if (integers)
		CHECK("an integer attribute comes back", attribute_of(3, GL_VERTEX_ATTRIB_ARRAY_INTEGER_EXT) == 1 &&
			attribute_of(3, GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING) == (GLint)buffers[0]);
	if (divisors)
		CHECK("a divisor comes back", attribute_of(3, GL_VERTEX_ATTRIB_ARRAY_DIVISOR_ARB) == 5);
	glGetPointerv(GL_TEXTURE_COORD_ARRAY_POINTER, &coordinates);
	CHECK("texture coordinates come back", coordinates == memory + 8 && integer(GL_TEXTURE_COORD_ARRAY_STRIDE) == 16);
	glClientActiveTexture(GL_TEXTURE0);
	glDeleteVertexArraysAPPLE(1, &object);
	glBindBuffer(GL_ARRAY_BUFFER, 0);
}

static void *other_thread(void *unused) {
	CGLSetCurrentContext(context);
	CHECK("another thread finds the second object bound", integer(GL_VERTEX_ARRAY_BINDING_APPLE) == (GLint)objects[1]);
	draw_both("another thread draws the first object", "another thread draws the second object");
	glBindVertexArrayAPPLE(0);
	glFlush();
	CGLSetCurrentContext(NULL);
	return unused;
}

int main(void) {
	CGLPixelFormatAttribute wanted[] = {kCGLPFAColorSize, (CGLPixelFormatAttribute)24, (CGLPixelFormatAttribute)0};
	GLint count;
	GLuint shader, fresh;
	pthread_t thread;
	setvbuf(stdout, NULL, _IONBF, 0);
	if (CGLChoosePixelFormat(wanted, &format, &count) || !format || !(context = make_current()) || !(shader = program())) {
		printf("SKIP no OpenGL context with shaders\n");
		return 0;
	}
	printf("%s, %s\n", glGetString(GL_RENDERER), glGetString(GL_VERSION));
	glUseProgram(shader);
	color = glGetUniformLocation(shader, "color");
	glUniform4f(color, 1, 1, 1, 1);
	glClearColor(0, 0, 0, 1);

	glGenVertexArraysAPPLE(2, objects);
	glGenBuffers(4, buffers);
	for (int i = 0; i < 2; i++) {
		glBindVertexArrayAPPLE(objects[i]);
		glBindBuffer(GL_ARRAY_BUFFER, buffers[2 * i]);
		glBufferData(GL_ARRAY_BUFFER, sizeof left, i ? right : left, GL_STATIC_DRAW);
		glEnableVertexAttribArray(0);
		glVertexAttribPointer(0, 2, GL_FLOAT, GL_FALSE, 0, NULL);
		glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, buffers[2 * i + 1]);
		glBufferData(GL_ELEMENT_ARRAY_BUFFER, sizeof quad, quad, GL_STATIC_DRAW);
		glBindVertexArrayAPPLE(0);
		glBindBuffer(GL_ARRAY_BUFFER, 0);
		glBindBuffer(GL_ELEMENT_ARRAY_BUFFER, 0);
	}
	CHECK("the default object has no attribute array", attribute(GL_VERTEX_ATTRIB_ARRAY_ENABLED) == 0);
	draw_both("the first object draws its own attributes", "the second object draws its own attributes");

	properties();
	glGenVertexArraysAPPLE(1, &fresh);
	glBindVertexArrayAPPLE(fresh);
	CHECK("a new object has no element array buffer", integer(GL_ELEMENT_ARRAY_BUFFER_BINDING) == 0);
	CHECK("a new object has no attribute array", attribute(GL_VERTEX_ATTRIB_ARRAY_ENABLED) == 0);
	CHECK("a new object has no attribute buffer", attribute(GL_VERTEX_ATTRIB_ARRAY_BUFFER_BINDING) == 0);

	glBindVertexArrayAPPLE(objects[1]);
	glDeleteVertexArraysAPPLE(1, &fresh);
	CHECK("deleting another object keeps the bound one", integer(GL_VERTEX_ARRAY_BINDING_APPLE) == (GLint)objects[1]);

	// The second object stays bound in this context while another context is used.
	CGLContextObj second = make_current();
	CHECK("a new context has no object bound", second && integer(GL_VERTEX_ARRAY_BINDING_APPLE) == 0);
	CHECK("a new context has no element array buffer", integer(GL_ELEMENT_ARRAY_BUFFER_BINDING) == 0);
	CGLSetCurrentContext(context);
	CHECK("the first context keeps its element array buffer", integer(GL_ELEMENT_ARRAY_BUFFER_BINDING) == (GLint)buffers[3]);
	glFlush();
	CGLSetCurrentContext(NULL);
	pthread_create(&thread, NULL, other_thread, NULL);
	pthread_join(thread, NULL);

	CGLSetCurrentContext(context);
	CHECK("this thread finds no object bound afterwards", integer(GL_VERTEX_ARRAY_BINDING_APPLE) == 0);
	draw_both("this thread draws the first object again", "this thread draws the second object again");
	glDeleteVertexArraysAPPLE(1, &objects[1]);
	CHECK("deleting the bound object binds the default one", integer(GL_VERTEX_ARRAY_BINDING_APPLE) == 0 &&
		integer(GL_ELEMENT_ARRAY_BUFFER_BINDING) == 0 && attribute(GL_VERTEX_ATTRIB_ARRAY_ENABLED) == 0);
	CHECK("no OpenGL error", glGetError() == GL_NO_ERROR);
	printf("%d failed\n", failures);
	return failures != 0;
}
