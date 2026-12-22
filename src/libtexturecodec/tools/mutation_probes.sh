#!/bin/sh
# Mutation probes: apply one temporary edit at a time to a scratch copy of the
# library and check that the vector or unit tests fail. Usage:
#   tools/mutation_probes.sh SCRATCH_DIR
# Every line of PROBES is: file<TAB>sed expression<TAB>description.
set -u
scratch=${1:?scratch dir}
here=$(cd "$(dirname "$0")/.." && pwd)
PROBES='src/astc_decode.c	s/srgb ? 0x80 : c0/srgb ? 0x80 : 0x80/	alpha and RGB both use 0x80 in sRGB mode (no change for sRGB, breaks linear)
src/astc_decode.c	s/(srgb ? 0x80 : c0)/c0/	sRGB expansion by replication
src/astc_decode.c	s/\* i + 32) >> 6/* i + 31) >> 6/	blend rounding
src/astc_decode.c	s/ds \* x \* (gw - 1) + 32/ds * x * (gw - 1) + 31/	infill rounding
src/astc_decode.c	s/(fs \* ft + 8) >> 4/(fs * ft + 7) >> 4/	bilinear w11 rounding
src/astc_decode.c	s/b->ccs == k/b->ccs == (k ^ 1)/	CCS channel mapping
src/astc_endpoint.c	s/set_contracted(e\[0\], v\[1\], v\[3\], v\[5\], a1)/set_rgba(e[0], v[1], v[3], v[5], a1)/	no blue contraction in direct modes
src/astc_endpoint.c	s/v\[1\] + v\[3\] + v\[5\] >= v\[0\] + v\[2\] + v\[4\]/v[1] + v[3] + v[5] > v[0] + v[2] + v[4]/	direct mode comparison
src/astc_endpoint.c	s/\*a \&= 0x3F;/*a \&= 0x7F;/	bit_transfer mask
src/astc_endpoint.c	s/v\[0\] \* v\[3\] >> 8/v[0] * v[3] >> 7/	base+scale shift
src/astc_partition.c	s/14 - 4 \* i/15 - 4 * i/	partition hash offset
src/astc_partition.c	s/bw \* bh < 31/bw * bh < 30/	small-block threshold
src/astc_ise.c	s/t0 = (((c >> 1) \& 1) << 1)/t0 = (((c >> 0) \& 1) << 1)/	trit unpacking
src/astc_ise.c	s/return unq > 32 ? unq + 1 : unq;/return unq > 33 ? unq + 1 : unq;/	weight 0..64 expansion
src/astc_ise.c	s/replicate(v, r->bits, 6)/replicate(v, r->bits, 5) << 1/	weight bit replication
src/astc_block.c	s/extra = 3 \* np - 4;/extra = 3 * np - 3;/	extra CEM bit count
src/astc_block.c	s/get_bits(blk, 128 - wbits - (uint32_t)extra - 2, 2)/get_bits(blk, 128 - wbits - 2, 2)/	CCS position
src/astc_block.c	s/\*w = b + 6;/*w = b + 5;/	8x8-style block mode row
src/astc_block.c	s/wbits < 24/wbits < 23/	weight bit lower bound
src/astc_block.c	s/wbits > 96/wbits > 97/	weight bit upper bound
src/astc_block.c	s/c\[2\] >= c\[3\]/c[2] > c[3]/	void-extent t equality
src/astc_file.c	s/{ 6, 5, 5 }/{ 6, 5, 6 }/	3D footprint table entry
src/astc_endpoint.c	s/y0 = (v\[1\] << 4) + 8;/y0 = (v[1] << 4) + 7;/	HDR mode 2 swapped branch offset
src/astc_endpoint.c	s/if (v\[1\] < v\[0\]) {/if (v[1] <= v[0]) {/	HDR mode 2 equality branch
src/astc_endpoint.c	s/d = (v\[1\] \& 0x1F) << 2;/d = (v[1] \& 0x1F) << 1;/	HDR mode 3 offset shift
src/astc_endpoint.c	s/((v\[1\] \& 0xF0) << 4)/((v[1] \& 0xE0) << 4)/	HDR mode 3 base mask
src/astc_endpoint.c	s/if (y1 > 0xFFF)/if (y1 > 0x1FFF)/	HDR mode 3 clamp
src/astc_endpoint.c	s/{ 1, 1, 2, 3, 4, 5 }/{ 1, 1, 2, 3, 4, 4 }/	HDR mode 7 shift table
src/astc_endpoint.c	s/if (ohm \& 0x05) red |= x0 << 9;/if (ohm \& 0x05) red |= x0 << 8;/	HDR mode 7 extra bit destination
src/astc_endpoint.c	s/swap_int(&red, &blue);/swap_int(\&red, \&green);/	HDR mode 7 blue major swizzle
src/astc_endpoint.c	s/if (mode != 5) {/if (mode != 4) {/	HDR mode 7 differences
src/astc_endpoint.c	s/(v\[4\] \& 0x7F) << 5, 0x780);/(v[4] \& 0x7F) << 4, 0x780);/	HDR mode 11 direct blue shift
src/astc_endpoint.c	s/{ 7, 6, 7, 6, 5, 6, 5, 6 }/{ 7, 6, 7, 6, 5, 6, 6, 6 }/	HDR mode 11 d bit counts
src/astc_endpoint.c	s/mul = 1 << ((mode >> 1) ^ 3);/mul = 1 << ((mode >> 1) ^ 2);/	HDR mode 11 shift
src/astc_endpoint.c	s/return ((v \& ((1 << n) - 1)) ^ s) - s;/return (v ^ s) - s;/	HDR sign extension mask
src/astc_endpoint.c	s/if (ohm \& 0x5B) vb0 |= x0 << 6;/if (ohm \& 0x5B) vb0 |= x0 << 7;/	HDR mode 11 b0 extra bit
src/astc_endpoint.c	s/if (ohm \& 0xC0) va |= x2 << 11;/if (ohm \& 0xC0) va |= x2 << 10;/	HDR mode 11 a11 extra bit
src/astc_endpoint.c	s/lo\[1\] = va - vb0 - vc - vd0;/lo[1] = va - vb0 - vc + vd0;/	HDR mode 11 e0 green sign
src/astc_endpoint.c	s/(v > 0xFFF ? 0xFFF : v)/(v > 0x1FFF ? 0x1FFF : v)/	HDR 12-bit upper clamp
src/astc_endpoint.c	s/return v < 0 ? 0 : (v > 0xFFF/return v < 0 ? v : (v > 0xFFF/	HDR 12-bit lower clamp
src/astc_endpoint.c	s/e\[0\]\[3\] = v\[6\];/e[0][3] = v[7];/	HDR mode 14 alpha order
src/astc_endpoint.c	s/e\[0\]\[3\] = v6 << 5;/e[0][3] = v6 << 4;/	HDR mode 15 direct alpha shift
src/astc_endpoint.c	s/v7 ^= 0x20 >> mode;/v7 ^= 0x10 >> mode;/	HDR mode 15 alpha sign extension
src/astc_endpoint.c	s/v6 \*= 1 << (4 - mode);/v6 *= 1 << (3 - mode);/	HDR mode 15 alpha shift
src/astc_endpoint.c	s/e\[1\]\[3\] = clamp12(v7);/e[1][3] = v7;/	HDR mode 15 alpha clamp
src/astc_endpoint.c	s/mt = 5 \* m - 2048;/mt = 5 * m - 2047;/	LNS high mantissa branch
src/astc_endpoint.c	s/mt = 4 \* m - 512;/mt = 4 * m - 504;/	LNS middle mantissa branch
src/astc_endpoint.c	s/mt = 3 \* m;/mt = 3 * m + 1;/	LNS low mantissa branch
src/astc_endpoint.c	s/e = (c \& 0xF800) >> 11/e = (c \& 0xF800) >> 12/	LNS exponent field
src/astc_endpoint.c	s/return cf >= 0x7C00 ? 0x7BFFu : cf;/return cf > 0x7C00 ? 0x7BFFu : cf;/	LNS Inf to largest finite
src/astc_endpoint.c	s/\& 0x780;/\& 0x3C0;/	HDR mode 15 alpha bit transfer mask
src/astc_endpoint.c	s/if (ohm \& 0x02) red |= x6 << 9;/if (ohm \& 0x02) red |= x6 << 8;/	HDR mode 7 sub-mode 1 X6 destination
src/astc_endpoint.c	s/if (ohm \& 0x20) vc |= x2 << 7;/if (ohm \& 0x20) vc |= x2 << 6;/	HDR mode 11 sub-mode 5 X2 destination
src/astc_decode.c	s/return 0x3C00;/return 0x3BFF;/	FP16 of UNORM16 65535 is not 1.0
src/astc_decode.c	s/return (uint16_t)(c << 8);/return (uint16_t)(c << 7);/	FP16 subnormal scale of an LDR value
src/astc_decode.c	s/(n - 1) << 10/(n - 2) << 10/	FP16 exponent of an LDR value
src/astc_decode.c	s/c >> (n - 10)/c >> (n - 9)/	FP16 mantissa of an LDR value
src/astc_decode.c	s/if (c == 65535)/if (c >= 65534)/	UNORM16 65534 rounds up to 1.0
src/astc_decode.c	s/(uint32_t)c0 << 4, b/(uint32_t)c0 << 3, b/	HDR endpoint 0 shift
src/astc_decode.c	s/astc_hdr_to_half((a \* (64 - i) + b \* i + 32)/astc_hdr_to_half((a * (64 - i) + b * i + 31)/	HDR interpolation rounding
src/astc_decode.c	s/!(b->cem\[p\] == 14 \&\& k == 3)/!(b->cem[p] == 14 \&\& k == 2)/	mode 14 alpha through the HDR path
src/astc_decode.c	s/if ((hdr >> p \& 1) \&\& !(b->cem/if (!(b->cem/	LDR partition of an HDR block through the HDR path
src/astc_decode.c	s/if ((hdr >> p \& 1) \&\& !hdr_mode)/if (hdr >> p \& 1)/	HDR partition is an error in HDR mode
src/astc_decode.c	s/^\t\t\t\tif (hdr_mode)$/\t\t\t\tif (!hdr_mode)/	LDR texel not converted to half in HDR mode
src/astc_decode.c	s/p <= b->dual/p < b->dual/	second weight plane not infilled
src/astc_decode.c	s/(v \& 0x8000) | 0x7BFF/0x7BFF/	HDR void-extent Inf loses its sign
src/astc_decode.c	s/>= 0x7C00 ?/> 0x7C00 ?/	HDR void-extent Inf kept
src/astc_decode.c	s/if (!b->void_hdr)/if (b->void_hdr)/	void-extent dynamic range flag swapped
src/astc_decode.c	s/{ 0x3C00, 0, 0x3C00, 0x3C00 }/{ 0x3C00, 0, 0x3C00, 0 }/	HDR error colour alpha
src/astc_block.c	s/if (b->void_hdr \&\& !hdr_mode)/if (b->void_hdr)/	HDR void-extent is an error in HDR mode'
detected=0
total=0
printf '%s\n' "$PROBES" | while IFS='	' read -r file expr desc; do
	work="$scratch/probe"
	mkdir -p "$work"
	cp -R "$here/src" "$here/include" "$here/tests" "$here/GNUmakefile" "$work/"
	sed -i "$expr" "$work/$file"
	if cmp -s "$work/$file" "$here/$file"; then
		echo "NOOP     $desc"
		continue
	fi
	if (cd "$work" && make -s test >/dev/null 2>&1); then
		echo "SURVIVED $desc"
	else
		echo "DETECTED $desc"
	fi
	rm -r "$work"
done
