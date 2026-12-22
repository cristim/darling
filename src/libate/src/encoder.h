/* SPDX-License-Identifier: GPL-3.0-only */
/* The encoder object: the header is the layout of libdispatch's _OS_OBJECT_HEADER (isa, then
 * the two reference counts), which object.m checks. It is spelled out here so host tests build. */
#ifndef DARLING_LIBATE_ENCODER_H
#define DARLING_LIBATE_ENCODER_H

#include <stdint.h>

#include "core/encoder.h"

struct at_encoder {
	const void *isa;
	int volatile ref_cnt;
	int volatile xref_cnt;
	struct ate_config cfg;
};

/* The SPI at_encoder_set_capabilities_mask is not in the public header. */
long at_encoder_set_capabilities_mask(uint64_t first);

#endif
