// CFLAGS: -Isrc/external/tidy/tidy/tidy/include
// test-only: the output of 108 cases, hashed, against the output of macOS 26.7.3
#include <dlfcn.h>
#include <stdarg.h>
#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <tidy.h>
#include <buffio.h>
static void *lib;
static void *sym(const char *n) { void *p = dlsym(lib, n); if (!p) { fprintf(stderr, "missing %s\n", n); exit(3); } return p; }
static unsigned long long hash = 0xcbf29ce484222325ULL; static size_t total;
static void put(const char *f, ...) { static char b[1 << 20]; va_list a; va_start(a, f); vsnprintf(b, sizeof b, f, a); va_end(a);
	for (char *c = b; *c; c++) if (*c != '\r') { hash = (hash ^ (unsigned char) *c) * 0x100000001b3ULL; total++; } }
#define printf put
#define tidyBufFree ((__typeof__(&tidyBufFree)) sym("tidyBufFree"))
#define tidyCleanAndRepair ((__typeof__(&tidyCleanAndRepair)) sym("tidyCleanAndRepair"))
#define tidyCreate ((__typeof__(&tidyCreate)) sym("tidyCreate"))
#define tidyDetectedHtmlVersion ((__typeof__(&tidyDetectedHtmlVersion)) sym("tidyDetectedHtmlVersion"))
#define tidyDetectedXhtml ((__typeof__(&tidyDetectedXhtml)) sym("tidyDetectedXhtml"))
#define tidyErrorCount ((__typeof__(&tidyErrorCount)) sym("tidyErrorCount"))
#define tidyGetNextOption ((__typeof__(&tidyGetNextOption)) sym("tidyGetNextOption"))
#define tidyGetOptionList ((__typeof__(&tidyGetOptionList)) sym("tidyGetOptionList"))
#define tidyOptGetBool ((__typeof__(&tidyOptGetBool)) sym("tidyOptGetBool"))
#define tidyOptGetId ((__typeof__(&tidyOptGetId)) sym("tidyOptGetId"))
#define tidyOptGetInt ((__typeof__(&tidyOptGetInt)) sym("tidyOptGetInt"))
#define tidyOptGetName ((__typeof__(&tidyOptGetName)) sym("tidyOptGetName"))
#define tidyOptGetType ((__typeof__(&tidyOptGetType)) sym("tidyOptGetType"))
#define tidyOptGetValue ((__typeof__(&tidyOptGetValue)) sym("tidyOptGetValue"))
#define tidyOptSetBool ((__typeof__(&tidyOptSetBool)) sym("tidyOptSetBool"))
#define tidyOptSetInt ((__typeof__(&tidyOptSetInt)) sym("tidyOptSetInt"))
#define tidyOptSetValue ((__typeof__(&tidyOptSetValue)) sym("tidyOptSetValue"))
#define tidyParseString ((__typeof__(&tidyParseString)) sym("tidyParseString"))
#define tidyRelease ((__typeof__(&tidyRelease)) sym("tidyRelease"))
#define tidyReleaseDate ((__typeof__(&tidyReleaseDate)) sym("tidyReleaseDate"))
#define tidyRunDiagnostics ((__typeof__(&tidyRunDiagnostics)) sym("tidyRunDiagnostics"))
#define tidySaveBuffer ((__typeof__(&tidySaveBuffer)) sym("tidySaveBuffer"))
#define tidySetErrorBuffer ((__typeof__(&tidySetErrorBuffer)) sym("tidySetErrorBuffer"))
#define tidyWarningCount ((__typeof__(&tidyWarningCount)) sym("tidyWarningCount"))
static const char *const docs[] = {
 "<title>t</title><p>a<br>b", "", "plain text", "<html><head></head><body><b><i>x</b></i></body></html>",
 "<p>one<p>two<ul><li>a<li>b</ul>", "<table><tr><td>1<td>2<tr><td>3</table>", "<a href=\"x y.html\">l</a><img src=a.png>",
 "<p>&nbsp;&copy; &unknown; &amp &#8364; \xe2\x82\xac \xc3\xa9</p>", "<script>if (a < b && c) { x(\"</p>\"); }</script><style>p { color: red }</style>",
 "<font color=red size=2>f</font><center>c</center>", "<div><p>a</div>b</p>", "<!DOCTYPE html><article><header>h</header><section>s</section></article>",
 "<h1>a<h2>b</h1>", "<form><input type=text name=q value=\"a'b\"><select><option>1<option selected>2</select></form>",
 "<!-- c -- d --><p id=1 id=2 class='a b'>dup</p>", "<pre>  a\n   b </pre><p>   many    spaces   and a rather long line of text that has to be wrapped somewhere near column sixty eight </p>",
 "<?xml version=\"1.0\"?><root><a/>t</root>", "<p onclick='f()'>x</p><custom-tag>y</custom-tag><blink>z</blink>" };
