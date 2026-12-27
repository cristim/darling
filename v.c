#include <CoreFoundation/CoreFoundation.h>
#include <stdio.h>
extern Boolean _CFURLCopyResourcePropertyForKeyFromCache(CFURLRef, CFStringRef, void *); extern CFDictionaryRef _CFURLCopyResourcePropertiesForKeysFromCache(CFURLRef, CFArrayRef);
static CFURLRef mk(void) { return CFURLCreateWithFileSystemPath(NULL, CFSTR("/etc/hosts"), kCFURLPOSIXPathStyle, false); }
static void show(const char *l, CFURLRef u, CFStringRef k) { CFTypeRef v = NULL; Boolean ok = CFURLCopyResourcePropertyForKey(u, k, &v, NULL); CFTypeRef w = NULL; Boolean c = _CFURLCopyResourcePropertyForKeyFromCache(u, k, &w); const void *ks[1] = { k }; CFArrayRef a = CFArrayCreate(NULL, ks, 1, &kCFTypeArrayCallBacks); CFDictionaryRef d = _CFURLCopyResourcePropertiesForKeysFromCache(u, a); printf("Z1 %s: read %d %s; cache %d %s; bulk %s %ld\n", l, ok, v ? "value" : "NULL", c, w ? "value" : "NULL", d ? "dictionary" : "NULL", d ? CFDictionaryGetCount(d) : -1L); }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); CFStringRef k = CFSTR("DarlingTestKey"); CFURLRef u;
	u = mk(); show("unset", u, k); show("unset, again", u, k);
	CFURLSetTemporaryResourcePropertyForKey(u, k, CFSTR("t")); show("set after a read", u, k); CFURLClearResourcePropertyCacheForKey(u, k); show("key cleared", u, k);
	u = mk(); CFURLSetTemporaryResourcePropertyForKey(u, k, CFSTR("t")); show("set first", u, k);
	u = mk(); CFTypeRef w = NULL; Boolean c = _CFURLCopyResourcePropertyForKeyFromCache(u, k, &w); printf("Z1 never read: cache %d\n", c); CFURLSetTemporaryResourcePropertyForKey(u, k, CFSTR("t")); c = _CFURLCopyResourcePropertyForKeyFromCache(u, k, &w); printf("Z1 set, never read: cache %d %s\n", c, w ? "value" : "NULL");
	u = mk(); show("real key", u, kCFURLNameKey); CFURLSetTemporaryResourcePropertyForKey(u, kCFURLNameKey, CFSTR("other")); CFTypeRef v = NULL; CFURLCopyResourcePropertyForKey(u, kCFURLNameKey, &v, NULL); printf("Z1 real key overridden after a read: %d\n", v && CFEqual(v, CFSTR("other")));
	u = mk(); CFURLSetTemporaryResourcePropertyForKey(u, kCFURLNameKey, CFSTR("other")); v = NULL; CFURLCopyResourcePropertyForKey(u, kCFURLNameKey, &v, NULL); printf("Z1 real key overridden before a read: %d\n", v && CFEqual(v, CFSTR("other"))); return 0; }
