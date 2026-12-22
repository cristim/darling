# HDR reference vectors

20 files: footprints 4x4, 6x6, 8x8, 10x8 and 12x12, profiles `-ch` (HDR RGB, LDR alpha) and `-cH`
(HDR RGBA), presets `-exhaustive` and `-medium`. Each image is 8x8 blocks, every block a different
synthetic pattern (see `tools/gen_hdr_vectors.py`), so the whole image is whole blocks and the
decompressed `.f16` file maps block by block onto the `.astc` file.

Regenerate in CI (the generator needs the astcenc x64 release binary, hash in `PROVENANCE.md`):

    python3 -I tools/gen_hdr_vectors.py /path/to/astcenc-avx2 tests/vectors-hdr /path/to/scratch

Coverage counted over the set (`test_astc_hdr_endpoint`): endpoint modes 2, 3, 7, 11, 14 and 15,
one to three partitions. What the files check end to end for T5h-a, and what they do not, is in
the comment at the top of `tests/test_astc_hdr_endpoint.c`.
