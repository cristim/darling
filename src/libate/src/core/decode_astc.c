/* SPDX-License-Identifier: GPL-3.0-only */
#include "decode.h"

#include <string.h>
#include <texturecodec/texturecodec.h>

#include "texel.h"

/* A strip of a block row is decoded and converted at most this many texels wide, so the buffer is
 * small and has no size to overflow whatever the image size. */
#define STRIP_TEXELS 252
#define MAX_BLOCK 12

/* sRGB EOTF of the 8-bit values the ASTC sRGB operation mode produces (IEC 61966-2-1: c / 12.92
 * up to 0.04045, else ((c + 0.055) / 1.055)^2.4), rounded to float. A table because the domain is
 * 256 values and a table has no initialisation to race; the test recomputes it with powl. */
static const float srgb_to_linear[256] = {
	0.0f, 0.000303526991f, 0.000607053982f, 0.000910580973f, 0.00121410796f, 0.00151763496f,
	0.00182116195f, 0.00212468882f, 0.00242821593f, 0.0027317428f, 0.00303526991f, 0.00334653584f,
	0.00367650739f, 0.00402471703f, 0.00439144205f, 0.00477695325f, 0.00518151652f, 0.00560539169f,
	0.00604883302f, 0.00651209056f, 0.00699541019f, 0.00749903219f, 0.00802319311f, 0.00856812578f,
	0.00913405884f, 0.00972121768f, 0.010329823f, 0.0109600937f, 0.0116122449f, 0.012286488f,
	0.0129830325f, 0.0137020834f, 0.0144438436f, 0.0152085144f, 0.0159962941f, 0.0168073755f,
	0.0176419541f, 0.01850022f, 0.0193823613f, 0.0202885624f, 0.0212190095f, 0.0221738853f,
	0.0231533665f, 0.0241576321f, 0.0251868591f, 0.0262412224f, 0.0273208916f, 0.02842604f,
	0.0295568351f, 0.0307134446f, 0.0318960324f, 0.0331047662f, 0.0343398079f, 0.0356013142f,
	0.0368894488f, 0.0382043719f, 0.0395462364f, 0.0409151986f, 0.0423114114f, 0.043735031f,
	0.045186203f, 0.0466650873f, 0.0481718257f, 0.0497065671f, 0.0512694567f, 0.0528606474f,
	0.054480277f, 0.0561284907f, 0.0578054301f, 0.0595112368f, 0.0612460524f, 0.0630100146f,
	0.064803265f, 0.0666259378f, 0.0684781671f, 0.0703600943f, 0.0722718537f, 0.0742135718f,
	0.0761853829f, 0.078187421f, 0.0802198201f, 0.0822827071f, 0.0843762085f, 0.0865004584f,
	0.0886555836f, 0.0908417106f, 0.0930589661f, 0.0953074694f, 0.097587347f, 0.0998987257f,
	0.102241732f, 0.104616486f, 0.107023105f, 0.10946171f, 0.111932427f, 0.114435375f,
	0.116970666f, 0.119538426f, 0.122138776f, 0.124771819f, 0.127437681f, 0.130136475f,
	0.13286832f, 0.135633335f, 0.138431609f, 0.141263291f, 0.144128472f, 0.147027269f,
	0.149959788f, 0.152926147f, 0.155926466f, 0.158960834f, 0.162029371f, 0.165132195f,
	0.168269396f, 0.171441108f, 0.174647406f, 0.177888423f, 0.18116425f, 0.18447499f,
	0.187820777f, 0.191201687f, 0.194617838f, 0.198069319f, 0.20155625f, 0.205078736f,
	0.208636865f, 0.212230757f, 0.215860501f, 0.219526201f, 0.223227963f, 0.226965874f,
	0.230740055f, 0.23455058f, 0.238397568f, 0.242281124f, 0.246201321f, 0.25015828f,
	0.254152089f, 0.258182853f, 0.262250662f, 0.266355604f, 0.270497799f, 0.274677306f,
	0.278894275f, 0.283148736f, 0.287440836f, 0.291770637f, 0.296138257f, 0.300543785f,
	0.304987311f, 0.309468925f, 0.313988715f, 0.318546772f, 0.323143214f, 0.327778101f,
	0.332451522f, 0.337163627f, 0.341914415f, 0.346704066f, 0.351532608f, 0.356400132f,
	0.361306787f, 0.366252601f, 0.371237695f, 0.376262128f, 0.38132602f, 0.386429429f,
	0.391572475f, 0.396755219f, 0.401977777f, 0.407240212f, 0.412542611f, 0.417885065f,
	0.423267663f, 0.428690493f, 0.434153646f, 0.439657182f, 0.445201188f, 0.450785786f,
	0.456411034f, 0.462076992f, 0.467783809f, 0.473531485f, 0.479320168f, 0.48514995f,
	0.491020858f, 0.496932983f, 0.502886474f, 0.50888133f, 0.514917672f, 0.520995557f,
	0.527115107f, 0.533276379f, 0.539479494f, 0.545724452f, 0.55201143f, 0.558340371f,
	0.564711511f, 0.571124852f, 0.577580452f, 0.584078431f, 0.590618849f, 0.597201765f,
	0.603827357f, 0.610495567f, 0.617206573f, 0.623960376f, 0.630757153f, 0.637596846f,
	0.644479692f, 0.651405632f, 0.658374846f, 0.665387273f, 0.672443151f, 0.679542482f,
	0.686685324f, 0.693871737f, 0.701101899f, 0.708375752f, 0.715693474f, 0.723055124f,
	0.730460763f, 0.73791039f, 0.745404184f, 0.752942204f, 0.760524511f, 0.768151164f,
	0.775822222f, 0.783537805f, 0.791297913f, 0.799102724f, 0.806952238f, 0.814846575f,
	0.822785735f, 0.830769897f, 0.838799f, 0.846873224f, 0.854992628f, 0.863157213f,
	0.871367097f, 0.8796224f, 0.887923121f, 0.896269381f, 0.904661179f, 0.913098633f,
	0.921581864f, 0.930110872f, 0.938685715f, 0.947306514f, 0.955973327f, 0.964686275f,
	0.973445296f, 0.982250571f, 0.991102099f, 1.0f,
};

