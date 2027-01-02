/* SPDX-License-Identifier: GPL-3.0-only */
/* Wire messages, separate region descriptors, and bounded binary command stream for DH_KIND_GL (ids 2000-2199).
 * Included by both provider/gl/ and client/dh_client_gl.c. */
#ifndef DH_GL_PROTO_H
#define DH_GL_PROTO_H

#include "dh_proto.h"

#define DH_MSG_GL_CREATE 2000
#define DH_MSG_GL_RESIZE 2001
#define DH_MSG_GL_SUBMIT 2002
#define DH_MSG_GL_SWAP 2003
#define DH_MSG_GL_DESTROY 2004
#define DH_MSG_GL_CREATE_REPLY 2100
#define DH_MSG_GL_RESIZE_REPLY 2101
#define DH_MSG_GL_SUBMIT_REPLY 2102
#define DH_MSG_GL_SWAP_REPLY 2103
#define DH_MSG_GL_DESTROY_REPLY 2104

/* Separate memory objects: guest-writable command stream is isolated from read-only reply and fb regions. */
#define DH_GL_RP_CMD 0
#define DH_GL_RP_REPLY 1
#define DH_GL_RP_FB 2
#define DH_GL_CREATE_PORTS 3u
#define DH_GL_RESIZE_PORTS 1u

#define DH_GL_REGION_GRANULE (16u * 1024u)
#define DH_GL_CMD_MIN (64u * 1024u)
#define DH_GL_CMD_DEFAULT (4u * 1024u * 1024u)
#define DH_GL_CMD_MAX (64u * 1024u * 1024u)
#define DH_GL_REPLY_BYTES (1024u * 1024u)
#define DH_GL_MAX_CMDS 65536u
#define DH_GL_MAX_STR 4096u
#define DH_GL_MAX_LOG (64u * 1024u)
#define DH_GL_MAX_VERTICES 65536u
#define DH_GL_MAX_TEX_DIM 4096u
#define DH_GL_MAX_TEX_DEPTH 256u
#define DH_GL_MAX_TEX_BYTES (32u * 1024u * 1024u)
#define DH_GL_MAX_BUF_BYTES (32u * 1024u * 1024u)
#define DH_GL_MAX_PENDING 8u

#pragma pack(push, 4)
typedef struct { mach_msg_header_t h; dh_gl_desc body; } dh_msg_gl_create;
typedef struct { int32_t status; uint32_t handle, cmd_bytes, reply_bytes, fb_bytes, width, height; } dh_gl_create_reply_body;
typedef struct {
	mach_msg_header_t h;
	mach_msg_body_t b;
	mach_msg_port_descriptor_t ports[DH_GL_CREATE_PORTS];
	dh_gl_create_reply_body body;
} dh_msg_gl_create_reply;

typedef struct { mach_msg_header_t h; uint32_t handle, width, height; } dh_msg_gl_resize;
typedef struct { int32_t status; uint32_t fb_bytes, width, height; } dh_gl_resize_reply_body;
typedef struct {
	mach_msg_header_t h;
	mach_msg_body_t b;
	mach_msg_port_descriptor_t fb;
	dh_gl_resize_reply_body body;
} dh_msg_gl_resize_reply;

typedef struct { mach_msg_header_t h; uint32_t handle, cmd_bytes, reply_cap, flags; } dh_msg_gl_submit;
typedef struct { mach_msg_header_t h; int32_t status; uint32_t reply_len; } dh_msg_gl_submit_reply;

typedef struct { mach_msg_header_t h; uint32_t handle; } dh_msg_gl_swap;
typedef struct { mach_msg_header_t h; int32_t status; uint32_t width, height; } dh_msg_gl_swap_reply;

typedef struct { mach_msg_header_t h; uint32_t handle; } dh_msg_gl_destroy;
typedef struct { mach_msg_header_t h; int32_t status; } dh_msg_gl_destroy_reply;
#pragma pack(pop)

DH_STATIC_ASSERT(sizeof(dh_msg_gl_create) == 64, gl_create_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_create_reply) == 92, gl_create_reply_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_resize) == 36, gl_resize_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_resize_reply) == 56, gl_resize_reply_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_submit) == 40, gl_submit_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_submit_reply) == 32, gl_submit_reply_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_swap) == 28, gl_swap_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_swap_reply) == 36, gl_swap_reply_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_destroy) == 28, gl_destroy_msg);
DH_STATIC_ASSERT(sizeof(dh_msg_gl_destroy_reply) == 28, gl_destroy_reply_msg);

