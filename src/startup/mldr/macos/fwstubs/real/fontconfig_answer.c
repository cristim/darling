// SPDX-License-Identifier: GPL-3.0-only
// Freestanding fontconfig answers for guests without host fontconfig or _elfcalls.
// Returns bundled open-source InterVariable.ttf when present on disk, otherwise behaves
// as a zero-font library (FcResultNoMatch = 1) with empty non-NULL sets so AppKit/Onyx2D
// do not crash or abort. Includes no SDK headers (matches fwstub_rt.h conventions).
extern int access(const char *path, int mode);
extern long write(int fd, const void *buf, unsigned long n);

#define FC_API __attribute__((visibility("default")))

static const char inter_path[] = "/usr/share/darling/fonts/Inter/InterVariable.ttf";
static const char inter_name[] = "Inter";
static const char inter_style[] = "Regular";
static const char banner[] = "STUB fontconfig: using InterVariable.ttf fallback when present\n";
static char said;
static void *token[8];
static void *one_font[1] = { token };
static struct { int nfont, sfont; void **fonts; } none, single = { 1, 1, one_font };

static void say_once(void) {
	if (!__atomic_exchange_n(&said, 1, __ATOMIC_RELAXED))
		(void)write(2, banner, sizeof(banner) - 1);
}

static int have_inter(void) { return access(inter_path, 4) == 0; }

static int eq_s(const char *a, const char *b) {
	if (!a || !b) return 0;
	while (*a && *a == *b) { a++; b++; }
	return *a == *b;
}

FC_API void *FcInitLoadConfig(void) { say_once(); return 0; }
FC_API void *FcPatternCreate(void) { say_once(); return token; }
FC_API void *FcObjectSetCreate(void) { say_once(); return token; }
FC_API void *FcCharSetCreate(void) { say_once(); return token; }
FC_API void *FcNameParse(const unsigned char *s) { (void)s; say_once(); return token; }

FC_API int FcPatternAddString(void *p, const char *o, const unsigned char *s) { (void)p; (void)o; (void)s; return 1; }
FC_API int FcPatternAddInteger(void *p, const char *o, int i) { (void)p; (void)o; (void)i; return 1; }
FC_API int FcPatternAddCharSet(void *p, const char *o, const void *c) { (void)p; (void)o; (void)c; return 1; }
FC_API int FcObjectSetAdd(void *s, const char *o) { (void)s; (void)o; return 1; }
FC_API int FcCharSetAddChar(void *c, unsigned u) { (void)c; (void)u; return 1; }

FC_API int FcPatternGetString(const void *p, const char *o, int n, unsigned char **s) {
	(void)p;
	if (n == 0 && have_inter()) {
		if (eq_s(o, "file")) { if (s) *s = (unsigned char *)inter_path; return 0; }
		if (eq_s(o, "family") || eq_s(o, "fullname") || eq_s(o, "postscriptname")) {
			if (s) *s = (unsigned char *)inter_name;
			return 0;
		}
		if (eq_s(o, "style")) { if (s) *s = (unsigned char *)inter_style; return 0; }
	}
	return 1;
}

FC_API int FcPatternGetInteger(const void *p, const char *o, int n, int *i) {
	(void)p;
	if (n == 0 && have_inter()) {
		if (eq_s(o, "index")) { if (i) *i = 0; return 0; }
		if (eq_s(o, "weight")) { if (i) *i = 80; return 0; }
	}
	return 1;
}

FC_API int FcPatternGetBool(const void *p, const char *o, int n, int *b) {
	(void)p;
	if (n == 0 && eq_s(o, "scalable") && have_inter()) { if (b) *b = 1; return 0; }
	return 1;
}

FC_API int FcPatternGetDouble(const void *p, const char *o, int n, double *d) {
	(void)p;
	if (n == 0 && eq_s(o, "weight") && have_inter()) { if (d) *d = 80.0; return 0; }
	return 1;
}

FC_API int FcPatternGetCharSet(const void *p, const char *o, int n, void **c) {
	(void)p; (void)o; (void)n; (void)c;
	return 1;
}

FC_API int FcPatternGetLangSet(const void *p, const char *o, int n, void **l) {
	(void)p; (void)o; (void)n; (void)l;
	return 1;
}

FC_API int FcCharSetIsSubset(const void *a, const void *b) { (void)a; (void)b; return 1; }
FC_API int FcLangSetHasLang(const void *l, const unsigned char *lang) { (void)l; (void)lang; return 2; }
FC_API int FcConfigBuildFonts(void *c) { (void)c; return 0; }
FC_API int FcConfigParseAndLoadFromMemory(void *c, const unsigned char *b, int complain) {
	(void)c; (void)b; (void)complain;
	return 0;
}
FC_API void FcConfigAppFontClear(void *c) { (void)c; }
FC_API void FcStrFree(unsigned char *s) { (void)s; }
FC_API unsigned char *FcNameUnparse(void *p) { (void)p; return 0; }

FC_API int FcConfigSubstitute(void *c, void *p, int k) { (void)c; (void)p; (void)k; say_once(); return 0; }
FC_API void FcDefaultSubstitute(void *p) { (void)p; say_once(); }
FC_API void *FcFontList(void *c, void *p, void *o) { (void)c; (void)p; (void)o; say_once(); return have_inter() ? &single : &none; }
FC_API void *FcFontSort(void *c, void *p, int t, void **cs, int *r) {
	(void)c; (void)p; (void)t;
	if (cs) *cs = 0;
	if (have_inter()) { if (r) *r = 0; say_once(); return &single; }
	if (r) *r = 1; say_once(); return &none;
}
FC_API void *FcFontMatch(void *c, void *p, int *r) {
	(void)c; (void)p;
	if (have_inter()) { if (r) *r = 0; say_once(); return token; }
	if (r) *r = 1; say_once(); return 0;
}
FC_API void *FcConfigGetFonts(void *c, int s) { (void)c; (void)s; say_once(); return have_inter() ? &single : &none; }
FC_API int FcConfigAppFontAddFile(void *c, const unsigned char *s) { (void)c; (void)s; say_once(); return 0; }
FC_API int FcConfigAppFontAddDir(void *c, const unsigned char *s) { (void)c; (void)s; say_once(); return 0; }
FC_API void FcPatternDestroy(void *p) { (void)p; }
FC_API void FcObjectSetDestroy(void *p) { (void)p; }
FC_API void FcCharSetDestroy(void *p) { (void)p; }
FC_API void FcFontSetDestroy(void *p) { (void)p; }

// Weights pairing OpenType usWeightClass with fontconfig FC_WEIGHT_* values (piecewise linear).
static const double ot[] = {0, 100, 200, 300, 350, 380, 400, 500, 600, 700, 800, 900, 1000};
static const double fc[] = {0, 0, 40, 50, 55, 75, 80, 100, 180, 200, 205, 210, 215};
static double lerp_table(const double *a, const double *b, double v) {
	int i = 0, last = (int)(sizeof(ot) / sizeof(*ot)) - 1;
	if (v >= a[last]) return b[last];
	while (i < last && a[i + 1] <= v) i++;
	return a[i + 1] == a[i] ? b[i + 1] : b[i] + (v - a[i]) * (b[i + 1] - b[i]) / (a[i + 1] - a[i]);
}
FC_API double FcWeightToOpenTypeDouble(double w) {
	if (!(w >= 0.0 && w <= 215.0)) return -1.0;
	return lerp_table(fc, ot, w);
}
FC_API int FcWeightFromOpenType(int w) { return w < 0 ? -1 : (int)(lerp_table(ot, fc, w) + 0.5); }