/* C / 65535 as a float that rounds to the half float the exact quotient rounds to: the quotient
 * rounded to float and then to half can round the wrong way at a tie, so an inexact float is made
 * odd (round to odd), which keeps the sticky information for the following rounding (G13). */
static float unorm16_to_float(uint16_t c)
{
	double d = c / 65535.0;
	float f = (float)d;
	uint32_t u;
	if ((double)f != d) {
		memcpy(&u, &f, sizeof u);
		if (!(u & 1))
			u += (double)f < d ? 1 : -1;
		memcpy(&f, &u, sizeof f);
	}
	return f;
}

enum block_result { BLOCK_OK, BLOCK_BAD, BLOCK_HDR };

/* Decodes one block into bw x bh RGBA floats at out, rows `stride` floats apart. LDR blocks use
 * the 8-bit decoder for 8-bit texels, the sRGB mode plus the EOTF with the flag, and the 16-bit
 * one otherwise (GUESS G13); HDR blocks use the half float decoder. */
static enum block_result decode_block(const uint8_t *blk, const struct ate_block_info *b, bool srgb,
    bool wide, float *out, size_t stride)
{
	uint8_t o8[MAX_BLOCK * MAX_BLOCK * 4];
	uint16_t o16[MAX_BLOCK * MAX_BLOCK * 4];
	int err = 1;
	/* DTC_COMPAT: ImageIO's reading of void-extent blocks (GUESS G14) */
	int mode = DTC_COMPAT | (srgb ? DTC_SRGB : 0);
	uint32_t n = (uint32_t)b->width * b->height;
	bool half = b->is_hdr, u16 = !half && !srgb && wide;
	dtc_status st;

	if (half)
		st = dtc_astc_decode_block_hdr(blk, b->width, b->height, o16, &err);
	else if (u16)
		st = dtc_astc_decode_block16(blk, b->width, b->height, mode, o16, &err);
	else
		st = dtc_astc_decode_block(blk, b->width, b->height, mode, o8, &err);
	if (st != DTC_OK)
		return BLOCK_BAD;
	for (uint32_t i = 0; i < n; i++) {
		float *p = out + (i / b->width) * stride + (i % b->width) * 4;
		for (uint32_t c = 0; c < 4; c++) {
			uint32_t k = i * 4 + c;
			p[c] = half ? ate_half_to_float(o16[k]) : u16 ? unorm16_to_float(o16[k]) :
			    c < 3 && srgb ? srgb_to_linear[o8[k]] : o8[k] / 255.0f;
		}
	}
	if (!err)
		return BLOCK_OK;
	if (half)
		return BLOCK_BAD;
	/* an LDR decoder calls HDR data illegal: the HDR decoder tells the two apart */
	err = 1;
	st = dtc_astc_decode_block_hdr(blk, b->width, b->height, o16, &err);
	return st == DTC_OK && !err ? BLOCK_HDR : BLOCK_BAD;
}

