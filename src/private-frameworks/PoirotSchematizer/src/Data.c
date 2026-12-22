// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s10Foundation4DataV17PoirotSchematizer0B15ValueDescribingADMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s10Foundation4DataV17PoirotSchematizer0B15ValueDescribingADWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s17PoirotSchematizer0B0V23RepeatableFieldIteratorVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s17PoirotSchematizer0B0V23RepeatableFieldIteratorVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s17PoirotSchematizer0B0VMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s17PoirotSchematizer0B0VN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0006[64] __asm__("_$s17PoirotSchematizer0B5ErrorO014protocolBufferC0yACSScACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s17PoirotSchematizer0B5ErrorO08internalC0yACSScACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s17PoirotSchematizer0B5ErrorO09prediacteC0yACSScACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s17PoirotSchematizer0B5ErrorO12enumNotFoundyACSScACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s17PoirotSchematizer0B5ErrorO13fieldNotFoundyACSScACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s17PoirotSchematizer0B5ErrorO13oneofNotFoundyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s17PoirotSchematizer0B5ErrorO14notInitializedyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s17PoirotSchematizer0B5ErrorO14schemaNotFoundyACSScACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s17PoirotSchematizer0B5ErrorO14unexpectedTypeyACSScACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s17PoirotSchematizer0B5ErrorO17enumValueNotFoundyACSScACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s17PoirotSchematizer0B5ErrorO20missingFieldEnumNameyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("_$s17PoirotSchematizer0B5ErrorO21invalidIndexInKeypathyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$s17PoirotSchematizer0B5ErrorO22missingFieldSchemaNameyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("_$s17PoirotSchematizer0B5ErrorO23nonMessageTypeInKeypathyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("_$s17PoirotSchematizer0B5ErrorO26repeatedValueAccessNoIndexyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("_$s17PoirotSchematizer0B5ErrorO26scalarValueAccessWithIndexyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0022[64] __asm__("_$s17PoirotSchematizer0B5ErrorOMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("_$s17PoirotSchematizer0B5ErrorON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("_$s17PoirotSchematizer0B5ErrorOSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("_$s17PoirotSchematizer0B5ErrorOs0C0AAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("_$s17PoirotSchematizer10DescriptorV8manifestAA14SchemaManifestVvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("_$s17PoirotSchematizer10DescriptorVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("_$s17PoirotSchematizer10DescriptorVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("_$s17PoirotSchematizer10EnumSchemaV4nameSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("_$s17PoirotSchematizer10EnumSchemaV7optionsAA15SchematizedDataCSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("_$s17PoirotSchematizer10EnumSchemaV8valueSetShySiGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("_$s17PoirotSchematizer10EnumSchemaVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0033[64] __asm__("_$s17PoirotSchematizer10EnumSchemaVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("_$s17PoirotSchematizer10FieldValueV11fieldSchemaAA0cF0VvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("_$s17PoirotSchematizer10FieldValueV5valueAA03AnyD0OvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0036[64] __asm__("_$s17PoirotSchematizer10FieldValueVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0037[64] __asm__("_$s17PoirotSchematizer10FieldValueVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0038[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO11descriptionSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0039[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO4boolyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0040[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO4enumyAcA04EnumD0VcACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0041[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO5bytesyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0042[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO5floatyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0043[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO5int32yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0044[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO5int64yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0045[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO6doubleyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0046[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO6sint32yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0047[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO6sint64yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0048[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO6stringyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0049[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO6uint32yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0050[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO6uint64yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0051[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO7fixed32yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0052[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO7fixed64yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0053[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO7messageyAcA07MessageD0VcACmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0054[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO8sfixed32yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0055[64] __asm__("_$s17PoirotSchematizer10TypeSchemaO8sfixed64yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0056[64] __asm__("_$s17PoirotSchematizer10TypeSchemaOMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0057[64] __asm__("_$s17PoirotSchematizer10TypeSchemaON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0058[64] __asm__("_$s17PoirotSchematizer10TypeSchemaOSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0059[64] __asm__("_$s17PoirotSchematizer10TypeSchemaOs23CustomStringConvertibleAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0060[64] __asm__("_$s17PoirotSchematizer11FieldSchemaV10isOptionalSbvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0061[64] __asm__("_$s17PoirotSchematizer11FieldSchemaV10isRepeatedSbvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0062[64] __asm__("_$s17PoirotSchematizer11FieldSchemaV4nameSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0063[64] __asm__("_$s17PoirotSchematizer11FieldSchemaV7optionsAA15SchematizedDataCSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0064[64] __asm__("_$s17PoirotSchematizer11FieldSchemaVMn") __attribute__((aligned(16))) = {0};
unsigned char stub_z0065[64] __asm__("_$s17PoirotSchematizer11FieldSchemaVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0066[64] __asm__("_$s17PoirotSchematizer11OneofSchemaV13allFieldNamesShySSGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0067[64] __asm__("_$s17PoirotSchematizer11OneofSchemaV15allFieldNumbersShySiGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0068[64] __asm__("_$s17PoirotSchematizer11OneofSchemaV4nameSSvpMV") __attribute__((aligned(16))) = {0};
