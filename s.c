// Compares the private session dictionary with the public one. Prints names that we know, equality, counts and types only.
#include <ApplicationServices/ApplicationServices.h>
#include <dlfcn.h>
#include <stdio.h>
static CFTypeRef name(const char *n) { const CFStringRef *p = dlsym(RTLD_DEFAULT, n); return p ? *p : NULL; }
static void compare(const char *when, CFDictionaryRef a, CFDictionaryRef b) {
	printf("%s: private %d public %d", when, a != NULL, b != NULL); if (!a || !b) { puts(""); return; }
	printf(" type equal %d equal %d same object %d counts %ld %ld\n", CFGetTypeID(a) == CFGetTypeID(b), CFEqual(a, b), a == b, CFDictionaryGetCount(a), CFDictionaryGetCount(b));
	static const char *const known[] = { "kCGSSessionUserIDKey", "kCGSSessionUserNameKey", "kCGSSessionConsoleSetKey", "kCGSSessionOnConsoleKey", "kCGSessionLoginDoneKey", "kCGSSessionLongUserNameKey" };
	for (int i = 0; i < 6; i++) { CFStringRef k = CFStringCreateWithCString(NULL, known[i], kCFStringEncodingUTF8); const void *x = CFDictionaryGetValue(a, k), *y = CFDictionaryGetValue(b, k); CFTypeRef s = name(known[i]);
		printf("key %s: private %d public %d equal %d type %s constant %d\n", known[i], x != NULL, y != NULL, x && y && CFEqual(x, y), !x ? "-" : CFGetTypeID(x) == CFStringGetTypeID() ? "string" : CFGetTypeID(x) == CFNumberGetTypeID() ? "number" : CFGetTypeID(x) == CFBooleanGetTypeID() ? "boolean" : "other", s != NULL); }
	CFIndex n = CFDictionaryGetCount(a), only = 0; const void **k = calloc(n, sizeof(*k)); CFDictionaryGetKeysAndValues(a, k, NULL); for (CFIndex i = 0; i < n; i++) only += !CFDictionaryContainsKey(b, k[i]);
	printf("keys only in the private one %ld, retain count %ld\n", only, CFGetRetainCount(a)); }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); CFDictionaryRef (*f)(void) = dlsym(RTLD_DEFAULT, "CGSSessionCopyCurrentSessionProperties"); printf("function %d\n", f != NULL); if (!f) return 0;
	compare("first", f(), CGSessionCopyCurrentDictionary()); compare("second", f(), CGSessionCopyCurrentDictionary()); CFDictionaryRef a = f(), b = f(); printf("two calls: same object %d equal %d\n", a == b, a && b && CFEqual(a, b)); return 0; }
