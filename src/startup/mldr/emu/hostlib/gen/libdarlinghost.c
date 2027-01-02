// Written by hand in hostlib-gen.py's format from libdarlinghost.hostlib and darlinghost.h (the generator does not run on macOS):
// hostlib_gen_check.py rebuilds it and fails on any difference, so change it with that script's --write.
// The functions libdarlinghost.dylib exports, with their types in the i386, x86_64 and ppc32 ABIs.

#include "../../emu_hostlib.h"

static const char strings[] =
	"\0" "int (unsigned int, unsigned int, dh_audio_clock_t *)\0" "int\0" "unsigned int\0" "dh_audio_clock_t *\0"
	"dh_audio_clock_t\0" "int (unsigned int, unsigned int)\0" "int (unsigned int, dh_audio_device_info *)\0"
	"dh_audio_device_info *\0" "dh_audio_device_info\0" "int (unsigned int, dh_audio_desc *, unsigned int *)\0"
	"dh_audio_desc *\0" "dh_audio_desc\0" "unsigned int *\0"
	"int (unsigned int, unsigned int, void *, unsigned int, unsigned int *)\0" "void *\0" "void\0"
	"int (unsigned int, unsigned int, const void *, unsigned int, unsigned int, unsigned int *)\0" "const void *\0"
	"const void\0" "int (unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *)\0"
	"int (unsigned int)\0" "int (unsigned int, unsigned int, unsigned int *)\0"
	"int (unsigned int, unsigned int, const dh_event *)\0" "const dh_event *\0" "dh_event\0" "const dh_event\0"
	"int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *)\0"
	"int (unsigned int, const dh_menu_item *, unsigned int, const void *, unsigned int, unsigned int *)\0"
	"const dh_menu_item *\0" "dh_menu_item\0" "const dh_menu_item\0"
	"int (unsigned int, unsigned int, dh_event *, unsigned int)\0" "dh_event *\0"
	"int (unsigned int, unsigned int, const dh_present_desc *, const void *, unsigned int, const dh_rect *, unsigned int)\0"
	"const dh_present_desc *\0" "dh_present_desc\0" "const dh_present_desc\0" "const dh_rect *\0" "dh_rect\0"
	"const dh_rect\0"
	"int (unsigned int, unsigned int, void *, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *)\0"
	"int (unsigned int, unsigned int, dh_screen_info_t *)\0" "dh_screen_info_t *\0" "dh_screen_info_t\0"
	"int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int, unsigned int)\0"
	"int (unsigned int, const dh_test_target *, const dh_event *)\0" "const dh_test_target *\0" "dh_test_target\0"
	"const dh_test_target\0"
	"int (unsigned int, const dh_test_target *, void *, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *)\0"
	"int (unsigned int, unsigned int, unsigned int)\0"
	"int (unsigned int, unsigned int, unsigned int, void *, unsigned int, const dh_plane_layout *)\0"
	"const dh_plane_layout *\0" "dh_plane_layout\0" "unsigned int[3]\0" "const dh_plane_layout\0"
	"int (unsigned int, const dh_vdec_desc *, const void *, unsigned int, unsigned int *)\0" "const dh_vdec_desc *\0"
	"dh_vdec_desc\0" "const dh_vdec_desc\0" "int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int)\0"
	"int (unsigned int, unsigned int, dh_vdec_frame *, unsigned int)\0" "dh_vdec_frame *\0" "dh_vdec_frame\0"
	"int (unsigned int, unsigned int, const dh_vdec_record *, const void *, unsigned int, unsigned int)\0"
	"const dh_vdec_record *\0" "dh_vdec_record\0" "const dh_vdec_record\0"
	"int (unsigned int, const dh_window_desc *, unsigned int *)\0" "const dh_window_desc *\0" "dh_window_desc\0"
	"const dh_window_desc\0"
	"int (unsigned int, unsigned int, unsigned int, const dh_window_desc *, const void *, unsigned int)\0" "ticks_lo\0"
	"ticks_hi\0" "frames_lo\0" "frames_hi\0" "consumed_lo\0" "consumed_hi\0" "rate_hz\0" "period_frames\0"
	"latency_frames\0" "timebase_numer\0" "timebase_denom\0" "underruns\0" "flags\0" "generation\0" "channels\0"
	"format\0" "latency_us\0" "ring_frames\0" "type\0" "x\0" "y\0" "code\0" "mods\0" "time_lo\0" "time_hi\0" "number\0"
	"parent\0" "kind\0" "state\0" "key\0" "title_off\0" "title_len\0" "w\0" "h\0" "stride_px\0" "scale_pct\0"
	"refresh_mhz\0" "vis_x\0" "vis_y\0" "vis_w\0" "vis_h\0" "pidversion_lo\0" "pidversion_hi\0" "win\0" "n_planes\0"
	"dst_offset\0" "bytes_per_row\0" "codec\0" "out_format\0" "ring_bytes\0" "slots\0" "slot\0" "status\0" "host_status\0"
	"pts_lo\0" "pts_hi\0" "dur_lo\0" "dur_hi\0" "timescale\0" "token_lo\0" "token_hi\0" "pixel_format\0"
	"cicp_primaries\0" "cicp_transfer\0" "cicp_matrix\0" "full_range\0" "plane_offset\0" "plane_bytes_per_row\0"
	"plane_height\0" "len\0" "dts_lo\0" "dts_hi\0" "max_w\0" "max_h\0" "style\0" "pixel_order\0" "alpha\0"
	"dh_audio_clock\0" "dh_audio_close\0" "dh_audio_get_device\0" "dh_audio_open\0" "dh_audio_read_offscreen\0"
	"dh_audio_write\0" "dh_connect\0" "dh_disconnect\0" "dh_doorbell_port\0" "dh_inject_event\0" "dh_map\0"
	"dh_menu_set\0" "dh_next_event\0" "dh_present\0" "dh_quit_answer\0" "dh_readback\0" "dh_screen_info\0" "dh_sync\0"
	"dh_test_inject\0" "dh_test_readback\0" "dh_unmap\0" "dh_vdec_copy_frame\0" "dh_vdec_create\0" "dh_vdec_destroy\0"
	"dh_vdec_flush\0" "dh_vdec_next\0" "dh_vdec_release\0" "dh_vdec_submit\0" "dh_window_create\0" "dh_window_destroy\0"
	"dh_window_set\0"
	;

