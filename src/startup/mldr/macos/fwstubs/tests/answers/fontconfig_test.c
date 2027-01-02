// SPDX-License-Identifier: GPL-3.0-only
// Exercises all 37 exports of real/fontconfig_answer.c and asserts zero aborts.
// Build & run on macOS host (no headers needed):
//   clang -Wall -Wextra -Werror fontconfig_test.c real/fontconfig_answer.c -o fontconfig_test && ./fontconfig_test
extern int printf(const char *, ...);
extern int strcmp(const char *, const char *);
extern int access(const char *, int);
extern void abort(void);

extern void *FcInitLoadConfig(void), *FcPatternCreate(void), *FcObjectSetCreate(void), *FcCharSetCreate(void);
extern void *FcNameParse(const unsigned char *), *FcFontList(void *, void *, void *);
extern void *FcFontSort(void *, void *, int, void **, int *), *FcFontMatch(void *, void *, int *);
extern void *FcConfigGetFonts(void *, int);
extern unsigned char *FcNameUnparse(void *);
extern int FcPatternAddString(void *, const char *, const unsigned char *);
extern int FcPatternAddInteger(void *, const char *, int), FcPatternAddCharSet(void *, const char *, const void *);
extern int FcObjectSetAdd(void *, const char *), FcCharSetAddChar(void *, unsigned);
extern int FcPatternGetString(const void *, const char *, int, unsigned char **);
extern int FcPatternGetInteger(const void *, const char *, int, int *);
extern int FcPatternGetBool(const void *, const char *, int, int *);
extern int FcPatternGetDouble(const void *, const char *, int, double *);
extern int FcPatternGetCharSet(const void *, const char *, int, void **);
extern int FcPatternGetLangSet(const void *, const char *, int, void **);
extern int FcCharSetIsSubset(const void *, const void *), FcLangSetHasLang(const void *, const unsigned char *);
extern int FcConfigBuildFonts(void *), FcConfigParseAndLoadFromMemory(void *, const unsigned char *, int);
extern int FcConfigSubstitute(void *, void *, int);
extern int FcConfigAppFontAddFile(void *, const unsigned char *), FcConfigAppFontAddDir(void *, const unsigned char *);
extern int FcWeightFromOpenType(int);
extern double FcWeightToOpenTypeDouble(double);
extern void FcDefaultSubstitute(void *), FcConfigAppFontClear(void *), FcStrFree(unsigned char *);
extern void FcPatternDestroy(void *), FcObjectSetDestroy(void *), FcCharSetDestroy(void *), FcFontSetDestroy(void *);

#define CHECK(c) do { if (!(c)) { printf("FAIL line %d: %s\n", __LINE__, #c); abort(); } } while (0)

struct fset { int nfont, sfont; void **fonts; };

