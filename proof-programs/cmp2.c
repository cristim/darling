#include <stdio.h>
#include <string.h>
#include <stdlib.h>
#include <tidy.h>
#include <buffio.h>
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
int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	if (argc > 2) { int i = atoi(argv[1]);
		switch (atoi(argv[2])) { case 0: run(i, "plain", 0, no, 0, "utf8"); break; case 1: run(i, "force", 0, no, 0, "utf8"); break; case 2: run(i, "xhtml", TidyXhtmlOut, yes, 1, "utf8"); break;
		case 3: run(i, "xmltags", TidyXmlTags, yes, 0, "utf8"); break; case 4: run(i, "clean", TidyMakeClean, yes, 0, "ascii"); break; case 5: run(i, "body", TidyBodyOnly, yes, 0, "utf8"); } return 0; }
	printf("release %s\n", tidyReleaseDate());
	TidyDoc d = tidyCreate(); TidyIterator it = tidyGetOptionList(d); int n = 0;
	while (it) { TidyOption o = tidyGetNextOption(d, &it); TidyOptionType t = tidyOptGetType(o); n++;
		if (t == TidyString) { ctmbstr v = tidyOptGetValue(d, tidyOptGetId(o)); printf("OPT %d %s string %s\n", tidyOptGetId(o), tidyOptGetName(o), v ? v : "(null)"); }
		else if (t == TidyInteger) printf("OPT %d %s int %lu\n", tidyOptGetId(o), tidyOptGetName(o), tidyOptGetInt(d, tidyOptGetId(o))); else printf("OPT %d %s bool %d\n", tidyOptGetId(o), tidyOptGetName(o), tidyOptGetBool(d, tidyOptGetId(o))); }
	printf("options %d\n", n); tidyRelease(d); return 0;
}