static const struct emu_hl_type types[] = {
	/* 0 */ { EMU_HL_FUNCTION, 0, 1, 0, 3, { 0, 0, 0 }, { 0, 0, 0 }, 1 /* int (unsigned int, unsigned int, dh_audio_clock_t *) */ },
	/* 1 */ { EMU_HL_SINT, EMU_HL_F_SAME, 0, 0, 0, { 4, 4, 4 }, { 4, 4, 4 }, 54 /* int */ },
	/* 2 */ { EMU_HL_UINT, EMU_HL_F_SAME, 0, 0, 0, { 4, 4, 4 }, { 4, 4, 4 }, 58 /* unsigned int */ },
	/* 3 */ { EMU_HL_POINTER, 0, 4, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 71 /* dh_audio_clock_t * */ },
	/* 4 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 0, 12, { 48, 48, 48 }, { 4, 4, 4 }, 90 /* dh_audio_clock_t */ },
	/* 5 */ { EMU_HL_FUNCTION, 0, 1, 3, 2, { 0, 0, 0 }, { 0, 0, 0 }, 107 /* int (unsigned int, unsigned int) */ },
	/* 6 */ { EMU_HL_FUNCTION, 0, 1, 5, 2, { 0, 0, 0 }, { 0, 0, 0 }, 140 /* int (unsigned int, dh_audio_device_info *) */ },
	/* 7 */ { EMU_HL_POINTER, 0, 8, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 183 /* dh_audio_device_info * */ },
	/* 8 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 12, 5, { 20, 20, 20 }, { 4, 4, 4 }, 206 /* dh_audio_device_info */ },
	/* 9 */ { EMU_HL_FUNCTION, 0, 1, 7, 3, { 0, 0, 0 }, { 0, 0, 0 }, 227 /* int (unsigned int, dh_audio_desc *, unsigned int *) */ },
	/* 10 */ { EMU_HL_POINTER, 0, 11, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 279 /* dh_audio_desc * */ },
	/* 11 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 17, 7, { 28, 28, 28 }, { 4, 4, 4 }, 295 /* dh_audio_desc */ },
	/* 12 */ { EMU_HL_POINTER, 0, 2, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 309 /* unsigned int * */ },
	/* 13 */ { EMU_HL_FUNCTION, 0, 1, 10, 5, { 0, 0, 0 }, { 0, 0, 0 }, 324 /* int (unsigned int, unsigned int, void *, unsigned int, unsigned int *) */ },
	/* 14 */ { EMU_HL_POINTER, 0, 15, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 395 /* void * */ },
	/* 15 */ { EMU_HL_VOID, 0, 0, 0, 0, { 0, 0, 0 }, { 0, 0, 0 }, 402 /* void */ },
	/* 16 */ { EMU_HL_FUNCTION, 0, 1, 15, 6, { 0, 0, 0 }, { 0, 0, 0 }, 407 /* int (unsigned int, unsigned int, const void *, unsigned int, unsigned int, unsigned int *) */ },
	/* 17 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 18, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 498 /* const void * */ },
	/* 18 */ { EMU_HL_VOID, 0, 0, 0, 0, { 0, 0, 0 }, { 0, 0, 0 }, 511 /* const void */ },
	/* 19 */ { EMU_HL_FUNCTION, 0, 1, 21, 5, { 0, 0, 0 }, { 0, 0, 0 }, 522 /* int (unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *) */ },
	/* 20 */ { EMU_HL_FUNCTION, 0, 1, 26, 1, { 0, 0, 0 }, { 0, 0, 0 }, 603 /* int (unsigned int) */ },
	/* 21 */ { EMU_HL_FUNCTION, 0, 1, 27, 3, { 0, 0, 0 }, { 0, 0, 0 }, 622 /* int (unsigned int, unsigned int, unsigned int *) */ },
	/* 22 */ { EMU_HL_FUNCTION, 0, 1, 30, 3, { 0, 0, 0 }, { 0, 0, 0 }, 671 /* int (unsigned int, unsigned int, const dh_event *) */ },
	/* 23 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 25, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 722 /* const dh_event * */ },
	/* 24 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 24, 8, { 32, 32, 32 }, { 4, 4, 4 }, 739 /* dh_event */ },
	/* 25 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 24, 8, { 32, 32, 32 }, { 4, 4, 4 }, 748 /* const dh_event */ },
	/* 26 */ { EMU_HL_FUNCTION, 0, 1, 33, 7, { 0, 0, 0 }, { 0, 0, 0 }, 763 /* int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *) */ },
	/* 27 */ { EMU_HL_FUNCTION, 0, 1, 40, 6, { 0, 0, 0 }, { 0, 0, 0 }, 872 /* int (unsigned int, const dh_menu_item *, unsigned int, const void *, unsigned int, unsigned int *) */ },
	/* 28 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 30, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 971 /* const dh_menu_item * */ },
	/* 29 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 32, 8, { 32, 32, 32 }, { 4, 4, 4 }, 992 /* dh_menu_item */ },
	/* 30 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 32, 8, { 32, 32, 32 }, { 4, 4, 4 }, 1005 /* const dh_menu_item */ },
	/* 31 */ { EMU_HL_FUNCTION, 0, 1, 46, 4, { 0, 0, 0 }, { 0, 0, 0 }, 1024 /* int (unsigned int, unsigned int, dh_event *, unsigned int) */ },
	/* 32 */ { EMU_HL_POINTER, 0, 24, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1083 /* dh_event * */ },
	/* 33 */ { EMU_HL_FUNCTION, 0, 1, 50, 7, { 0, 0, 0 }, { 0, 0, 0 }, 1094 /* int (unsigned int, unsigned int, const dh_present_desc *, const void *, unsigned int, const dh_rect *, unsigned int) */ },
	/* 34 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 36, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1211 /* const dh_present_desc * */ },
	/* 35 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 40, 5, { 20, 20, 20 }, { 4, 4, 4 }, 1235 /* dh_present_desc */ },
	/* 36 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 40, 5, { 20, 20, 20 }, { 4, 4, 4 }, 1251 /* const dh_present_desc */ },
	/* 37 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 39, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1273 /* const dh_rect * */ },
	/* 38 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 45, 4, { 16, 16, 16 }, { 4, 4, 4 }, 1289 /* dh_rect */ },
	/* 39 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 45, 4, { 16, 16, 16 }, { 4, 4, 4 }, 1297 /* const dh_rect */ },
	/* 40 */ { EMU_HL_FUNCTION, 0, 1, 57, 8, { 0, 0, 0 }, { 0, 0, 0 }, 1311 /* int (unsigned int, unsigned int, void *, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *) */ },
	/* 41 */ { EMU_HL_FUNCTION, 0, 1, 65, 3, { 0, 0, 0 }, { 0, 0, 0 }, 1428 /* int (unsigned int, unsigned int, dh_screen_info_t *) */ },
	/* 42 */ { EMU_HL_POINTER, 0, 43, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1481 /* dh_screen_info_t * */ },
	/* 43 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 49, 10, { 40, 40, 40 }, { 4, 4, 4 }, 1500 /* dh_screen_info_t */ },
	/* 44 */ { EMU_HL_FUNCTION, 0, 1, 68, 6, { 0, 0, 0 }, { 0, 0, 0 }, 1517 /* int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int, unsigned int) */ },
	/* 45 */ { EMU_HL_FUNCTION, 0, 1, 74, 3, { 0, 0, 0 }, { 0, 0, 0 }, 1606 /* int (unsigned int, const dh_test_target *, const dh_event *) */ },
	/* 46 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 48, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1667 /* const dh_test_target * */ },
	/* 47 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 59, 3, { 12, 12, 12 }, { 4, 4, 4 }, 1690 /* dh_test_target */ },
	/* 48 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 59, 3, { 12, 12, 12 }, { 4, 4, 4 }, 1705 /* const dh_test_target */ },
	/* 49 */ { EMU_HL_FUNCTION, 0, 1, 77, 8, { 0, 0, 0 }, { 0, 0, 0 }, 1726 /* int (unsigned int, const dh_test_target *, void *, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *) */ },
	/* 50 */ { EMU_HL_FUNCTION, 0, 1, 85, 3, { 0, 0, 0 }, { 0, 0, 0 }, 1853 /* int (unsigned int, unsigned int, unsigned int) */ },
	/* 51 */ { EMU_HL_FUNCTION, 0, 1, 88, 6, { 0, 0, 0 }, { 0, 0, 0 }, 1900 /* int (unsigned int, unsigned int, unsigned int, void *, unsigned int, const dh_plane_layout *) */ },
	/* 52 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 55, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1994 /* const dh_plane_layout * */ },
	/* 53 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 62, 3, { 28, 28, 28 }, { 4, 4, 4 }, 2018 /* dh_plane_layout */ },
	/* 54 */ { EMU_HL_ARRAY, EMU_HL_F_SAME, 2, 0, 3, { 12, 12, 12 }, { 4, 4, 4 }, 2034 /* unsigned int[3] */ },
	/* 55 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 62, 3, { 28, 28, 28 }, { 4, 4, 4 }, 2050 /* const dh_plane_layout */ },
	/* 56 */ { EMU_HL_FUNCTION, 0, 1, 94, 5, { 0, 0, 0 }, { 0, 0, 0 }, 2072 /* int (unsigned int, const dh_vdec_desc *, const void *, unsigned int, unsigned int *) */ },
	/* 57 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 59, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2157 /* const dh_vdec_desc * */ },
	/* 58 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 65, 7, { 28, 28, 28 }, { 4, 4, 4 }, 2178 /* dh_vdec_desc */ },
	/* 59 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 65, 7, { 28, 28, 28 }, { 4, 4, 4 }, 2191 /* const dh_vdec_desc */ },
	/* 60 */ { EMU_HL_FUNCTION, 0, 1, 99, 5, { 0, 0, 0 }, { 0, 0, 0 }, 2210 /* int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int) */ },
	/* 61 */ { EMU_HL_FUNCTION, 0, 1, 104, 4, { 0, 0, 0 }, { 0, 0, 0 }, 2285 /* int (unsigned int, unsigned int, dh_vdec_frame *, unsigned int) */ },
	/* 62 */ { EMU_HL_POINTER, 0, 63, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2349 /* dh_vdec_frame * */ },
	/* 63 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 72, 23, { 116, 116, 116 }, { 4, 4, 4 }, 2365 /* dh_vdec_frame */ },
	/* 64 */ { EMU_HL_FUNCTION, 0, 1, 108, 6, { 0, 0, 0 }, { 0, 0, 0 }, 2379 /* int (unsigned int, unsigned int, const dh_vdec_record *, const void *, unsigned int, unsigned int) */ },
	/* 65 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 67, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2478 /* const dh_vdec_record * */ },
	/* 66 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 95, 11, { 44, 44, 44 }, { 4, 4, 4 }, 2501 /* dh_vdec_record */ },
	/* 67 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 95, 11, { 44, 44, 44 }, { 4, 4, 4 }, 2516 /* const dh_vdec_record */ },
	/* 68 */ { EMU_HL_FUNCTION, 0, 1, 114, 3, { 0, 0, 0 }, { 0, 0, 0 }, 2537 /* int (unsigned int, const dh_window_desc *, unsigned int *) */ },
	/* 69 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 71, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2596 /* const dh_window_desc * */ },
	/* 70 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 106, 10, { 40, 40, 40 }, { 4, 4, 4 }, 2619 /* dh_window_desc */ },
	/* 71 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 106, 10, { 40, 40, 40 }, { 4, 4, 4 }, 2634 /* const dh_window_desc */ },
	/* 72 */ { EMU_HL_FUNCTION, 0, 1, 117, 6, { 0, 0, 0 }, { 0, 0, 0 }, 2655 /* int (unsigned int, unsigned int, unsigned int, const dh_window_desc *, const void *, unsigned int) */ },
};

