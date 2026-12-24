// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#include <stddef.h>
#include <darling-stubs.h>

// Zero data and self-named strings: the .tbd lists names only, so values are guesses (see the PR body).
// Swift data other than async function pointers: 64 zero bytes, so a reader of a small metadata header stays
// inside the object. A real use of a Swift type still fails.
unsigned char stub_z0000[64] __asm__("_$s10Foundation4DataV10PoirotUDFs011SupportedByD0ADMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0001[64] __asm__("_$s10Foundation4DataV10PoirotUDFs011SupportedByD0ADWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0002[64] __asm__("_$s10Foundation4DataV10PoirotUDFsE10columnTypeAD06ColumnF0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0003[64] __asm__("_$s10Foundation4DateV10PoirotUDFs011SupportedByD0ADMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0004[64] __asm__("_$s10Foundation4DateV10PoirotUDFs011SupportedByD0ADWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0005[64] __asm__("_$s10Foundation4DateV10PoirotUDFsE10columnTypeAD06ColumnF0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0007[64] __asm__("_$s10PoirotUDFs011SupportedByB0P10asAnyValuey0A11Schematizer0fG0OSgAE11SchemaStoreVKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0008[64] __asm__("_$s10PoirotUDFs011SupportedByB0P10columnTypeAA06ColumnF0OvgZTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0009[64] __asm__("_$s10PoirotUDFs011SupportedByB0TL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0010[64] __asm__("_$s10PoirotUDFs10ColumnTypeO4blobyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0011[64] __asm__("_$s10PoirotUDFs10ColumnTypeO4boolyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0012[64] __asm__("_$s10PoirotUDFs10ColumnTypeO4textyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0013[64] __asm__("_$s10PoirotUDFs10ColumnTypeO5floatyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0014[64] __asm__("_$s10PoirotUDFs10ColumnTypeO5int32yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0015[64] __asm__("_$s10PoirotUDFs10ColumnTypeO5int64yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0016[64] __asm__("_$s10PoirotUDFs10ColumnTypeO6doubleyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0017[64] __asm__("_$s10PoirotUDFs10ColumnTypeO6uint32yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0018[64] __asm__("_$s10PoirotUDFs10ColumnTypeO6uint64yA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0019[64] __asm__("_$s10PoirotUDFs10ColumnTypeO7messageyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0020[64] __asm__("_$s10PoirotUDFs10ColumnTypeO8datetimeyA2CmFWC") __attribute__((aligned(16))) = {0};
unsigned char stub_z0021[64] __asm__("_$s10PoirotUDFs10ColumnTypeO9hashValueSivpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0023[64] __asm__("_$s10PoirotUDFs10ColumnTypeON") __attribute__((aligned(16))) = {0};
unsigned char stub_z0024[64] __asm__("_$s10PoirotUDFs10ColumnTypeOSEAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0025[64] __asm__("_$s10PoirotUDFs10ColumnTypeOSHAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0026[64] __asm__("_$s10PoirotUDFs10ColumnTypeOSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0027[64] __asm__("_$s10PoirotUDFs10ColumnTypeOSeAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0028[64] __asm__("_$s10PoirotUDFs10UDFContextC04makeC020withSQLiteConnectionACs13OpaquePointerV_tKFZTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0029[64] __asm__("_$s10PoirotUDFs10UDFContextC04makeC0ACyKFZTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0030[64] __asm__("_$s10PoirotUDFs10UDFContextC10unregister20withSQLiteConnectionys13OpaquePointerV_tKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0031[64] __asm__("_$s10PoirotUDFs10UDFContextC14getSchemaStore0A11Schematizer0eF10Describing_pyKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0032[64] __asm__("_$s10PoirotUDFs10UDFContextC15ensureFunctionsyyKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0033[64] __asm__("_$s10PoirotUDFs10UDFContextC18databaseConnection04ownsE0ACs13OpaquePointerV_SbtKcfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0034[64] __asm__("_$s10PoirotUDFs10UDFContextC8database0A6SQLite0E8DatabaseCvMTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0035[64] __asm__("_$s10PoirotUDFs10UDFContextC8database0A6SQLite0E8DatabaseCvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0036[64] __asm__("_$s10PoirotUDFs10UDFContextC8database0A6SQLite0E8DatabaseCvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0037[64] __asm__("_$s10PoirotUDFs10UDFContextC8database0A6SQLite0E8DatabaseCvsTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0038[64] __asm__("_$s10PoirotUDFs10UDFContextC8register12streamTablesySDySSAA20StreamTableProviding_pG_tKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0039[64] __asm__("_$s10PoirotUDFs10UDFContextC8register6schemay0A11Schematizer14SchemaManifestV_tKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0040[64] __asm__("_$s10PoirotUDFs10UDFContextCACyKcfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0041[64] __asm__("_$s10PoirotUDFs10UDFContextCMm") __attribute__((aligned(16))) = {0};
unsigned char stub_z0043[64] __asm__("_$s10PoirotUDFs10UDFContextCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0044[64] __asm__("_$s10PoirotUDFs10UDFContextCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0045[64] __asm__("_$s10PoirotUDFs13StreamElementV4data10Foundation4DataVvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0046[64] __asm__("_$s10PoirotUDFs13StreamElementV9timestampSdvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0048[64] __asm__("_$s10PoirotUDFs13StreamElementVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0050[64] __asm__("_$s10PoirotUDFs15SchemaProvidingP14schemaManifest0A11Schematizer0cF0VSgvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0051[64] __asm__("_$s10PoirotUDFs15SchemaProvidingP9configure04withC5Storey0A11Schematizer0cG0V_tKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0052[64] __asm__("_$s10PoirotUDFs15SchemaProvidingP9configure11withContextyAA10UDFContextC_tKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0053[64] __asm__("_$s10PoirotUDFs15SchemaProvidingPAAE14schemaManifest0A11Schematizer0cF0VSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0054[64] __asm__("_$s10PoirotUDFs15SchemaProvidingTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0055[64] __asm__("_$s10PoirotUDFs16FieldToColumnMapV6columnAA0E0VvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0057[64] __asm__("_$s10PoirotUDFs16FieldToColumnMapVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0059[64] __asm__("_$s10PoirotUDFs17StreamEnumeratingP12setTimeRange_8reversedySNySdG_SbtFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0060[64] __asm__("_$s10PoirotUDFs17StreamEnumeratingP14currentElementAA0cF0VSgvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0061[64] __asm__("_$s10PoirotUDFs17StreamEnumeratingP16startEnumerationyyKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0062[64] __asm__("_$s10PoirotUDFs17StreamEnumeratingP7advanceyyKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0063[64] __asm__("_$s10PoirotUDFs17StreamEnumeratingP8hasEventSbyFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0064[64] __asm__("_$s10PoirotUDFs17StreamEnumeratingTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0065[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC14schemaManifest0A11Schematizer06SchemaF0VSgvMTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0066[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC14schemaManifest0A11Schematizer06SchemaF0VSgvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0067[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC14schemaManifest0A11Schematizer06SchemaF0VSgvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0068[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC14schemaManifest0A11Schematizer06SchemaF0VSgvsTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0069[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC7columns8manifestACSayAA6ColumnVG_0A11Schematizer14SchemaManifestVSgtKcfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0070[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC7columnsSayAA6ColumnVGvMTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0071[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC7columnsSayAA6ColumnVGvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0072[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC7columnsSayAA6ColumnVGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0073[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC7columnsSayAA6ColumnVGvsTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0074[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderC9configure15withSchemaStorey0A11Schematizer0gH0V_tKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0075[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderCAA15SchemaProvidingAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0076[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderCAA15SchemaProvidingAAWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0077[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderCMm") __attribute__((aligned(16))) = {0};
unsigned char stub_z0079[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0080[64] __asm__("_$s10PoirotUDFs17UDFSchemaProviderCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0082[64] __asm__("_$s10PoirotUDFs19SerializableMessageP18makeSerializedData10Foundation0G0VyKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0083[64] __asm__("_$s10PoirotUDFs19SerializableMessageTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0085[64] __asm__("_$s10PoirotUDFs20ColumnsMappedMessageP08fieldsToC3MapSayAA05Fieldg6ColumnH0VGvgZTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0086[64] __asm__("_$s10PoirotUDFs20ColumnsMappedMessageP0A11Schematizer0E20ManifestConstructingTb") __attribute__((aligned(16))) = {0};
unsigned char stub_z0087[64] __asm__("_$s10PoirotUDFs20ColumnsMappedMessageTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0089[64] __asm__("_$s10PoirotUDFs20StreamTableProvidingP14makeEnumeratorAA0C11Enumerating_pyFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0090[64] __asm__("_$s10PoirotUDFs20StreamTableProvidingP14schemaProviderAA0c6SchemaE0_pvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0091[64] __asm__("_$s10PoirotUDFs20StreamTableProvidingP17singleElementCostSdSgvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0092[64] __asm__("_$s10PoirotUDFs20StreamTableProvidingP21estimatedElementCounts5Int64VSgvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0093[64] __asm__("_$s10PoirotUDFs20StreamTableProvidingP28supportsTimestampConstraintsSbvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0094[64] __asm__("_$s10PoirotUDFs20StreamTableProvidingTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0095[64] __asm__("_$s10PoirotUDFs21FinalFieldToColumnMapV6columnAA0F0VvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0098[64] __asm__("_$s10PoirotUDFs21StreamSchemaProvidingP7columnsSayAA6ColumnVGvgTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0099[64] __asm__("_$s10PoirotUDFs21StreamSchemaProvidingP8getValue14forColumnIndex13streamElement0A11Schematizer03AnyG0OSgSi_AA0cL0VtKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0100[64] __asm__("_$s10PoirotUDFs21StreamSchemaProvidingPAA0dE0Tb") __attribute__((aligned(16))) = {0};
unsigned char stub_z0101[64] __asm__("_$s10PoirotUDFs21StreamSchemaProvidingTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0102[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderC11messageName8manifestACSS_0A11Schematizer0E8ManifestVSgtKcfCTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0103[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderC11messageNameSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0104[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderC8getValue14forColumnIndex13streamElement0A11Schematizer03AnyH0OSgSi_AA0dM0VtKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0105[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderC8getValue9forColumn13streamElement0A11Schematizer03AnyH0OSgSS_AA0dL0VtKFTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0106[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderCAA0dE9ProvidingAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0107[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderCAA0dE9ProvidingAAWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0108[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderCMm") __attribute__((aligned(16))) = {0};
unsigned char stub_z0110[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0111[64] __asm__("_$s10PoirotUDFs24BaseStreamSchemaProviderCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0113[64] __asm__("_$s10PoirotUDFs25FinalColumnsMappedMessageP08fieldsToD3MapSayAA0c5Fieldh6ColumnI0VyxGGvgZTq") __attribute__((aligned(16))) = {0};
unsigned char stub_z0114[64] __asm__("_$s10PoirotUDFs25FinalColumnsMappedMessageP0A11Schematizer0F20ManifestConstructingTb") __attribute__((aligned(16))) = {0};
unsigned char stub_z0115[64] __asm__("_$s10PoirotUDFs25FinalColumnsMappedMessageTL") __attribute__((aligned(16))) = {0};
unsigned char stub_z0116[64] __asm__("_$s10PoirotUDFs27DefaultStreamSchemaProviderCMm") __attribute__((aligned(16))) = {0};
unsigned char stub_z0118[64] __asm__("_$s10PoirotUDFs27DefaultStreamSchemaProviderCMo") __attribute__((aligned(16))) = {0};
unsigned char stub_z0119[64] __asm__("_$s10PoirotUDFs27DefaultStreamSchemaProviderCN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0120[64] __asm__("_$s10PoirotUDFs6ColumnV0A6SQLite0D15NamesValidatingAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0121[64] __asm__("_$s10PoirotUDFs6ColumnV0A6SQLite0dC10DescribingAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0122[64] __asm__("_$s10PoirotUDFs6ColumnV0A6SQLite15UDFColumnSchemaAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0123[64] __asm__("_$s10PoirotUDFs6ColumnV10columnNameSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0124[64] __asm__("_$s10PoirotUDFs6ColumnV10columnType0A6SQLite0fE0_pXpvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0125[64] __asm__("_$s10PoirotUDFs6ColumnV4nameSSvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0126[64] __asm__("_$s10PoirotUDFs6ColumnV4typeAA0C4TypeOvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0127[64] __asm__("_$s10PoirotUDFs6ColumnV6hiddenSbvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0129[64] __asm__("_$s10PoirotUDFs6ColumnVN") __attribute__((aligned(16))) = {0};
unsigned char stub_z0130[64] __asm__("_$s10PoirotUDFs6ColumnVSEAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0131[64] __asm__("_$s10PoirotUDFs6ColumnVSQAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0132[64] __asm__("_$s10PoirotUDFs6ColumnVSeAAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0133[64] __asm__("_$s17PoirotSchematizer24EnumManifestConstructingP0A4UDFsAD011SupportedByF0RzSYRzSS8RawValueSYRtzrlE10columnTypeAD06ColumnL0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0134[64] __asm__("_$s17PoirotSchematizer24EnumManifestConstructingP0A4UDFsAD011SupportedByF0RzSYRzSz8RawValueSYRpzrlE10columnTypeAD06ColumnL0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0135[64] __asm__("_$s17PoirotSchematizer27MessageManifestConstructingP0A4UDFsAD012SerializableC0RzAD011SupportedByF0RzrlE10columnTypeAD06ColumnK0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0136[64] __asm__("_$sSS10PoirotUDFs011SupportedByB0AAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0137[64] __asm__("_$sSS10PoirotUDFs011SupportedByB0AAWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0138[64] __asm__("_$sSS10PoirotUDFsE10columnTypeAA06ColumnD0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0139[64] __asm__("_$sSa10PoirotUDFsAA6ColumnVRszlE7columnsSay0A6SQLite0eC10Describing_pGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0140[64] __asm__("_$sSa10PoirotUDFsSDySS0A6SQLite0C4Type_pGRszlE10udfColumnsSayAA6ColumnVGvpMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0141[64] __asm__("_$sSayxG12PoirotSQLite0B15NamesValidating0A4UDFsAD6ColumnVRszlMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0142[64] __asm__("_$sSayxG12PoirotSQLite0B16SchemaDescribing0A4UDFsAD6ColumnVRszlMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0143[64] __asm__("_$sSb10PoirotUDFs011SupportedByB0AAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0144[64] __asm__("_$sSb10PoirotUDFs011SupportedByB0AAWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0145[64] __asm__("_$sSb10PoirotUDFsE10columnTypeAA06ColumnD0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0146[64] __asm__("_$sSd10PoirotUDFs011SupportedByB0AAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0147[64] __asm__("_$sSd10PoirotUDFs011SupportedByB0AAWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0148[64] __asm__("_$sSd10PoirotUDFsE10columnTypeAA06ColumnD0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0149[64] __asm__("_$sSf10PoirotUDFs011SupportedByB0AAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0150[64] __asm__("_$sSf10PoirotUDFs011SupportedByB0AAWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0151[64] __asm__("_$sSf10PoirotUDFsE10columnTypeAA06ColumnD0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0152[64] __asm__("_$sSi10PoirotUDFs011SupportedByB0AAMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0153[64] __asm__("_$sSi10PoirotUDFs011SupportedByB0AAWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0154[64] __asm__("_$sSi10PoirotUDFsE10columnTypeAA06ColumnD0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0155[64] __asm__("_$sSq10PoirotUDFsAA011SupportedByB0RzlE10columnTypeAA06ColumnF0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0156[64] __asm__("_$ss5Int32V10PoirotUDFs011SupportedByC0ACMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0157[64] __asm__("_$ss5Int32V10PoirotUDFs011SupportedByC0ACWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0158[64] __asm__("_$ss5Int32V10PoirotUDFsE10columnTypeAC06ColumnE0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0159[64] __asm__("_$ss5Int64V10PoirotUDFs011SupportedByC0ACMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0160[64] __asm__("_$ss5Int64V10PoirotUDFs011SupportedByC0ACWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0161[64] __asm__("_$ss5Int64V10PoirotUDFsE10columnTypeAC06ColumnE0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0162[64] __asm__("_$ss6UInt32V10PoirotUDFs011SupportedByC0ACMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0163[64] __asm__("_$ss6UInt32V10PoirotUDFs011SupportedByC0ACWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0164[64] __asm__("_$ss6UInt32V10PoirotUDFsE10columnTypeAC06ColumnE0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0165[64] __asm__("_$ss6UInt64V10PoirotUDFs011SupportedByC0ACMc") __attribute__((aligned(16))) = {0};
unsigned char stub_z0166[64] __asm__("_$ss6UInt64V10PoirotUDFs011SupportedByC0ACWP") __attribute__((aligned(16))) = {0};
unsigned char stub_z0167[64] __asm__("_$ss6UInt64V10PoirotUDFsE10columnTypeAC06ColumnE0OvpZMV") __attribute__((aligned(16))) = {0};
unsigned char stub_z0168[64] __asm__("_$sxSg10PoirotUDFs011SupportedByB0A2bCRzlMc") __attribute__((aligned(16))) = {0};
DARLING_STUB_SWIFT_DESCRIPTOR("$s10PoirotUDFs011SupportedByB0Mp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s10PoirotUDFs15SchemaProvidingMp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s10PoirotUDFs17StreamEnumeratingMp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s10PoirotUDFs19SerializableMessageMp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s10PoirotUDFs20ColumnsMappedMessageMp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s10PoirotUDFs20StreamTableProvidingMp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s10PoirotUDFs21StreamSchemaProvidingMp", 0x10043, "0")
DARLING_STUB_SWIFT_DESCRIPTOR("$s10PoirotUDFs25FinalColumnsMappedMessageMp", 0x10043, "0")
