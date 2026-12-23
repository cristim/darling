// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_SC_SERVER_DEFAULT_MACH_SERVICE_NAME") = NULL;
const double stub_n0000 __asm__("_SpatialConnectVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_SpatialConnectVersionString") = "";
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$sSo14sc_warp_mode_taSE14SpatialConnectMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$sSo14sc_warp_mode_taSe14SpatialConnectMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$sSo16sc_warp_result_ta14SpatialConnectE4data10Foundation4DataVvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$sSo16sc_warp_result_ta14SpatialConnectE7regionsSaySo0a1_B9_region_sVGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$sSo19sc_foveation_data_ta14SpatialConnectE11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$sSo19sc_foveation_data_taSE14SpatialConnectMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$sSo19sc_foveation_data_taSQ14SpatialConnectMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$sSo19sc_foveation_data_taSe14SpatialConnectMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$sSo19sc_foveation_data_tas23CustomStringConvertible14SpatialConnectMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE23StereoWarpConfigurationV12commandQueueSo010MTLCommandK0_pvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE23StereoWarpConfigurationV12sourceLayoutSo0B14_view_layout_tavpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE23StereoWarpConfigurationV30sourceRasterizationRateMapDataSo9MTLBuffer_pSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE23StereoWarpConfigurationVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE23StereoWarpConfigurationVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE25StereoUnwarpConfigurationV12commandQueueSo010MTLCommandK0_pvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE25StereoUnwarpConfigurationV12targetLayoutSo0B14_view_layout_tavpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE25StereoUnwarpConfigurationV26sourceRasterizationRateMapSo016MTLRasterizationlM0_pSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE25StereoUnwarpConfigurationV26targetRasterizationRateMapSo016MTLRasterizationlM0_pSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE25StereoUnwarpConfigurationVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("_$sSo23OS_sc_foveation_serviceC14SpatialConnectE25StereoUnwarpConfigurationVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("_$sSo27sc_foveation_data_version_taSE14SpatialConnectMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("_$sSo27sc_foveation_data_version_taSe14SpatialConnectMc") __attribute__((aligned(16))) = {0};
