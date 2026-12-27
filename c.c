#include <CoreFoundation/CoreFoundation.h>
#include <dlfcn.h>
#include <stdio.h>
#include <stdlib.h>
static void show(const char *what, CFTypeRef v) { CFStringRef s = v ? CFStringCreateWithFormat(NULL, NULL, CFSTR("%@ (type %@)"), v, CFCopyTypeIDDescription(CFGetTypeID(v))) : CFSTR("-"); char b[400]; CFStringGetCString(s, b, sizeof b, kCFStringEncodingUTF8); for (char *p = b; *p; p++) if (*p == '\n') *p = ' '; printf("CA   %s: %s\n", what, b); }
static CFPropertyListRef (*withContainer)(CFStringRef, CFStringRef, CFStringRef);
static void look(const char *k) { CFStringRef key = CFStringCreateWithCString(NULL, k, kCFStringEncodingUTF8); char t[90];
 snprintf(t, 90, "%s current", k); show(t, CFPreferencesCopyAppValue(key, kCFPreferencesCurrentApplication)); snprintf(t, 90, "%s other", k); show(t, CFPreferencesCopyAppValue(key, CFSTR("org.darlinghq.other")));
 snprintf(t, 90, "%s value", k); show(t, CFPreferencesCopyValue(key, kCFPreferencesCurrentApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost));
 if (withContainer) { snprintf(t, 90, "%s container", k); show(t, withContainer(key, CFSTR("org.darlinghq.other"), CFSTR("/tmp/cfargs-container"))); }
 Boolean ok; CFIndex n = CFPreferencesGetAppIntegerValue(key, kCFPreferencesCurrentApplication, &ok); printf("CA   %s int %ld %d", k, n, ok); Boolean b = CFPreferencesGetAppBooleanValue(key, kCFPreferencesCurrentApplication, &ok); printf(" bool %d %d forced %d\n", b, ok, CFPreferencesAppValueIsForced(key, kCFPreferencesCurrentApplication)); }
int main(int argc, char **argv) { setvbuf(stdout, NULL, _IONBF, 0); withContainer = dlsym(RTLD_DEFAULT, "_CFPreferencesCopyAppValueWithContainer"); printf("CA start foundation %d container fn %d\n", dlopen("/System/Library/Frameworks/Foundation.framework/Foundation", RTLD_NOLOAD) != NULL, withContainer != NULL);
 const char *keys[] = { "word", "num", "yes", "list", "dict", "empty", "last" }; for (int i = 0; i < 7; i++) look(keys[i]);
 puts("CA set word"); CFPreferencesSetAppValue(CFSTR("word"), CFSTR("stored"), kCFPreferencesCurrentApplication); look("word"); CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication); look("word");
 void (*reg)(CFDictionaryRef) = dlsym(RTLD_DEFAULT, "_CFXPreferencesRegisterDefaultValues"); printf("CA register %d\n", reg != NULL); const void *k[] = { CFSTR("word"), CFSTR("fresh") }, *v[] = { CFSTR("registered"), CFSTR("registered") }; if (reg) { reg(CFDictionaryCreate(NULL, k, v, 2, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks)); look("word"); look("fresh"); }
 CFPreferencesSetAppValue(CFSTR("word"), NULL, kCFPreferencesCurrentApplication); CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication); CFPreferencesFlushCaches(); puts("CA flushed"); look("word"); look("fresh");
 CFArrayRef names = CFPreferencesCopyKeyList(kCFPreferencesCurrentApplication, kCFPreferencesCurrentUser, kCFPreferencesAnyHost); show("key list", names); return 0; }
