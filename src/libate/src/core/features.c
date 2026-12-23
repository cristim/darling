/* SPDX-License-Identifier: GPL-3.0-only */
/* at_block_get_features: what a texel format needs to hold the content of a block array. Block
 * layouts follow the Khronos Data Format Specification 1.4 (BC1 to BC3 section 18, BC7 section
 * 20.1); ASTC and BC6H blocks go through their decoders. The choices the SDK header leaves open
 * are GUESS G23 to G25. */
#include <texturecodec/texturecodec.h>

#include "decode.h"
#include "formats.h"

struct summary {
	unsigned channels;
	bool alpha, hdr;
};

static uint64_t load_le(const uint8_t *p, unsigned n)
{
	uint64_t v = 0;
	for (unsigned i = 0; i < n; i++)
		v |= (uint64_t)p[i] << (8 * i);
	return v;
}

/* The answer without looking at any block. Signed formats leave [0, 1], so they count as HDR. An
 * ASTC array may hold HDR blocks whichever of the two enums names it, so it does too. */
static struct summary guess(at_block_format_t format, const struct ate_block_info *b)
{
	struct summary s = {3, true, b->is_astc || b->is_hdr || b->is_signed};

	if (format == at_block_format_bc4 || format == at_block_format_bc4s)
		s.channels = 1;
	if (format == at_block_format_bc5 || format == at_block_format_bc5s)
		s.channels = 2;
	if (format >= at_block_format_bc4 && format <= at_block_format_bc6u)
		s.alpha = false;
	return s;
}

/* The scanners add what the texels (x < cols, y < rows) of one block need to *s. */

static void scan_astc(const uint8_t *blk, const struct ate_block_info *b, unsigned cols,
    unsigned rows, struct summary *s)
{
	uint16_t t[DTC_ASTC_MAX_BLOCK_DIM * DTC_ASTC_MAX_BLOCK_DIM * 4];
	uint16_t opaque = 0xFFFF;
	int err = 1;

	/* strict, so that a void extent block the HDR decoder rejects is rejected here too */
	dtc_astc_decode_block16(blk, b->width, b->height, 0, t, &err);
	if (err) {
		/* HDR data or an illegal block: only the former decodes in HDR mode */
		dtc_astc_decode_block_hdr(blk, b->width, b->height, t, &err);
		if (!err) {
			s->hdr = true;
			opaque = 0x3C00;
		} else {
			/* decompress still reads some of these as a colour (G14): its alpha counts */
			s->channels = 3;
			dtc_astc_decode_block16(blk, b->width, b->height, DTC_COMPAT, t, &err);
		}
	}
	for (unsigned y = 0; y < rows; y++)
		for (unsigned x = 0; x < cols; x++) {
			const uint16_t *p = t + 4 * (y * b->width + x);
			if (p[0] != p[1] || p[1] != p[2])
				s->channels = 3;
			if (p[3] != opaque)
				s->alpha = true;
		}
}

/* The 8 byte colour half of BC1, BC2 and BC3. Only BC1 (punch_through) has the three colour mode
 * with transparent black. */
static void scan_colour(const uint8_t *blk, bool punch_through, unsigned cols, unsigned rows,
    struct summary *s)
{
	static const uint8_t four[4][2] = {{1, 0}, {0, 1}, {2, 1}, {1, 2}};
	static const uint8_t three[4][2] = {{1, 0}, {0, 1}, {1, 1}, {0, 0}};
	unsigned c0 = (unsigned)load_le(blk, 2), c1 = (unsigned)load_le(blk + 2, 2);
	uint32_t bits = (uint32_t)load_le(blk + 4, 4);
	bool three_mode = punch_through && c0 <= c1;

	for (unsigned y = 0; y < rows; y++)
		for (unsigned x = 0; x < cols; x++) {
			unsigned code = (bits >> (2 * (4 * y + x))) & 3;
			const uint8_t *w = three_mode ? three[code] : four[code];
			unsigned r = w[0] * (c0 >> 11) + w[1] * (c1 >> 11);
			unsigned g = w[0] * ((c0 >> 5) & 63) + w[1] * ((c1 >> 5) & 63);
			unsigned bl = w[0] * (c0 & 31) + w[1] * (c1 & 31);

			/* r / 31 == g / 63 == bl / 31 */
			if (r != bl || 63 * r != 31 * g)
				s->channels = 3;
			if (three_mode && code == 3)
				s->alpha = true;
		}
}

static void scan_bc2_alpha(const uint8_t *blk, unsigned cols, unsigned rows, struct summary *s)
{
	uint64_t a = load_le(blk, 8);

	for (unsigned y = 0; y < rows; y++)
		for (unsigned x = 0; x < cols; x++)
			if (((a >> (4 * (4 * y + x))) & 15) != 15)
				s->alpha = true;
}

