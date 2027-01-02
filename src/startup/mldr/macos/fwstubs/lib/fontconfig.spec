# SPDX-License-Identifier: GPL-3.0-only
# fontconfig for guests without a host fontconfig daemon or _elfcalls (real/fontconfig_answer.c):
# returns the bundled open-source InterVariable.ttf when present at /usr/share/darling/fonts/Inter/InterVariable.ttf,
# otherwise reports zero fonts (FcResultNoMatch = 1) with empty non-NULL sets so AppKit/Onyx2D do not crash or abort.
library fontconfig
install /usr/lib/native/libfontconfig.dylib
version 1.0.0 1.0.0
source ../real/fontconfig_answer.c
real FcCharSetAddChar FcCharSetCreate FcCharSetDestroy FcCharSetIsSubset FcConfigAppFontAddDir FcConfigAppFontAddFile FcConfigAppFontClear FcConfigBuildFonts FcConfigGetFonts FcConfigParseAndLoadFromMemory FcConfigSubstitute FcDefaultSubstitute FcFontList FcFontMatch FcFontSetDestroy FcFontSort FcInitLoadConfig FcLangSetHasLang FcNameParse FcNameUnparse FcObjectSetAdd FcObjectSetCreate FcObjectSetDestroy FcPatternAddCharSet FcPatternAddInteger FcPatternAddString FcPatternCreate FcPatternDestroy FcPatternGetBool FcPatternGetCharSet FcPatternGetDouble FcPatternGetInteger FcPatternGetLangSet FcPatternGetString FcStrFree FcWeightFromOpenType FcWeightToOpenTypeDouble
