// What CGFontGetGlyphsForUnichars and CGFontGetGlyphPath do, seen from outside. Every risky call runs in its own process.
#include <CoreText/CoreText.h>
#include <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>
typedef uint64_t (*GlyphsFn)(CGFontRef, const UniChar *, CGGlyph *, size_t);
typedef CGPathRef (*PathFn)(CGFontRef, const CGAffineTransform *, int, CGGlyph);
static GlyphsFn glyphsFn; static PathFn pathFn; static CGFontRef font; static double em;
static void count(void *info, const CGPathElement *e) { ((int *)info)[e->type]++; }
static void show(const char *what, const CGAffineTransform *m, int n, CGGlyph g) {
	CGPathRef p = pathFn(font, m, n, g);
	if (!p) { printf("%s: NULL\n", what); return; }
	int k[5] = {0}; CGPathApply(p, k, count); CGRect b = CGPathGetPathBoundingBox(p);
	printf("%s: retain %ld empty %d elements m%d l%d q%d c%d z%d box %.4f %.4f %.4f %.4f\n", what, (long)CFGetRetainCount(p), CGPathIsEmpty(p), k[0], k[1], k[2], k[3], k[4], b.origin.x, b.origin.y, b.size.width, b.size.height);
}
static void part(int i) {
	UniChar text[] = { 'A', 'z', ' ', 0xe9, 0xe123, 0xffff, 0, 0xd83d, 0xde00 };
	CGGlyph g[9]; memset(g, 0x55, sizeof g);
	CGGlyph A; UniChar a = 'A'; CTFontRef ct = CTFontCreateWithGraphicsFont(font, 1000, NULL, NULL); CTFontGetGlyphsForCharacters(ct, &a, &A, 1);
	CGGlyph space; UniChar s = ' '; CTFontGetGlyphsForCharacters(ct, &s, &space, 1);
	CGAffineTransform scale = CGAffineTransformMakeScale(12, 12), move = CGAffineTransformMake(1, 0, 0, 1, 5, 7), flip = CGAffineTransformMake(2, 0, 0, -3, 1, 0);
	switch (i) {
	case 0: { uint64_t r = glyphsFn(font, text, g, 9); printf("glyphs, return register %#llx:", (unsigned long long)r); for (int j = 0; j < 9; j++) printf(" %u", g[j]);
		CGGlyph c[9]; memset(c, 0x55, sizeof c); bool ok = CTFontGetGlyphsForCharacters(ct, text, c, 9); printf("\nCTFont, %d:", ok); for (int j = 0; j < 9; j++) printf(" %u", c[j]); puts(""); break; }
	case 1: { uint64_t r = glyphsFn(font, text, g, 2); printf("two only, %#llx: %u %u next %#x\n", (unsigned long long)r, g[0], g[1], g[2]); break; }
	case 2: { CGRect b; bool ok = CGFontGetGlyphBBoxes(font, &A, 1, &b); CGPathRef p = CTFontCreatePathForGlyph(ct, A, NULL); CGRect q = CGPathGetPathBoundingBox(p);
		printf("units per em %g, A is %u, glyph box %d: %g %g %g %g, CTFont path at 1000: %.3f %.3f %.3f %.3f\n", em, A, ok, b.origin.x, b.origin.y, b.size.width, b.size.height, q.origin.x, q.origin.y, q.size.width, q.size.height); break; }
	case 3: show("path A, identity", &CGAffineTransformIdentity, 0, A); break;
	case 4: show("path A, NULL matrix", NULL, 0, A); break;
	case 5: show("path A, scale 12", &scale, 0, A); break;
	case 6: show("path A, moved 5 7", &move, 0, A); break;
	case 7: show("path A, 2 0 0 -3 1 0", &flip, 0, A); break;
	case 8: show("path A, int 1", &CGAffineTransformIdentity, 1, A); break;
	case 9: show("path A, int 2", &CGAffineTransformIdentity, 2, A); break;
	case 10: show("path A, int -1", &CGAffineTransformIdentity, -1, A); break;
	case 11: show("path of space", &CGAffineTransformIdentity, 0, space); break;
	case 12: show("path of glyph 0", &CGAffineTransformIdentity, 0, 0); break;
	case 13: show("path of glyph 65535", &CGAffineTransformIdentity, 0, 65535); break;
	case 14: { CGFontRef f = font; font = NULL; show("path, NULL font", &CGAffineTransformIdentity, 0, A); font = f; break; }
	case 15: { uint64_t r = glyphsFn(NULL, text, g, 1); printf("glyphs, NULL font: %#llx, glyph %#x\n", (unsigned long long)r, g[0]); break; }
	case 16: { CGPathRef p = pathFn(font, &CGAffineTransformIdentity, 0, A), q = pathFn(font, &CGAffineTransformIdentity, 0, A); printf("two calls: same object %d, equal %d\n", p == q, CGPathEqualToPath(p, q)); break; }
	}
}
int main(int argc, char **argv) {
	glyphsFn = (GlyphsFn)dlsym(RTLD_DEFAULT, "CGFontGetGlyphsForUnichars"); pathFn = (PathFn)dlsym(RTLD_DEFAULT, "CGFontGetGlyphPath");
	const char *names[] = { "Helvetica", "Menlo-Regular", "TimesNewRomanPSMT" };
	if (argc > 2) { CFStringRef n = CFStringCreateWithCString(NULL, names[atoi(argv[1])], kCFStringEncodingUTF8); font = CGFontCreateWithFontName(n); if (!font) return 9; em = CGFontGetUnitsPerEm(font); part(atoi(argv[2])); return 0; }
	printf("CGFontGetGlyphsForUnichars %s, CGFontGetGlyphPath %s, CGFontGetGlyphBBoxes %s\n", glyphsFn ? "found" : "missing", pathFn ? "found" : "missing", dlsym(RTLD_DEFAULT, "CGFontGetGlyphBBoxes") ? "found" : "missing");
	for (int f = 0; f < 3; f++) { printf("## %s\n", names[f]);
		for (int i = 0; i <= 16; i++) { if ((i == 0 || i == 1 || i == 15) ? !glyphsFn : i != 2 && !pathFn) continue; fflush(stdout);
			char c[4096]; snprintf(c, sizeof c, "exec '%s' %d %d", argv[0], f, i); int r = system(c); if (r) printf("part %d: %s %d\n", i, WIFSIGNALED(r) ? "signal" : "status", WIFSIGNALED(r) ? WTERMSIG(r) : WEXITSTATUS(r)); } }
	return 0;
}