/* Bounded binary command stream packet header (size includes this 8-byte header, always 4-byte aligned). */
typedef struct { uint16_t op, flags; uint32_t size; } dh_gl_cmd_hdr;
DH_STATIC_ASSERT(sizeof(dh_gl_cmd_hdr) == 8, gl_cmd_hdr);

enum dh_gl_op {
	/* State and viewport */
	DH_GL_OP_VIEWPORT = 1,       /* i32 x, y, w, h */
	DH_GL_OP_SCISSOR = 2,        /* i32 x, y, w, h */
	DH_GL_OP_CLEAR_COLOR = 3,    /* f32 r, g, b, a */
	DH_GL_OP_CLEAR = 4,          /* u32 mask */
	DH_GL_OP_ENABLE = 5,         /* u32 cap */
	DH_GL_OP_DISABLE = 6,        /* u32 cap */
	DH_GL_OP_BLEND_FUNC = 7,     /* u32 sfactor, dfactor */
	DH_GL_OP_CULL_FACE = 8,      /* u32 mode */
	DH_GL_OP_DEPTH_FUNC = 9,     /* u32 func */
	DH_GL_OP_DEPTH_MASK = 10,    /* u32 flag */
	DH_GL_OP_COLOR_MASK = 11,    /* u32 r, g, b, a */
	DH_GL_OP_PIXEL_STOREI = 12,  /* u32 pname; i32 param */
	DH_GL_OP_FLUSH = 13,         /* empty */
	DH_GL_OP_FINISH = 14,        /* empty */

	/* OpenGL 2.1 compatibility matrix and immediate mode */
	DH_GL_OP_MATRIX_MODE = 20,   /* u32 mode */
	DH_GL_OP_LOAD_IDENTITY = 21, /* empty */
	DH_GL_OP_LOAD_MATRIXF = 22,  /* f32 m[16] */
	DH_GL_OP_MULT_MATRIXF = 23,  /* f32 m[16] */
	DH_GL_OP_PUSH_MATRIX = 24,   /* empty */
	DH_GL_OP_POP_MATRIX = 25,    /* empty */
	DH_GL_OP_ORTHO = 26,         /* f64 l, r, b, t, n, f */
	DH_GL_OP_FRUSTUM = 27,       /* f64 l, r, b, t, n, f */
	DH_GL_OP_TRANSLATEF = 28,    /* f32 x, y, z */
	DH_GL_OP_ROTATEF = 29,       /* f32 angle, x, y, z */
	DH_GL_OP_SCALEF = 30,        /* f32 x, y, z */
	DH_GL_OP_BEGIN = 31,         /* u32 mode */
	DH_GL_OP_END = 32,           /* empty */
	DH_GL_OP_VERTEX3F = 33,      /* f32 x, y, z */
	DH_GL_OP_COLOR4F = 34,       /* f32 r, g, b, a */
	DH_GL_OP_NORMAL3F = 35,      /* f32 x, y, z */
	DH_GL_OP_TEXCOORD2F = 36,    /* f32 s, t */

	/* Buffers and VAOs (Core 3.2/4.1 + OpenLara APPLE VAOs) */
	DH_GL_OP_GEN_BUFFERS = 40,       /* u32 count -> reply u32 ids[count] */
	DH_GL_OP_DELETE_BUFFERS = 41,    /* u32 count; u32 ids[count] */
	DH_GL_OP_BIND_BUFFER = 42,       /* u32 target, buffer */
	DH_GL_OP_BUFFER_DATA = 43,       /* u32 target, size, usage, has_data; bytes[size] if has_data */
	DH_GL_OP_BUFFER_SUB_DATA = 44,   /* u32 target, offset, size; bytes[size] */
	DH_GL_OP_GEN_VAOS = 45,          /* u32 count -> reply u32 ids[count] */
	DH_GL_OP_DELETE_VAOS = 46,       /* u32 count; u32 ids[count] */
	DH_GL_OP_BIND_VAO = 47,          /* u32 vao */
	DH_GL_OP_ENABLE_ATTRIB = 48,     /* u32 index */
	DH_GL_OP_ATTRIB_PTR = 49,        /* u32 index, type, normalized, stride, offset; i32 size */