int main(void) {
	int expect_inter = access("/usr/share/darling/fonts/Inter/InterVariable.ttf", 4) == 0;
	CHECK(FcInitLoadConfig() == 0);
	void *p = FcPatternCreate(); CHECK(p != 0);
	void *os = FcObjectSetCreate(); CHECK(os != 0);
	void *cs = FcCharSetCreate(); CHECK(cs != 0);
	CHECK(FcNameParse((const unsigned char *)"Helvetica") != 0);
	CHECK(FcPatternAddString(p, "family", (const unsigned char *)"Inter") == 1);
	CHECK(FcPatternAddInteger(p, "weight", 80) == 1);
	CHECK(FcPatternAddCharSet(p, "charset", cs) == 1);
	CHECK(FcObjectSetAdd(os, "file") == 1);
	CHECK(FcCharSetAddChar(cs, 'A') == 1);

	unsigned char *s = 0; int iv = -1, bv = -1; double dv = -1.0; void *vp = (void *)1;
	if (expect_inter) {
		CHECK(FcPatternGetString(p, "file", 0, &s) == 0 && s && strcmp((const char *)s, "/usr/share/darling/fonts/Inter/InterVariable.ttf") == 0);
		CHECK(FcPatternGetString(p, "family", 0, &s) == 0 && strcmp((const char *)s, "Inter") == 0);
		CHECK(FcPatternGetString(p, "fullname", 0, &s) == 0 && strcmp((const char *)s, "Inter") == 0);
		CHECK(FcPatternGetString(p, "postscriptname", 0, &s) == 0 && strcmp((const char *)s, "Inter") == 0);
		CHECK(FcPatternGetString(p, "style", 0, &s) == 0 && strcmp((const char *)s, "Regular") == 0);
		CHECK(FcPatternGetInteger(p, "index", 0, &iv) == 0 && iv == 0);
		CHECK(FcPatternGetInteger(p, "weight", 0, &iv) == 0 && iv == 80);
		CHECK(FcPatternGetBool(p, "scalable", 0, &bv) == 0 && bv == 1);
		CHECK(FcPatternGetDouble(p, "weight", 0, &dv) == 0 && dv == 80.0);
		CHECK(FcPatternGetString(p, "file", 0, 0) == 0);
		CHECK(FcPatternGetInteger(p, "weight", 0, 0) == 0);
		CHECK(FcPatternGetBool(p, "scalable", 0, 0) == 0);
		CHECK(FcPatternGetDouble(p, "weight", 0, 0) == 0);
	} else {
		CHECK(FcPatternGetString(p, "file", 0, &s) == 1);
		CHECK(FcPatternGetString(p, "family", 0, &s) == 1);
		CHECK(FcPatternGetString(p, "fullname", 0, &s) == 1);
		CHECK(FcPatternGetString(p, "postscriptname", 0, &s) == 1);
		CHECK(FcPatternGetString(p, "style", 0, &s) == 1);
		CHECK(FcPatternGetInteger(p, "index", 0, &iv) == 1);
		CHECK(FcPatternGetInteger(p, "weight", 0, &iv) == 1);
		CHECK(FcPatternGetBool(p, "scalable", 0, &bv) == 1);
		CHECK(FcPatternGetDouble(p, "weight", 0, &dv) == 1);
	}
	CHECK(FcPatternGetString(p, 0, 0, &s) == 1);
	CHECK(FcPatternGetString(p, "file", 1, &s) == 1);
	CHECK(FcPatternGetDouble(p, "unknown", 0, &dv) == 1);
	CHECK(FcPatternGetCharSet(p, "charset", 0, &vp) == 1);
	CHECK(FcPatternGetLangSet(p, "lang", 0, &vp) == 1);
	CHECK(FcCharSetIsSubset(cs, cs) == 1);
	CHECK(FcLangSetHasLang(vp, (const unsigned char *)"en") == 2);
	CHECK(FcConfigBuildFonts(0) == 0);
	CHECK(FcConfigParseAndLoadFromMemory(0, 0, 0) == 0);
	CHECK(FcConfigParseAndLoadFromMemory(0, (const unsigned char *)"", 0) == 0);
	CHECK(FcConfigSubstitute(0, p, 0) == 0);
	FcDefaultSubstitute(p);
	FcConfigAppFontClear(0);
	FcStrFree(0);
	CHECK(FcNameUnparse(p) == 0);
	CHECK(FcNameParse(0) != 0);
	int r = -1; void *cso = (void *)1;
	struct fset *fl = FcFontList(0, p, os); CHECK(fl && fl->nfont == expect_inter);
	struct fset *fs = FcFontSort(0, p, 0, &cso, &r); CHECK(fs && fs->nfont == expect_inter && cso == 0 && r == (expect_inter ? 0 : 1));
	CHECK(FcFontSort(0, p, 0, 0, 0) != 0);
	void *fm = FcFontMatch(0, p, &r); CHECK((fm != 0) == expect_inter && r == (expect_inter ? 0 : 1));
	CHECK((FcFontMatch(0, p, 0) != 0) == expect_inter);
	struct fset *fg = FcConfigGetFonts(0, 0); CHECK(fg && fg->nfont == expect_inter);
	CHECK(FcConfigAppFontAddFile(0, (const unsigned char *)"") == 0);
	CHECK(FcConfigAppFontAddDir(0, (const unsigned char *)"") == 0);
	CHECK(FcWeightFromOpenType(-1) == -1 && FcWeightFromOpenType(0) == 0 && FcWeightFromOpenType(400) == 80 && FcWeightFromOpenType(700) == 200 && FcWeightFromOpenType(1001) == 215);
	CHECK(FcWeightToOpenTypeDouble(-1.0) == -1.0 && FcWeightToOpenTypeDouble(0.0) == 100.0 && FcWeightToOpenTypeDouble(80.0) == 400.0 && FcWeightToOpenTypeDouble(200.0) == 700.0 && FcWeightToOpenTypeDouble(215.0) == 1000.0);
	CHECK(FcWeightToOpenTypeDouble(216.0) == -1.0 && FcWeightToOpenTypeDouble(__builtin_nan("")) == -1.0);
	FcPatternDestroy(0); FcObjectSetDestroy(0); FcCharSetDestroy(0); FcFontSetDestroy(0);
	FcPatternDestroy(p); FcObjectSetDestroy(os); FcCharSetDestroy(cs); FcFontSetDestroy(fs);
	printf("fontconfig_test OK (37/37 exports, expect_inter=%d)\n", expect_inter);
	return 0;
}
