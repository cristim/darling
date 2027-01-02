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
	"int (unsigned int, const dh_gl_desc *, unsigned int *)\0" "const dh_gl_desc *\0" "dh_gl_desc\0" "const dh_gl_desc\0"
	"int (unsigned int, unsigned int, unsigned int, unsigned int)\0"
	"int (unsigned int, unsigned int, const void *, unsigned int, void *, unsigned int, unsigned int *)\0"
	"int (unsigned int, unsigned int, void *, unsigned int, unsigned int *, unsigned int *)\0"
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
	"format\0" "latency_us\0" "ring_frames\0" "width\0" "height\0" "profile\0" "color_bits\0" "depth_bits\0"
	"stencil_bits\0" "samples\0" "share_ctx\0" "cmd_bytes\0" "type\0" "x\0" "y\0" "code\0" "mods\0" "time_lo\0"
	"time_hi\0" "number\0" "parent\0" "kind\0" "state\0" "key\0" "title_off\0" "title_len\0" "w\0" "h\0" "stride_px\0"
	"scale_pct\0" "refresh_mhz\0" "vis_x\0" "vis_y\0" "vis_w\0" "vis_h\0" "pidversion_lo\0" "pidversion_hi\0" "win\0"
	"n_planes\0" "dst_offset\0" "bytes_per_row\0" "codec\0" "out_format\0" "ring_bytes\0" "slots\0" "slot\0" "status\0"
	"host_status\0" "pts_lo\0" "pts_hi\0" "dur_lo\0" "dur_hi\0" "timescale\0" "token_lo\0" "token_hi\0" "pixel_format\0"
	"cicp_primaries\0" "cicp_transfer\0" "cicp_matrix\0" "full_range\0" "plane_offset\0" "plane_bytes_per_row\0"
	"plane_height\0" "len\0" "dts_lo\0" "dts_hi\0" "max_w\0" "max_h\0" "style\0" "pixel_order\0" "alpha\0"
	"dh_audio_clock\0" "dh_audio_close\0" "dh_audio_get_device\0" "dh_audio_open\0" "dh_audio_read_offscreen\0"
	"dh_audio_write\0" "dh_connect\0" "dh_disconnect\0" "dh_doorbell_port\0" "dh_gl_create\0" "dh_gl_destroy\0"
	"dh_gl_resize\0" "dh_gl_submit\0" "dh_gl_swap\0" "dh_inject_event\0" "dh_map\0" "dh_menu_set\0" "dh_next_event\0"
	"dh_present\0" "dh_quit_answer\0" "dh_readback\0" "dh_screen_info\0" "dh_sync\0" "dh_test_inject\0"
	"dh_test_readback\0" "dh_unmap\0" "dh_vdec_copy_frame\0" "dh_vdec_create\0" "dh_vdec_destroy\0" "dh_vdec_flush\0"
	"dh_vdec_next\0" "dh_vdec_release\0" "dh_vdec_submit\0" "dh_window_create\0" "dh_window_destroy\0" "dh_window_set\0"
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
	/* 22 */ { EMU_HL_FUNCTION, 0, 1, 30, 3, { 0, 0, 0 }, { 0, 0, 0 }, 671 /* int (unsigned int, const dh_gl_desc *, unsigned int *) */ },
	/* 23 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 25, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 726 /* const dh_gl_desc * */ },
	/* 24 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 24, 10, { 40, 40, 40 }, { 4, 4, 4 }, 745 /* dh_gl_desc */ },
	/* 25 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 24, 10, { 40, 40, 40 }, { 4, 4, 4 }, 756 /* const dh_gl_desc */ },
	/* 26 */ { EMU_HL_FUNCTION, 0, 1, 33, 4, { 0, 0, 0 }, { 0, 0, 0 }, 773 /* int (unsigned int, unsigned int, unsigned int, unsigned int) */ },
	/* 27 */ { EMU_HL_FUNCTION, 0, 1, 37, 7, { 0, 0, 0 }, { 0, 0, 0 }, 834 /* int (unsigned int, unsigned int, const void *, unsigned int, void *, unsigned int, unsigned int *) */ },
	/* 28 */ { EMU_HL_FUNCTION, 0, 1, 44, 6, { 0, 0, 0 }, { 0, 0, 0 }, 933 /* int (unsigned int, unsigned int, void *, unsigned int, unsigned int *, unsigned int *) */ },
	/* 29 */ { EMU_HL_FUNCTION, 0, 1, 50, 3, { 0, 0, 0 }, { 0, 0, 0 }, 1020 /* int (unsigned int, unsigned int, const dh_event *) */ },
	/* 30 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 32, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1071 /* const dh_event * */ },
	/* 31 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 34, 8, { 32, 32, 32 }, { 4, 4, 4 }, 1088 /* dh_event */ },
	/* 32 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 34, 8, { 32, 32, 32 }, { 4, 4, 4 }, 1097 /* const dh_event */ },
	/* 33 */ { EMU_HL_FUNCTION, 0, 1, 53, 7, { 0, 0, 0 }, { 0, 0, 0 }, 1112 /* int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *) */ },
	/* 34 */ { EMU_HL_FUNCTION, 0, 1, 60, 6, { 0, 0, 0 }, { 0, 0, 0 }, 1221 /* int (unsigned int, const dh_menu_item *, unsigned int, const void *, unsigned int, unsigned int *) */ },
	/* 35 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 37, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1320 /* const dh_menu_item * */ },
	/* 36 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 42, 8, { 32, 32, 32 }, { 4, 4, 4 }, 1341 /* dh_menu_item */ },
	/* 37 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 42, 8, { 32, 32, 32 }, { 4, 4, 4 }, 1354 /* const dh_menu_item */ },
	/* 38 */ { EMU_HL_FUNCTION, 0, 1, 66, 4, { 0, 0, 0 }, { 0, 0, 0 }, 1373 /* int (unsigned int, unsigned int, dh_event *, unsigned int) */ },
	/* 39 */ { EMU_HL_POINTER, 0, 31, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1432 /* dh_event * */ },
	/* 40 */ { EMU_HL_FUNCTION, 0, 1, 70, 7, { 0, 0, 0 }, { 0, 0, 0 }, 1443 /* int (unsigned int, unsigned int, const dh_present_desc *, const void *, unsigned int, const dh_rect *, unsigned int) */ },
	/* 41 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 43, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1560 /* const dh_present_desc * */ },
	/* 42 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 50, 5, { 20, 20, 20 }, { 4, 4, 4 }, 1584 /* dh_present_desc */ },
	/* 43 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 50, 5, { 20, 20, 20 }, { 4, 4, 4 }, 1600 /* const dh_present_desc */ },
	/* 44 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 46, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1622 /* const dh_rect * */ },
	/* 45 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 55, 4, { 16, 16, 16 }, { 4, 4, 4 }, 1638 /* dh_rect */ },
	/* 46 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 55, 4, { 16, 16, 16 }, { 4, 4, 4 }, 1646 /* const dh_rect */ },
	/* 47 */ { EMU_HL_FUNCTION, 0, 1, 77, 8, { 0, 0, 0 }, { 0, 0, 0 }, 1660 /* int (unsigned int, unsigned int, void *, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *) */ },
	/* 48 */ { EMU_HL_FUNCTION, 0, 1, 85, 3, { 0, 0, 0 }, { 0, 0, 0 }, 1777 /* int (unsigned int, unsigned int, dh_screen_info_t *) */ },
	/* 49 */ { EMU_HL_POINTER, 0, 50, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 1830 /* dh_screen_info_t * */ },
	/* 50 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 59, 10, { 40, 40, 40 }, { 4, 4, 4 }, 1849 /* dh_screen_info_t */ },
	/* 51 */ { EMU_HL_FUNCTION, 0, 1, 88, 6, { 0, 0, 0 }, { 0, 0, 0 }, 1866 /* int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int, unsigned int) */ },
	/* 52 */ { EMU_HL_FUNCTION, 0, 1, 94, 3, { 0, 0, 0 }, { 0, 0, 0 }, 1955 /* int (unsigned int, const dh_test_target *, const dh_event *) */ },
	/* 53 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 55, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2016 /* const dh_test_target * */ },
	/* 54 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 69, 3, { 12, 12, 12 }, { 4, 4, 4 }, 2039 /* dh_test_target */ },
	/* 55 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 69, 3, { 12, 12, 12 }, { 4, 4, 4 }, 2054 /* const dh_test_target */ },
	/* 56 */ { EMU_HL_FUNCTION, 0, 1, 97, 8, { 0, 0, 0 }, { 0, 0, 0 }, 2075 /* int (unsigned int, const dh_test_target *, void *, unsigned int, unsigned int, unsigned int *, unsigned int *, unsigned int *) */ },
	/* 57 */ { EMU_HL_FUNCTION, 0, 1, 105, 3, { 0, 0, 0 }, { 0, 0, 0 }, 2202 /* int (unsigned int, unsigned int, unsigned int) */ },
	/* 58 */ { EMU_HL_FUNCTION, 0, 1, 108, 6, { 0, 0, 0 }, { 0, 0, 0 }, 2249 /* int (unsigned int, unsigned int, unsigned int, void *, unsigned int, const dh_plane_layout *) */ },
	/* 59 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 62, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2343 /* const dh_plane_layout * */ },
	/* 60 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 72, 3, { 28, 28, 28 }, { 4, 4, 4 }, 2367 /* dh_plane_layout */ },
	/* 61 */ { EMU_HL_ARRAY, EMU_HL_F_SAME, 2, 0, 3, { 12, 12, 12 }, { 4, 4, 4 }, 2383 /* unsigned int[3] */ },
	/* 62 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 72, 3, { 28, 28, 28 }, { 4, 4, 4 }, 2399 /* const dh_plane_layout */ },
	/* 63 */ { EMU_HL_FUNCTION, 0, 1, 114, 5, { 0, 0, 0 }, { 0, 0, 0 }, 2421 /* int (unsigned int, const dh_vdec_desc *, const void *, unsigned int, unsigned int *) */ },
	/* 64 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 66, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2506 /* const dh_vdec_desc * */ },
	/* 65 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 75, 7, { 28, 28, 28 }, { 4, 4, 4 }, 2527 /* dh_vdec_desc */ },
	/* 66 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 75, 7, { 28, 28, 28 }, { 4, 4, 4 }, 2540 /* const dh_vdec_desc */ },
	/* 67 */ { EMU_HL_FUNCTION, 0, 1, 119, 5, { 0, 0, 0 }, { 0, 0, 0 }, 2559 /* int (unsigned int, unsigned int, unsigned int, unsigned int, unsigned int) */ },
	/* 68 */ { EMU_HL_FUNCTION, 0, 1, 124, 4, { 0, 0, 0 }, { 0, 0, 0 }, 2634 /* int (unsigned int, unsigned int, dh_vdec_frame *, unsigned int) */ },
	/* 69 */ { EMU_HL_POINTER, 0, 70, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2698 /* dh_vdec_frame * */ },
	/* 70 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 82, 23, { 116, 116, 116 }, { 4, 4, 4 }, 2714 /* dh_vdec_frame */ },
	/* 71 */ { EMU_HL_FUNCTION, 0, 1, 128, 6, { 0, 0, 0 }, { 0, 0, 0 }, 2728 /* int (unsigned int, unsigned int, const dh_vdec_record *, const void *, unsigned int, unsigned int) */ },
	/* 72 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 74, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2827 /* const dh_vdec_record * */ },
	/* 73 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 105, 11, { 44, 44, 44 }, { 4, 4, 4 }, 2850 /* dh_vdec_record */ },
	/* 74 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 105, 11, { 44, 44, 44 }, { 4, 4, 4 }, 2865 /* const dh_vdec_record */ },
	/* 75 */ { EMU_HL_FUNCTION, 0, 1, 134, 3, { 0, 0, 0 }, { 0, 0, 0 }, 2886 /* int (unsigned int, const dh_window_desc *, unsigned int *) */ },
	/* 76 */ { EMU_HL_POINTER, EMU_HL_F_CONST, 78, 0, 0, { 4, 8, 4 }, { 4, 8, 4 }, 2945 /* const dh_window_desc * */ },
	/* 77 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 116, 10, { 40, 40, 40 }, { 4, 4, 4 }, 2968 /* dh_window_desc */ },
	/* 78 */ { EMU_HL_STRUCT, EMU_HL_F_SAME, 0, 116, 10, { 40, 40, 40 }, { 4, 4, 4 }, 2983 /* const dh_window_desc */ },
	/* 79 */ { EMU_HL_FUNCTION, 0, 1, 137, 6, { 0, 0, 0 }, { 0, 0, 0 }, 3004 /* int (unsigned int, unsigned int, unsigned int, const dh_window_desc *, const void *, unsigned int) */ },
};

