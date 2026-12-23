// CFLAGS: -framework JavaScriptCore -framework CoreFoundation
// JavaScriptCore evaluates a script on the main thread and on a new one (darling#1691 crashes near it on arm64).
#include <JavaScriptCore/JavaScriptCore.h>
#include <pthread.h>
#include <stdio.h>
static void *eval(void *name)
{
	JSGlobalContextRef c = JSGlobalContextCreate(NULL);
	JSStringRef s = JSStringCreateWithUTF8CString("var a = []; for (var i = 0; i < 2000; i++) a.push('x' + i); a.length");
	JSValueRef v = JSEvaluateScript(c, s, NULL, NULL, 1, NULL);
	printf("%s: %g\n", (char *)name, v ? JSValueToNumber(c, v, NULL) : -1);
	return NULL;
}
int main(void)
{
	pthread_t t;
	setvbuf(stdout, NULL, _IONBF, 0);
	eval("main thread");
	pthread_create(&t, NULL, eval, "new thread");
	pthread_join(t, NULL);
	return 0;
}