	/* Shaders, programs, uniforms */
	DH_GL_OP_CREATE_SHADER = 60,     /* u32 type -> reply u32 id */
	DH_GL_OP_DELETE_SHADER = 61,     /* u32 shader */
	DH_GL_OP_SHADER_SOURCE = 62,     /* u32 shader, len; char src[len] */
	DH_GL_OP_COMPILE_SHADER = 63,    /* u32 shader */
	DH_GL_OP_GET_SHADER_IV = 64,     /* u32 shader, pname -> reply i32 val */
	DH_GL_OP_GET_SHADER_LOG = 65,    /* u32 shader, max_len -> reply u32 len + char[len] */
	DH_GL_OP_CREATE_PROGRAM = 66,    /* empty -> reply u32 id */
	DH_GL_OP_DELETE_PROGRAM = 67,    /* u32 program */
	DH_GL_OP_ATTACH_SHADER = 68,     /* u32 program, shader */
	DH_GL_OP_BIND_ATTRIB_LOC = 69,   /* u32 program, index, len; char name[len] */
	DH_GL_OP_LINK_PROGRAM = 70,      /* u32 program */
	DH_GL_OP_USE_PROGRAM = 71,       /* u32 program */
	DH_GL_OP_GET_PROGRAM_IV = 72,    /* u32 program, pname -> reply i32 val */
	DH_GL_OP_GET_PROGRAM_LOG = 73,   /* u32 program, max_len -> reply u32 len + char[len] */
	DH_GL_OP_GET_UNIFORM_LOC = 74,   /* u32 program, len; char name[len] -> reply i32 loc */
	DH_GL_OP_UNIFORM_1IV = 75,       /* i32 loc; u32 count; i32 vals[count] */
	DH_GL_OP_UNIFORM_4FV = 76,       /* i32 loc; u32 count; f32 vals[4*count] */
	DH_GL_OP_UNIFORM_MAT4FV = 77,    /* i32 loc; u32 count, transpose; f32 vals[16*count] */
	DH_GL_OP_GET_PROG_BINARY = 78,   /* u32 program, max_len -> reply u32 len, fmt + bytes */
	DH_GL_OP_PROGRAM_BINARY = 79,    /* u32 program, fmt, len; bytes[len] */

	/* Textures */
	DH_GL_OP_ACTIVE_TEXTURE = 90,    /* u32 unit */
	DH_GL_OP_GEN_TEXTURES = 91,      /* u32 count -> reply u32 ids[count] */
	DH_GL_OP_DELETE_TEXTURES = 92,   /* u32 count; u32 ids[count] */
	DH_GL_OP_BIND_TEXTURE = 93,      /* u32 target, tex */
	DH_GL_OP_TEX_PARAM_I = 94,       /* u32 target, pname; i32 param */
	DH_GL_OP_TEX_IMAGE_2D = 95,      /* u32 target, level, ifmt, w, h, fmt, type, len; bytes[len] */
	DH_GL_OP_TEX_SUB_IMAGE_2D = 96,  /* u32 target, level, x, y, w, h, fmt, type, len; bytes[len] */
	DH_GL_OP_TEX_IMAGE_3D = 97,      /* u32 target, level, ifmt, w, h, d, fmt, type, len; bytes[len] */
	DH_GL_OP_COPY_TEX_SUB_2D = 98,   /* u32 target, level; i32 xoff, yoff, x, y, w, h */
	DH_GL_OP_GEN_MIPMAP = 99,        /* u32 target */

	/* Framebuffers and renderbuffers (0 always redirects to provider backing FBO) */
	DH_GL_OP_GEN_FBOS = 110,         /* u32 count -> reply u32 ids[count] */
	DH_GL_OP_DELETE_FBOS = 111,      /* u32 count; u32 ids[count] */
	DH_GL_OP_BIND_FBO = 112,         /* u32 target, fb */
	DH_GL_OP_GEN_RBOS = 113,         /* u32 count -> reply u32 ids[count] */
	DH_GL_OP_DELETE_RBOS = 114,      /* u32 count; u32 ids[count] */
	DH_GL_OP_BIND_RBO = 115,         /* u32 target, rb */
	DH_GL_OP_RBO_STORAGE = 116,      /* u32 target, ifmt, w, h */
	DH_GL_OP_FBO_RBO = 117,          /* u32 target, attach, rbotarget, rb */
	DH_GL_OP_FBO_TEX_2D = 118,       /* u32 target, attach, textarget, tex; i32 level */
	DH_GL_OP_CHECK_FBO = 119,        /* u32 target -> reply u32 status */

	/* Draw calls and queries */
	DH_GL_OP_DRAW_ARRAYS = 130,      /* u32 mode; i32 first, count */
	DH_GL_OP_DRAW_ELEMENTS = 131,    /* u32 mode, count, type, offset */
	DH_GL_OP_GET_ERROR = 132,        /* empty -> reply u32 err */
	DH_GL_OP_GET_STRING = 133,       /* u32 name -> reply u32 len + char[len] */
	DH_GL_OP_GET_INTEGERV = 134,     /* u32 pname, count -> reply i32 vals[count] */
	DH_GL_OP_READ_PIXELS = 135,      /* i32 x, y, w, h; u32 fmt, type, max_len -> reply u32 len + bytes */
};

#endif