at_error_t ate_decode_astc(const struct ate_config *cfg, const at_block_buffer_t *src,
    const at_texel_region_t *dest, bool flip, bool srgb)
{
	const struct ate_block_info *b = ate_block_info(cfg->block);
	const struct ate_texel_info *t = ate_texel_info(cfg->texel);
	at_size_t v = dest->validSize, n = ate_block_counts(b, v);
	size_t srow = src->rowBytes ? src->rowBytes : (size_t)n.x * b->bytes;
	size_t sslice = src->sliceBytes ? src->sliceBytes : srow * n.y;
	size_t trow = dest->rowBytes ? dest->rowBytes : (size_t)v.x * t->bytes_per_texel;
	size_t tslice = dest->sliceBytes ? dest->sliceBytes : trow * v.y;
	bool wide = t->bytes_per_texel / t->channels > 1;
	bool hdr_seen = false, bad_seen = false;
	uint32_t per_strip = STRIP_TEXELS / b->width;
	float strip[MAX_BLOCK * STRIP_TEXELS * 4];

	for (uint32_t z = 0; z < n.z; z++)
		for (uint32_t by = 0; by < n.y; by++)
			for (uint32_t bx = 0; bx < n.x; bx += per_strip) {
				uint32_t nb = n.x - bx < per_strip ? n.x - bx : per_strip;
				uint32_t x0 = bx * b->width, y0 = by * b->height;
				uint32_t w = nb * b->width, rows = v.y - y0 < b->height ? v.y - y0 : b->height;
				const uint8_t *blk = (const uint8_t *)src->blocks + z * sslice + by * srow +
				    (size_t)bx * b->bytes;
				for (uint32_t k = 0; k < nb; k++) {
					enum block_result r = decode_block(blk + (size_t)k * b->bytes, b, srgb, wide,
					    strip + (size_t)k * b->width * 4, (size_t)w * 4);
					hdr_seen |= r == BLOCK_HDR;
					bad_seen |= r == BLOCK_BAD;
				}
				/* the strip is a region of its own: the rows of this block row, flipped
				 * as a whole so that they land where the flipped image puts them */
				at_texel_region_t sub = {
					(uint8_t *)dest->texels + z * tslice + (flip ? v.y - y0 - rows : y0) * trow +
					    (size_t)x0 * t->bytes_per_texel,
					{v.x - x0 < w ? v.x - x0 : w, rows, 1}, trow, 0};
				at_size_t padded = {w, b->height, 1};
				ate_texels_store(cfg, &sub, flip, padded, !b->is_hdr, strip);
			}
	return hdr_seen ? at_error_hdr_block_format_required : bad_seen ? at_error_invalid_source_data : at_error_success;
}