static void run(int i, const char *mode, TidyOptionId a, Bool av, int indent, ctmbstr enc)
{
	TidyDoc d = tidyCreate(); TidyBuffer e = {0}, o = {0}; if (a) tidyOptSetBool(d, a, av); if (indent) tidyOptSetInt(d, TidyIndentContent, 2);
	tidyOptSetValue(d, TidyCharEncoding, enc); if (!strcmp(mode, "force")) tidyOptSetBool(d, TidyForceOutput, yes); if (a == TidyXmlTags) tidyOptSetBool(d, TidyXmlOut, yes);
	tidySetErrorBuffer(d, &e); int p = tidyParseString(d, docs[i]), c = tidyCleanAndRepair(d), g = tidyRunDiagnostics(d), s = tidySaveBuffer(d, &o);
	printf("== %d %s parse=%d clean=%d diag=%d save=%d errors=%u warnings=%u html=%d xhtml=%d\n", i, mode, p, c, g, s, tidyErrorCount(d), tidyWarningCount(d), tidyDetectedHtmlVersion(d), tidyDetectedXhtml(d));
	printf("%s\n-- messages\n%s\n", o.bp ? (char *)o.bp : "(null)", e.bp ? (char *)e.bp : "(null)"); tidyBufFree(&o); tidyBufFree(&e); tidyRelease(d);
}
int main(void)
{
	lib = dlopen("/usr/lib/libtidy.A.dylib", RTLD_NOW); if (!lib) { fprintf(stderr, "%s\n", dlerror()); return 2; }
	printf("release %s\n", tidyReleaseDate());
	TidyDoc d = tidyCreate(); TidyIterator it = tidyGetOptionList(d); int n = 0;
	while (it) { TidyOption o = tidyGetNextOption(d, &it); TidyOptionType t = tidyOptGetType(o); n++;
		if (t == TidyString) { ctmbstr v = tidyOptGetValue(d, tidyOptGetId(o)); printf("OPT %d %s string %s\n", tidyOptGetId(o), tidyOptGetName(o), v ? v : "(null)"); }
		else if (t == TidyInteger) printf("OPT %d %s int %lu\n", tidyOptGetId(o), tidyOptGetName(o), tidyOptGetInt(d, tidyOptGetId(o))); else printf("OPT %d %s bool %d\n", tidyOptGetId(o), tidyOptGetName(o), tidyOptGetBool(d, tidyOptGetId(o))); }
	printf("options %d\n", n); tidyRelease(d); 
	static const struct { const char *mode; TidyOptionId a; Bool av; int indent; const char *enc; } m[] = { {"plain", 0, no, 0, "utf8"}, {"force", 0, no, 0, "utf8"}, {"xhtml", TidyXhtmlOut, yes, 1, "utf8"}, {"xmltags", TidyXmlTags, yes, 0, "utf8"}, {"clean", TidyMakeClean, yes, 0, "ascii"}, {"body", TidyBodyOnly, yes, 0, "utf8"} };
	for (int i = 0; i < 18; i++) for (int k = 0; k < 6; k++) run(i, m[k].mode, m[k].a, m[k].av, m[k].indent, m[k].enc);
	fprintf(stderr, "%s, %zu bytes, hash %llx\n", tidyReleaseDate(), total, hash);
	int ok = total == 65714 && hash == 0x6de6d03cae13ee95ULL; fputs(ok ? "PASS\n" : "FAIL\n", stdout); return !ok;
}
