// SPDX-License-Identifier: GPL-3.0-only
// BC1, BC4 and BC5 through rgbcx and BC7 through bc7enc, both of bc7enc_rdo (MIT or public domain).
#include <pthread.h>

#include "bc7enc.h"
#include "rgbcx.h"

#include "encode.h"

static void init()
{
	rgbcx::init();
	bc7enc_compress_block_init();
}

void ate_encode_bc_vendor(at_block_format_t format, const uint8_t rgba[64], bool best,
    bool equal_weights, uint8_t *block) ATE_NOEXCEPT
{
	// neither library guards its tables
	static pthread_once_t once = PTHREAD_ONCE_INIT;
	pthread_once(&once, init);

	switch (format) {
	case at_block_format_bc1:
		// three colour blocks, but no transparent texels for black
		rgbcx::encode_bc1(best ? rgbcx::MAX_LEVEL : 2, block, rgba, true, false);
		break;
	case at_block_format_bc4:
		if (best)
			rgbcx::encode_bc4_hq(block, rgba);
		else
			rgbcx::encode_bc4(block, rgba);
		break;
	case at_block_format_bc5:
		if (best)
			rgbcx::encode_bc5_hq(block, rgba);
		else
			rgbcx::encode_bc5(block, rgba);
		break;
	default: { // BC7
		bc7enc_compress_block_params p;
		bc7enc_compress_block_params_init(&p); // perceptual weights
		if (equal_weights)
			bc7enc_compress_block_params_init_linear_weights(&p);
		if (best) {
			p.m_uber_level = BC7ENC_MAX_UBER_LEVEL;
			p.m_mode17_partition_estimation_filterbank = false;
		} else {
			p.m_max_partitions = 0; // no mode 1
		}
		bc7enc_compress_block(block, rgba, &p);
	}
	}
}