static void scan_bc3_alpha(const uint8_t *blk, unsigned cols, unsigned rows, struct summary *s)
{
	unsigned a0 = blk[0], a1 = blk[1];
	uint64_t bits = load_le(blk + 2, 6);

	for (unsigned y = 0; y < rows; y++)
		for (unsigned x = 0; x < cols; x++) {
			unsigned code = (unsigned)(bits >> (3 * (4 * y + x))) & 7;
			/* a0 > a1: interpolated codes stay below a0; else code 6 is 0 and code 7 is 1 */
			bool opaque = code == 0 ? a0 == 255 : code == 1 ? a1 == 255 :
			    a0 <= a1 && (code == 7 || (code < 6 && a0 == 255));
			if (!opaque)
				s->alpha = true;
		}
}

static void scan_bc6(const uint8_t *blk, bool is_signed, unsigned cols, unsigned rows,
    struct summary *s)
{
	uint16_t t[16 * 4];

	ate_decode_bc6_block(blk, is_signed, t, 16);
	for (unsigned y = 0; y < rows; y++)
		for (unsigned x = 0; x < cols; x++) {
			const uint16_t *p = t + 16 * y + 4 * x;
			if (p[0] != p[1] || p[1] != p[2])
				s->channels = 3;
		}
}

static void scan_block(const uint8_t *blk, at_block_format_t format,
    const struct ate_block_info *b, unsigned cols, unsigned rows, struct summary *s)
{
	switch (format) {
	case at_block_format_bc1:
		scan_colour(blk, true, cols, rows, s);
		break;
	case at_block_format_bc2:
		scan_bc2_alpha(blk, cols, rows, s);
		scan_colour(blk + 8, false, cols, rows, s);
		break;
	case at_block_format_bc3:
		scan_bc3_alpha(blk, cols, rows, s);
		scan_colour(blk + 8, false, cols, rows, s);
		break;
	case at_block_format_bc6:
	case at_block_format_bc6u:
		scan_bc6(blk, b->is_signed, cols, rows, s);
		break;
	case at_block_format_bc7:
		/* only the mode is read: modes 0 to 3 have no alpha bits, the colour is assumed */
		s->channels = 3;
		if (!(blk[0] & 0x0F))
			s->alpha = true;
		break;
	default:
		scan_astc(blk, b, cols, rows, s);
	}
}

/* Saturating, so that a size beyond size_t reads as "more than any buffer". */
static size_t mul_sat(size_t a, size_t b)
{
	size_t r;
	return __builtin_mul_overflow(a, b, &r) ? SIZE_MAX : r;
}

static size_t add_sat(size_t a, size_t b)
{
	size_t r;
	return __builtin_add_overflow(a, b, &r) ? SIZE_MAX : r;
}

at_block_features_t at_block_get_features(at_block_format_t blockType, at_block_buffer_t *src,
    at_size_t validSize, size_t size, size_t *outSize, at_flags_t flags)
{
	const struct ate_block_info *b = ate_block_info(blockType);
	at_block_features_t f = {0};

	(void)flags;
	if (!b) {
		if (outSize)
			*outSize = 0;
		return f;
	}

	at_size_t n = ate_block_counts(b, validSize);
	size_t row = src && src->rowBytes ? src->rowBytes : mul_sat(n.x, b->bytes);
	size_t slice = src && src->sliceBytes ? src->sliceBytes : mul_sat(row, n.y);
	size_t needed = 0;
	if (src) {
		src->rowBytes = row;
		src->sliceBytes = slice;
	}
	if (n.x && n.y && n.z)
		needed = add_sat(add_sat(mul_sat(n.z - 1, slice), mul_sat(n.y - 1, row)),
		    mul_sat(n.x, b->bytes));
	if (outSize)
		*outSize = needed;

	struct summary s = {1, false, !b->is_astc && (b->is_hdr || b->is_signed)};
	/* BC4 and BC5 have nothing to find out: their channels are the format's */
	bool scan = src && src->blocks && needed &&
	    !(blockType >= at_block_format_bc4 && blockType <= at_block_format_bc5s);
	bool seen = false;

	/* offsets grow with z, y and x, so each loop stops at the first block past size */
	for (uint32_t z = 0; scan && z < n.z; z++) {
		size_t zoff = mul_sat(z, slice);
		if (zoff >= size)
			break;
		for (uint32_t y = 0; y < n.y; y++) {
			size_t yoff = add_sat(zoff, mul_sat(y, row));
			if (yoff >= size)
				break;
			for (uint32_t x = 0; x < n.x; x++) {
				size_t off = add_sat(yoff, mul_sat(x, b->bytes));
				if (off >= size || size - off < b->bytes)
					break;
				uint32_t cols = validSize.x - x * b->width, rows = validSize.y - y * b->height;
				scan_block((const uint8_t *)src->blocks + off, blockType, b,
				    cols < b->width ? cols : b->width, rows < b->height ? rows : b->height, &s);
				seen = true;
			}
		}
	}
	if (!seen)
		s = guess(blockType, b);

	f.numColorChannels = s.channels;
	f.log2BlockBytes = b->bytes == 8 ? 3 : 4;
	f.blockWidth = b->width;
	f.blockHeight = b->height;
	f.isHDR = s.hdr;
	f.hasAlpha = s.alpha;
	return f;
}