static const struct emu_hl_field fields[] = {
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3103 /* ticks_lo */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3112 /* ticks_hi */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3121 /* frames_lo */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3131 /* frames_hi */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3141 /* consumed_lo */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3153 /* consumed_hi */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3165 /* rate_hz */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3173 /* period_frames */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3187 /* latency_frames */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3202 /* timebase_numer */ },
	{ 2, 0, 0, 0, { 320, 320, 320 }, 3217 /* timebase_denom */ },
	{ 2, 0, 0, 0, { 352, 352, 352 }, 3232 /* underruns */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3242 /* flags */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3165 /* rate_hz */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3173 /* period_frames */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3187 /* latency_frames */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3248 /* generation */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3259 /* channels */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3268 /* format */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3242 /* flags */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3275 /* latency_us */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3286 /* ring_frames */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3165 /* rate_hz */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3173 /* period_frames */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3298 /* width */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3304 /* height */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3311 /* profile */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3319 /* color_bits */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3330 /* depth_bits */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3341 /* stencil_bits */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3354 /* samples */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3362 /* share_ctx */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3372 /* cmd_bytes */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3242 /* flags */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3382 /* type */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3242 /* flags */ },
	{ 1, 0, 0, 0, { 64, 64, 64 }, 3387 /* x */ },
	{ 1, 0, 0, 0, { 96, 96, 96 }, 3389 /* y */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3391 /* code */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3396 /* mods */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3401 /* time_lo */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3409 /* time_hi */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3417 /* number */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3424 /* parent */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3431 /* kind */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3436 /* state */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3442 /* key */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3396 /* mods */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3446 /* title_off */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3456 /* title_len */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3466 /* w */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3468 /* h */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3470 /* stride_px */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3480 /* scale_pct */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3242 /* flags */ },
	{ 1, 0, 0, 0, { 0, 0, 0 }, 3387 /* x */ },
	{ 1, 0, 0, 0, { 32, 32, 32 }, 3389 /* y */ },
	{ 1, 0, 0, 0, { 64, 64, 64 }, 3466 /* w */ },
	{ 1, 0, 0, 0, { 96, 96, 96 }, 3468 /* h */ },
	{ 1, 0, 0, 0, { 0, 0, 0 }, 3387 /* x */ },
	{ 1, 0, 0, 0, { 32, 32, 32 }, 3389 /* y */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3466 /* w */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3468 /* h */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3480 /* scale_pct */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3490 /* refresh_mhz */ },
	{ 1, 0, 0, 0, { 192, 192, 192 }, 3502 /* vis_x */ },
	{ 1, 0, 0, 0, { 224, 224, 224 }, 3508 /* vis_y */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3514 /* vis_w */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3520 /* vis_h */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3526 /* pidversion_lo */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3540 /* pidversion_hi */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3554 /* win */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3558 /* n_planes */ },
	{ 61, 0, 0, 0, { 32, 32, 32 }, 3567 /* dst_offset */ },
	{ 61, 0, 0, 0, { 128, 128, 128 }, 3578 /* bytes_per_row */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3592 /* codec */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3466 /* w */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3468 /* h */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3598 /* out_format */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3242 /* flags */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3609 /* ring_bytes */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3620 /* slots */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3431 /* kind */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3626 /* slot */ },
	{ 1, 0, 0, 0, { 64, 64, 64 }, 3631 /* status */ },
	{ 1, 0, 0, 0, { 96, 96, 96 }, 3638 /* host_status */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3242 /* flags */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3650 /* pts_lo */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3657 /* pts_hi */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3664 /* dur_lo */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3671 /* dur_hi */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3678 /* timescale */ },
	{ 2, 0, 0, 0, { 320, 320, 320 }, 3688 /* token_lo */ },
	{ 2, 0, 0, 0, { 352, 352, 352 }, 3697 /* token_hi */ },
	{ 2, 0, 0, 0, { 384, 384, 384 }, 3466 /* w */ },
	{ 2, 0, 0, 0, { 416, 416, 416 }, 3468 /* h */ },
	{ 2, 0, 0, 0, { 448, 448, 448 }, 3706 /* pixel_format */ },
	{ 2, 0, 0, 0, { 480, 480, 480 }, 3719 /* cicp_primaries */ },
	{ 2, 0, 0, 0, { 512, 512, 512 }, 3734 /* cicp_transfer */ },
	{ 2, 0, 0, 0, { 544, 544, 544 }, 3748 /* cicp_matrix */ },
	{ 2, 0, 0, 0, { 576, 576, 576 }, 3760 /* full_range */ },
	{ 2, 0, 0, 0, { 608, 608, 608 }, 3558 /* n_planes */ },
	{ 61, 0, 0, 0, { 640, 640, 640 }, 3771 /* plane_offset */ },
	{ 61, 0, 0, 0, { 736, 736, 736 }, 3784 /* plane_bytes_per_row */ },
	{ 61, 0, 0, 0, { 832, 832, 832 }, 3804 /* plane_height */ },
	{ 2, 0, 0, 0, { 0, 0, 0 }, 3817 /* len */ },
	{ 2, 0, 0, 0, { 32, 32, 32 }, 3242 /* flags */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3650 /* pts_lo */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3657 /* pts_hi */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3821 /* dts_lo */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3828 /* dts_hi */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3664 /* dur_lo */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3671 /* dur_hi */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3678 /* timescale */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3688 /* token_lo */ },
	{ 2, 0, 0, 0, { 320, 320, 320 }, 3697 /* token_hi */ },
	{ 1, 0, 0, 0, { 0, 0, 0 }, 3387 /* x */ },
	{ 1, 0, 0, 0, { 32, 32, 32 }, 3389 /* y */ },
	{ 2, 0, 0, 0, { 64, 64, 64 }, 3466 /* w */ },
	{ 2, 0, 0, 0, { 96, 96, 96 }, 3468 /* h */ },
	{ 2, 0, 0, 0, { 128, 128, 128 }, 3835 /* max_w */ },
	{ 2, 0, 0, 0, { 160, 160, 160 }, 3841 /* max_h */ },
	{ 2, 0, 0, 0, { 192, 192, 192 }, 3847 /* style */ },
	{ 2, 0, 0, 0, { 224, 224, 224 }, 3480 /* scale_pct */ },
	{ 2, 0, 0, 0, { 256, 256, 256 }, 3853 /* pixel_order */ },
	{ 2, 0, 0, 0, { 288, 288, 288 }, 3865 /* alpha */ },
};