static const struct emu_hl_field fields[] = {
	{ 2, 0, 0, 0, { 0, 0, 0 }, 2754 /* ticks_lo */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 2763 /* ticks_hi */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 2772 /* frames_lo */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 2782 /* frames_hi */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 2792 /* consumed_lo */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 2804 /* consumed_hi */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 2816 /* rate_hz */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 2824 /* period_frames */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 2838 /* latency_frames */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 2853 /* timebase_numer */ },
	{ 2, 0, 0, 0, { 320, 320, 320 }, 2868 /* timebase_denom */ },
	{ 2, 0, 0, 0, { 352, 352, 352 }, 2883 /* underruns */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 2893 /* flags */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 2816 /* rate_hz */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 2824 /* period_frames */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 2838 /* latency_frames */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 2899 /* generation */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 2910 /* channels */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 2919 /* format */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 2893 /* flags */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 2926 /* latency_us */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 2937 /* ring_frames */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 2816 /* rate_hz */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 2824 /* period_frames */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 2949 /* type */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 2893 /* flags */ },
	{ 1, 0, 0, 0, { 64, 64, 64 }, 2954 /* x */ },
	{ 1, 0, 0, 0, { 96, 96, 96 }, 2956 /* y */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 2958 /* code */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 2963 /* mods */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 2968 /* time_lo */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 2976 /* time_hi */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 2984 /* number */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 2991 /* parent */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 2998 /* kind */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3003 /* state */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3009 /* key */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 2963 /* mods */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3013 /* title_off */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3023 /* title_len */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3033 /* w */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3035 /* h */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3037 /* stride_px */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3047 /* scale_pct */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 2893 /* flags */ },
	{ 1, 0, 0, 0, { 0, 0, 0 }, 2954 /* x */ },
	{ 1, 0, 0, 0, { 32, 32, 32 }, 2956 /* y */ },
	{ 1, 0, 0, 0, { 64, 64, 64 }, 3033 /* w */ },
	{ 1, 0, 0, 0, { 96, 96, 96 }, 3035 /* h */ },
	{ 1, 0, 0, 0, { 0, 0, 0 }, 2954 /* x */ },
	{ 1, 0, 0, 0, { 32, 32, 32 }, 2956 /* y */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3033 /* w */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3035 /* h */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3047 /* scale_pct */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3057 /* refresh_mhz */ },
	{ 1, 0, 0, 0, { 192, 192, 192 }, 3069 /* vis_x */ },
	{ 1, 0, 0, 0, { 224, 224, 224 }, 3075 /* vis_y */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3081 /* vis_w */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3087 /* vis_h */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3093 /* pidversion_lo */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3107 /* pidversion_hi */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3121 /* win */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3125 /* n_planes */ },
	{ 54, 0, 0, 0, { 32, 32, 32 }, 3134 /* dst_offset */ },
	{ 54, 0, 0, 0, { 128, 128, 128 }, 3145 /* bytes_per_row */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3159 /* codec */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3033 /* w */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3035 /* h */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3165 /* out_format */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 2893 /* flags */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3176 /* ring_bytes */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3187 /* slots */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 2998 /* kind */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3193 /* slot */ },
	{ 1, 0, 0, 0, { 64, 64, 64 }, 3198 /* status */ },
	{ 1, 0, 0, 0, { 96, 96, 96 }, 3205 /* host_status */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 2893 /* flags */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3217 /* pts_lo */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3224 /* pts_hi */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3231 /* dur_lo */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3238 /* dur_hi */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3245 /* timescale */ },
	{ 2, 0, 0, 0, { 320, 320, 320 }, 3255 /* token_lo */ },
	{ 2, 0, 0, 0, { 352, 352, 352 }, 3264 /* token_hi */ },
	{ 2, 0, 0, 0, { 384, 384, 384 }, 3033 /* w */ },
	{ 2, 0, 0, 0, { 416, 416, 416 }, 3035 /* h */ },
	{ 2, 0, 0, 0, { 448, 448, 448 }, 3273 /* pixel_format */ },
	{ 2, 0, 0, 0, { 480, 480, 480 }, 3286 /* cicp_primaries */ },
	{ 2, 0, 0, 0, { 512, 512, 512 }, 3301 /* cicp_transfer */ },
	{ 2, 0, 0, 0, { 544, 544, 544 }, 3315 /* cicp_matrix */ },
	{ 2, 0, 0, 0, { 576, 576, 576 }, 3327 /* full_range */ },
	{ 2, 0, 0, 0, { 608, 608, 608 }, 3125 /* n_planes */ },
	{ 54, 0, 0, 0, { 640, 640, 640 }, 3338 /* plane_offset */ },
	{ 54, 0, 0, 0, { 736, 736, 736 }, 3351 /* plane_bytes_per_row */ },
	{ 54, 0, 0, 0, { 832, 832, 832 }, 3371 /* plane_height */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3384 /* len */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 2893 /* flags */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3217 /* pts_lo */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3224 /* pts_hi */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3388 /* dts_lo */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3395 /* dts_hi */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3231 /* dur_lo */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3238 /* dur_hi */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3245 /* timescale */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3255 /* token_lo */ },
	{ 2, 0, 0, 0, { 320, 320, 320 }, 3264 /* token_hi */ },
	{ 1, 0, 0, 0, { 0, 0, 0 }, 2954 /* x */ },
	{ 1, 0, 0, 0, { 32, 32, 32 }, 2956 /* y */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3033 /* w */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3035 /* h */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3402 /* max_w */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3408 /* max_h */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3414 /* style */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3047 /* scale_pct */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3420 /* pixel_order */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3432 /* alpha */ },
};

