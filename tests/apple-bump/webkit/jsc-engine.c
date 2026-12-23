// CFLAGS: -framework JavaScriptCore
// JavaScriptCore: strings, regular expressions, garbage collection, typed arrays and loops hot enough for the JIT.
#include <JavaScriptCore/JavaScript.h>
#include <stdio.h>
#include <string.h>

static int failures;
static void check(JSGlobalContextRef context, const char *what, const char *source, const char *expected)
{
	JSStringRef script = JSStringCreateWithUTF8CString(source);
	JSValueRef exception = NULL, value = JSEvaluateScript(context, script, NULL, NULL, 1, &exception);
	JSStringRelease(script);
	char result[256] = "";
	JSStringRef string = JSValueToStringCopy(context, exception != NULL ? exception : value, NULL);
	JSStringGetUTF8CString(string, result, sizeof result);
	JSStringRelease(string);
	int ok = strcmp(result, expected) == 0;
	printf("%s: %s (%s)\n", ok ? "PASS" : "FAIL", what, result);
	fflush(stdout);
	failures += !ok;
}

int main(void)
{
	JSGlobalContextRef c = JSGlobalContextCreate(NULL);
	check(c, "strings", "['b','a','c'].sort().join('') + '\\u00e9'.normalize('NFD').length + 'abc'.padStart(5, '-').toUpperCase()", "abc2--ABC");
	check(c, "regular expressions", "'2026-12-24'.replace(/(?<y>\\d+)-(?<m>\\d+)-(?<d>\\d+)/, '$<d>.$<m>.$<y>') + /(?<=a)b+/u.exec('xabbb')[0]", "24.12.2026bbb");
	check(c, "hot loop", "(() => { let s = 0; for (let i = 0; i < 5e6; i++) s = (s + i * 3) | 0; return s; })()", "633038624");
	check(c, "hot property deletes", "(() => { let n = 0; for (let i = 0; i < 3e5; i++) { const o = {p: i, q: 1}; delete o.p; if (!('p' in o) && o.q === 1) n++; } return n; })()", "300000");
	check(c, "hot computed deletes", "(() => { let n = 0; const k = ['a', 'b', 'c']; for (let i = 0; i < 3e5; i++) { const o = {a: 1, b: 2, c: 3}; delete o[k[i % 3]]; n += Object.keys(o).length; } return n; })()", "600000");
	check(c, "hot floating point", "(() => { const a = new Float64Array(1000); for (let r = 0; r < 2000; r++) for (let i = 0; i < 1000; i++) a[i] += i * 0.5; return a[999]; })()", "999000");
	check(c, "garbage", "(() => { let k = []; for (let i = 0; i < 2e6; i++) { const o = {i, s: 'x' + i}; if (i % 1e5 === 0) k.push(o); } return k.length + k[19].s; })()", "20x1900000");
	JSGarbageCollect(c);
	check(c, "exceptions", "try { null.x } catch (e) { e instanceof TypeError }", "true");
	check(c, "classes and generators", "(() => { class A { #v = 3; *g() { yield* [this.#v, 4]; } } return [...new A().g()].join(); })()", "3,4");
	JSGlobalContextRelease(c);
	return failures != 0;
}
