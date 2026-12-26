// Public runtime API only: which methods PBDataReader has, and how they behave.
#import <Foundation/Foundation.h>
#import <objc/runtime.h>
#import <objc/message.h>
#include <dlfcn.h>
#define U(o, s) ((unsigned long long (*)(id, SEL))objc_msgSend)(o, sel_registerName(s))
#define B(o, s) ((BOOL (*)(id, SEL))objc_msgSend)(o, sel_registerName(s))
#define HAS(o, s) [o respondsToSelector:sel_registerName(s)]
typedef struct { size_t a, b, c, d; } Mark;
static void *h;
static void show(const char *what, id r) {
	printf("%-28s", what);
	const char *names[] = {"position", "length", "hasError", "hasMoreData", "isAtEnd"};
	for (int i = 0; i < 5; i++) if (HAS(r, names[i])) printf(" %s=%llu", names[i], i < 2 ? U(r, names[i]) : (unsigned long long)B(r, names[i]));
	BOOL (*more)(id) = dlsym(h, "PBReaderHasMoreData"), (*err)(id) = dlsym(h, "PBReaderHasError");
	if (more) printf(" fnMore=%d", more(r)); if (err) printf(" fnError=%d", err(r));
	printf("\n");
}
static void set(id r, const char *s, unsigned long long v) { if (HAS(r, s)) { @try { ((void (*)(id, SEL, unsigned long long))objc_msgSend)(r, sel_registerName(s), v); } @catch (NSException *e) { printf("%s raised %s\n", s, e.reason.UTF8String); } } else printf("no %s\n", s); }
int main(void) { @autoreleasepool {
	h = dlopen("/System/Library/PrivateFrameworks/ProtocolBuffer.framework/ProtocolBuffer", RTLD_NOW); if (!h) { printf("%s\n", dlerror()); return 1; }
	Class c = objc_getClass("PBDataReader"); unsigned n; Method *m = class_copyMethodList(c, &n);
	for (unsigned i = 0; i < n; i++) printf("-%s %s\n", sel_getName(method_getName(m[i])), method_getTypeEncoding(m[i]));
	objc_property_t *p = class_copyPropertyList(c, &n); for (unsigned i = 0; i < n; i++) printf("@property %s %s\n", property_getName(p[i]), property_getAttributes(p[i]));
	printf("superclass %s\n", class_getName(class_getSuperclass(c)));
	const char *f[] = {"PBReaderHasMoreData","PBReaderHasError","PBReaderReadTag32AndType","PBReaderReadTag64AndType","PBReaderReadUint32","PBReaderReadString","PBReaderReadData","PBReaderPlaceMark","PBReaderRecallMark","PBReaderSkipValueWithTag"};
	for (int i = 0; i < 10; i++) printf("%s %s\n", f[i], dlsym(h, f[i]) ? "exported" : "NOT exported");
	id (^mk)(NSData *) = ^id(NSData *d) { return ((id (*)(id, SEL, id))objc_msgSend)([c alloc], sel_registerName("initWithData:"), d); };
	const uint8_t bytes[] = {0x08, 0x05, 0x12, 0x03, 'a', 'b', 'c', 0x18, 0x07}; NSData *d = [NSData dataWithBytes:bytes length:9];
	id r = mk(d); show("fresh", r); show("nil data", mk(nil)); show("empty", mk([NSData data]));
	void (*tag)(id, uint32_t *, uint8_t *) = dlsym(h, "PBReaderReadTag32AndType"); uint32_t (*u32)(id) = dlsym(h, "PBReaderReadUint32");
	BOOL (*place)(id, void *) = dlsym(h, "PBReaderPlaceMark"); void (*recall)(id, void *) = dlsym(h, "PBReaderRecallMark"); NSString *(*str)(id) = dlsym(h, "PBReaderReadString");
	uint32_t t; uint8_t ty;
	if (tag && u32) { tag(r, &t, &ty); show("after tag", r); printf("value %u\n", u32(r)); show("after varint", r); tag(r, &t, &ty); show("after second tag", r);
		if (place && recall) { Mark mk1 = {0}; printf("place %d\n", place(r, &mk1)); show("inside mark", r); recall(r, &mk1); show("after recall", r); }
		tag(r, &t, &ty); u32(r); show("at the end", r); u32(r); show("read past the end", r); }
	id q = mk(d); set(q, "setPosition:", 2); show("setPosition 2", q); set(q, "setPosition:", 9); show("setPosition 9", q); set(q, "setPosition:", 50); show("setPosition 50", q); set(q, "setPosition:", 0); show("setPosition 0", q);
	q = mk(d); set(q, "setLength:", 4); show("setLength 4", q); set(q, "setLength:", 100); show("setLength 100", q); 
	const uint8_t bad[] = {0x05, 'a'}; q = mk([NSData dataWithBytes:bad length:2]); if (str) { NSString *s = str(q); printf("cut-off string: %s\n", s.description.UTF8String); show("cut-off string", q); }
	const uint8_t utf[] = {0x02, 0xff, 0xfe}; q = mk([NSData dataWithBytes:utf length:3]); if (str) { NSString *s = str(q); printf("invalid UTF-8: %s\n", s.description.UTF8String); show("invalid UTF-8", q); }
	const uint8_t over[] = {0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,0xff,0x01}; q = mk([NSData dataWithBytes:over length:12]); if (u32) { printf("overlong varint: %u\n", u32(q)); show("overlong varint", q); }
	const uint8_t cut[] = {0x80}; q = mk([NSData dataWithBytes:cut length:1]); if (u32) { printf("cut varint: %u\n", u32(q)); show("cut varint", q); }
} return 0; }
