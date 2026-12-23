// CFLAGS: -O1 -IDeveloper/Platforms/MacOSX.platform/Developer/SDKs/MacOSX.sdk/usr/include/libxml2 -lxml2
// libxml2 parses a small document and reports a broken one.
#include <libxml/parser.h>
#include <libxml/tree.h>
#include <stdio.h>
#include <string.h>

int main(void)
{
	const char* good = "<a><b n=\"7\">t&amp;x</b></a>";
	const char* broken = "<a><b></a>";
	xmlDocPtr doc = xmlReadMemory(good, (int) strlen(good), "good.xml", NULL, XML_PARSE_NONET);
	xmlNodePtr b = doc ? xmlDocGetRootElement(doc)->children : NULL;
	xmlChar* text = b ? xmlNodeGetContent(b) : NULL;
	xmlChar* n = b ? xmlGetProp(b, BAD_CAST "n") : NULL;
	if (!text || !n || strcmp((char*) text, "t&x") || strcmp((char*) n, "7") ||
		xmlReadMemory(broken, (int) strlen(broken), "bad.xml", NULL, XML_PARSE_NOERROR | XML_PARSE_NOWARNING)) {
		printf("FAIL: wrong parse\n");
		return 1;
	}
	printf("PASS\n");
	return 0;
}