static const uint16_t params[] = {
	2, 2, 3, 2, 2, 2, 7, 2, 10, 12, 2, 2, 14, 2, 12, 2,
	2, 17, 2, 2, 12, 2, 2, 12, 12, 12, 2, 2, 2, 12, 2, 2,
	23, 2, 2, 2, 2, 12, 12, 12, 2, 28, 2, 17, 2, 12, 2, 2,
	32, 2, 2, 2, 34, 17, 2, 37, 2, 2, 2, 14, 2, 2, 12, 12,
	12, 2, 2, 42, 2, 2, 2, 2, 2, 2, 2, 46, 23, 2, 46, 14,
	2, 2, 12, 12, 12, 2, 2, 2, 2, 2, 2, 14, 2, 52, 2, 57,
	17, 2, 12, 2, 2, 2, 2, 2, 2, 2, 62, 2, 2, 2, 65, 17,
	2, 2, 2, 69, 12, 2, 2, 2, 69, 17, 2,
};

static const struct emu_hl_ann anns[] = {
	{ 3, EMU_HL_A_OUT, 0 },
	{ 2, EMU_HL_A_OUT, 0 },
	{ 2, EMU_HL_A_INOUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_COUNT_ARG, 4 },
	{ 5, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_COUNT_ARG, 4 },
	{ 6, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 4, EMU_HL_A_OUT, 0 },
	{ 5, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 5, EMU_HL_A_OUT, 0 },
	{ 6, EMU_HL_A_OUT, 0 },
	{ 7, EMU_HL_A_OUT, 0 },
	{ 2, EMU_HL_A_COUNT_ARG, 3 },
	{ 4, EMU_HL_A_COUNT_ARG, 5 },
	{ 6, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 4, EMU_HL_A_COUNT_ARG, 5 },
	{ 6, EMU_HL_A_COUNT_ARG, 7 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_COUNT_ARG, 4 },
	{ 6, EMU_HL_A_OUT, 0 },
	{ 7, EMU_HL_A_OUT, 0 },
	{ 8, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_COUNT_ARG, 4 },
	{ 6, EMU_HL_A_OUT, 0 },
	{ 7, EMU_HL_A_OUT, 0 },
	{ 8, EMU_HL_A_OUT, 0 },
	{ 4, EMU_HL_A_OUT, 0 },
	{ 4, EMU_HL_A_COUNT_ARG, 5 },
	{ 3, EMU_HL_A_COUNT_ARG, 4 },
	{ 5, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 4, EMU_HL_A_COUNT_ARG, 5 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 5, EMU_HL_A_COUNT_ARG, 6 },
};