static const uint16_t params[] = {
	2, 2, 3, 2, 2, 2, 7, 2, 10, 12, 2, 2, 14, 2, 12, 2,
	2, 17, 2, 2, 12, 2, 2, 12, 12, 12, 2, 2, 2, 12, 2, 23,
	12, 2, 2, 2, 2, 2, 2, 17, 2, 14, 2, 12, 2, 2, 14, 2,
	12, 12, 2, 2, 30, 2, 2, 2, 2, 12, 12, 12, 2, 35, 2, 17,
	2, 12, 2, 2, 39, 2, 2, 2, 41, 17, 2, 44, 2, 2, 2, 14,
	2, 2, 12, 12, 12, 2, 2, 49, 2, 2, 2, 2, 2, 2, 2, 53,
	30, 2, 53, 14, 2, 2, 12, 12, 12, 2, 2, 2, 2, 2, 2, 14,
	2, 59, 2, 64, 17, 2, 12, 2, 2, 2, 2, 2, 2, 2, 69, 2,
	2, 2, 72, 17, 2, 2, 2, 76, 12, 2, 2, 2, 76, 17, 2,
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
	{ 3, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_COUNT_ARG, 4 },
	{ 5, EMU_HL_A_OUT, 0 },
	{ 5, EMU_HL_A_COUNT_ARG, 6 },
	{ 7, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_OUT, 0 },
	{ 3, EMU_HL_A_COUNT_ARG, 4 },
	{ 5, EMU_HL_A_OUT, 0 },
	{ 6, EMU_HL_A_OUT, 0 },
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
	{ 3871 /* dh_audio_clock */, 0, 0, 1 },
	{ 3886 /* dh_audio_close */, 5, 1, 0 },
	{ 3901 /* dh_audio_get_device */, 6, 1, 1 },
	{ 3921 /* dh_audio_open */, 9, 2, 2 },
	{ 3935 /* dh_audio_read_offscreen */, 13, 4, 3 },
	{ 3959 /* dh_audio_write */, 16, 7, 2 },
	{ 3974 /* dh_connect */, 19, 9, 3 },
	{ 3985 /* dh_disconnect */, 20, 12, 0 },
	{ 3999 /* dh_doorbell_port */, 21, 12, 1 },
	{ 4016 /* dh_gl_create */, 22, 13, 1 },
	{ 4029 /* dh_gl_destroy */, 5, 14, 0 },
	{ 4043 /* dh_gl_resize */, 26, 14, 0 },
	{ 4056 /* dh_gl_submit */, 27, 14, 4 },
	{ 4069 /* dh_gl_swap */, 28, 18, 4 },
	{ 4080 /* dh_inject_event */, 29, 22, 0 },
	{ 4096 /* dh_map */, 33, 22, 3 },
	{ 4103 /* dh_menu_set */, 34, 25, 3 },
	{ 4115 /* dh_next_event */, 38, 28, 1 },
	{ 4129 /* dh_present */, 40, 29, 2 },
	{ 4140 /* dh_quit_answer */, 5, 31, 0 },
	{ 4155 /* dh_readback */, 47, 31, 5 },
	{ 4167 /* dh_screen_info */, 48, 36, 1 },
	{ 4182 /* dh_sync */, 51, 37, 0 },
	{ 4190 /* dh_test_inject */, 52, 37, 0 },
	{ 4205 /* dh_test_readback */, 56, 37, 5 },
	{ 4222 /* dh_unmap */, 57, 42, 0 },
	{ 4231 /* dh_vdec_copy_frame */, 58, 42, 2 },
	{ 4250 /* dh_vdec_create */, 63, 44, 2 },
	{ 4265 /* dh_vdec_destroy */, 5, 46, 0 },
	{ 4281 /* dh_vdec_flush */, 67, 46, 0 },
	{ 4295 /* dh_vdec_next */, 68, 46, 1 },
	{ 4308 /* dh_vdec_release */, 57, 47, 0 },
	{ 4324 /* dh_vdec_submit */, 71, 47, 1 },
	{ 4339 /* dh_window_create */, 75, 48, 1 },
	{ 4356 /* dh_window_destroy */, 5, 49, 0 },
	{ 4374 /* dh_window_set */, 79, 49, 1 },
};

const struct emu_hl_library emu_hl_lib_libdarlinghost = {
	"libdarlinghost", "libdarlinghost.dylib", strings,
	types, sizeof(types) / sizeof(types[0]),
	fields, params, anns,
	funcs, sizeof(funcs) / sizeof(funcs[0]),
	named, 0,
};
