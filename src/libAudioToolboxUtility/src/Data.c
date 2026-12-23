// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
void *stub_p0000 __asm__("_gCAVectorUnitType") = NULL;
void *stub_p0001 __asm__("_sReadCounter_BSD") = NULL;
// C++ vtables, typeinfo, guard variables and static data: 64 zero bytes. A call through the first 6 virtual slots
// jumps to address 0 (later ones read past it), and RTTI that walks a zeroed typeinfo reads null pointers.
// C tables, sizes and certificates: 64 zero bytes, so a size reads as 0. A client that expects a fixed length may
// read past the end.
unsigned char stub_z0000[64] __asm__("__ZN12CAXException15sWarningHandlerE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("__ZN15OpaqueObjectMgr9sInstanceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("__ZN16BaseOpaqueObject9sBaseRTTIE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("__ZN24CAStreamBasicDescription23sTextParsingUsageStringE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("__ZN8TFileBSD16sKillAsyncThreadE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("__ZN8TFileBSD17sRequestBlockListE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("__ZN8TFileBSD19sAsyncCommandThreadE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("__ZN8TFileBSD22sAsyncRequestReadIndexE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("__ZN8TFileBSD23sAsyncRequestWriteIndexE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("__ZN8TFileBSD6sGuardE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("__ZTT11CAException") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("__ZTV10XPC_Object") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("__ZTV11CAException") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("__ZTV11XPC_Service") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("__ZTV12CAXException") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("__ZTV12MemoryStream") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("__ZTV14XPC_Connection") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("__ZTV14XPC_Dictionary") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("__ZTV16BaseOpaqueObject") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("__ZTV19SharableMemoryBlock") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("__ZTV8TFileBSD") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("__ZTV9XPC_Array") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("__ZTVN12CADeprecated11XMachServerE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("__ZTVN12CADeprecated17RealtimeMessengerE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("__ZTVN12CADeprecated17XMachPortServicer12DispatchImplE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("__ZTVN12CADeprecated17XRemoteMachServerE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("__ZTVN12CADeprecated22XMachPortDeathListenerE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("__ZTVN12CADeprecated7CAGuardE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("__ZTVN12CADeprecated7CAMutexE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("__ZTVN12CADeprecated9CAPThreadE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("__ZTVN19SharableMemoryBlock14XPCClientTokenE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("__ZTVN19SharableMemoryBlock14XPCServerTokenE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("__ZTVN4swix10connectionE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0033[64] __asm__("__ZTVN4swix12ipc_endpointE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("__ZTVN4swix13ipc_interfaceE") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("_gBogusAuditToken") __attribute__((aligned(16))) = {0};
