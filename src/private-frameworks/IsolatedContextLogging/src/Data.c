// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
const double stub_n0000 __asm__("_IsolatedContextLoggingVersionNumber") = 0;
const unsigned char stub_v0000[] __asm__("_IsolatedContextLoggingVersionString") = "";
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s10Foundation15ContiguousBytesP22IsolatedContextLoggingE18dataRepresentationAA4DataVvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s22IsolatedContextLogging0abC5ErrorOMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s22IsolatedContextLogging0abC5ErrorON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s22IsolatedContextLogging0abC5ErrorOs0D0AAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s22IsolatedContextLogging18KeychainManagementV14keychainLogger2os0G0VvpZ") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s22IsolatedContextLogging18KeychainManagementV14keychainLogger2os0G0VvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s22IsolatedContextLogging18KeychainManagementVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s22IsolatedContextLogging18KeychainManagementVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s22IsolatedContextLogging26GenericPasswordConvertibleMp") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s22IsolatedContextLogging26GenericPasswordConvertibleP17rawRepresentation10Foundation4DataVvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s22IsolatedContextLogging26GenericPasswordConvertibleP17rawRepresentationxqd___tKc10Foundation15ContiguousBytesRd__lufCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s22IsolatedContextLogging26GenericPasswordConvertiblePAAE11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s22IsolatedContextLogging26GenericPasswordConvertiblePs012CustomStringF0Tb") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s22IsolatedContextLogging26GenericPasswordConvertibleTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC13encryptionKey9CryptoKit09SymmetricF0VSgyFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC14decryptMessageySSSg10Foundation4DataVFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC14encryptMessagey10Foundation4DataVSgSSFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC15isInternalBuildSbvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC15keychainAccountSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC19deleteEncryptionKeyyyFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC21decryptMessageWithKey_3keySSSg10Foundation4DataV_AItFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC27createAndStoreEncryptionKey9CryptoKit09SymmetricI0VSgyFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC5oslogSo9OS_os_logCvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC7icl_logyySSFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC8categorySSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC8icl_infoyySSFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC9iclLogger2os0F0VvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC9icl_debugyySSFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC9icl_erroryySSFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC9icl_faultyySSFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC9subsystem8categoryACSS_SStcfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("_$s22IsolatedContextLogging8ICLoggerC9subsystemSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("_$s22IsolatedContextLogging8ICLoggerCMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0033[64] __asm__("_$s22IsolatedContextLogging8ICLoggerCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("_$s22IsolatedContextLogging8ICLoggerCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("_$s9CryptoKit12SymmetricKeyV22IsolatedContextLogging26GenericPasswordConvertibleADMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0036[64] __asm__("_$s9CryptoKit12SymmetricKeyV22IsolatedContextLogging26GenericPasswordConvertibleADWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0037[64] __asm__("_$s9CryptoKit12SymmetricKeyV22IsolatedContextLoggingE17rawRepresentation10Foundation4DataVvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0038[64] __asm__("_$s9CryptoKit12SymmetricKeyVs23CustomStringConvertible22IsolatedContextLoggingMc") __attribute__((aligned(16))) = {0};