static const struct emu_hl_named named[] = {
	{ 0, 0 },
};

static const struct emu_hl_func funcs[] = {
	{ 3438 /* dh_audio_clock */, 0, 0, 1 },
	{ 3453 /* dh_audio_close */, 5, 1, 0 },
	{ 3468 /* dh_audio_get_device */, 6, 1, 1 },
	{ 3488 /* dh_audio_open */, 9, 2, 2 },
	{ 3502 /* dh_audio_read_offscreen */, 13, 4, 3 },
	{ 3526 /* dh_audio_write */, 16, 7, 2 },
	{ 3541 /* dh_connect */, 19, 9, 3 },
	{ 3552 /* dh_disconnect */, 20, 12, 0 },
	{ 3566 /* dh_doorbell_port */, 21, 12, 1 },
	{ 3583 /* dh_inject_event */, 22, 13, 0 },
	{ 3599 /* dh_map */, 26, 13, 3 },
	{ 3606 /* dh_menu_set */, 27, 16, 3 },
	{ 3618 /* dh_next_event */, 31, 19, 1 },
	{ 3632 /* dh_present */, 33, 20, 2 },
	{ 3643 /* dh_quit_answer */, 5, 22, 0 },
	{ 3658 /* dh_readback */, 40, 22, 5 },
	{ 3670 /* dh_screen_info */, 41, 27, 1 },
	{ 3685 /* dh_sync */, 44, 28, 0 },
	{ 3693 /* dh_test_inject */, 45, 28, 0 },
	{ 3708 /* dh_test_readback */, 49, 28, 5 },
	{ 3725 /* dh_unmap */, 50, 33, 0 },
	{ 3734 /* dh_vdec_copy_frame */, 51, 33, 2 },
	{ 3753 /* dh_vdec_create */, 56, 35, 2 },
	{ 3768 /* dh_vdec_destroy */, 5, 37, 0 },
	{ 3784 /* dh_vdec_flush */, 60, 37, 0 },
	{ 3798 /* dh_vdec_next */, 61, 37, 1 },
	{ 3811 /* dh_vdec_release */, 50, 38, 0 },
	{ 3827 /* dh_vdec_submit */, 64, 38, 1 },
	{ 3842 /* dh_window_create */, 68, 39, 1 },
	{ 3859 /* dh_window_destroy */, 5, 40, 0 },
	{ 3877 /* dh_window_set */, 72, 40, 1 },
};

const struct emu_hl_library emu_hl_lib_libdarlinghost = {
	"libdarlinghost", "libdarlinghost.dylib", strings,
	types, sizeof(types) / sizeof(types[0]),
	fields, params, anns,
	funcs, sizeof(funcs) / sizeof(funcs[0]),
	named, 0,
};
