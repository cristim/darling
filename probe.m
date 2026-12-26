// Runtime facts about two exported CloudKit classes. Serialized bytes are never printed.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <execinfo.h>
#include <signal.h>
#include <unistd.h>
#include <malloc/malloc.h>
#include <objc/message.h>
#include <objc/runtime.h>

#define SER "CKSerializeRecordModificationsOperation"
#define DES "CKDeserializeRecordModificationsOperation"
#define MSG(r, ...) ((r (*)(__VA_ARGS__))objc_msgSend)

static const char *variant = "both";
#define STAGE(x) (printf("STAGE %s\n", x), fflush(stdout))

// Image names only, so a crash shows which library faulted.
static void crashed(int sig)
{
    void *frames[24];
    int n = backtrace(frames, 24);
    for (int i = 2; i < n && i < 12; i++) {
        Dl_info info;
        const char *name = dladdr(frames[i], &info) && info.dli_fname ? strrchr(info.dli_fname, '/') : NULL;
        printf("CRASH sig=%d frame=%d image=%s\n", sig, i, name ? name + 1 : "?");
    }
    fflush(stdout);
    _exit(70);
}

static void images(void)
{
    const char *paths[] = {
        "/System/Library/Frameworks/CloudKit.framework/CloudKit",
        "/System/Library/Frameworks/CloudKitCode.framework/CloudKitCode",
        "/System/Library/PrivateFrameworks/CloudKitCode.framework/CloudKitCode",
    };
    for (int i = 0; i < 3; i++) printf("DLOPEN %s %s\n", paths[i], dlopen(paths[i], RTLD_NOW) ? "ok" : "fail");
}

static void classes(void)
{
    const char *names[] = { SER, DES };
    const char *sels[] = {
        "init", "initWithRecordsToSave:recordIDsToDelete:", "recordsToSave", "setRecordsToSave:", "recordIDsToDelete",
        "setRecordIDsToDelete:", "initWithData:", "initWithSerializedModifications:", "initWithSerializedRecordModifications:",
        "initWithSerializedData:", "initWithModificationData:", "serializedModifications", "serializedRecordModifications",
        "serializedData", "data", "setData:", "setSerializedModifications:",
        "serializeCompletionBlock", "setSerializeCompletionBlock:", "serializationCompletionBlock",
        "setSerializationCompletionBlock:", "setSerializeRecordModificationsCompletionBlock:", "serializeResultBlock",
        "setSerializeResultBlock:", "deserializeCompletionBlock", "setDeserializeCompletionBlock:",
        "deserializationCompletionBlock", "setDeserializationCompletionBlock:",
        "setDeserializeRecordModificationsCompletionBlock:", "deserializeResultBlock", "setDeserializeResultBlock:",
        "database", "setDatabase:",
    };
    for (int n = 0; n < 2; n++) {
        Class c = objc_getClass(names[n]);
        if (!c) { printf("NOCLASS %s\n", names[n]); continue; }
        printf("CLASS %s image=%s chain=", names[n], class_getImageName(c));
        for (Class s = class_getSuperclass(c); s; s = class_getSuperclass(s)) printf("%s ", class_getName(s));
        printf("\n");
        for (size_t i = 0; i < sizeof sels / sizeof *sels; i++) {
            SEL sel = sel_registerName(sels[i]);
            if (class_respondsToSelector(c, sel))
                printf("RESPONDS %s %s inherited=%d\n", names[n], sels[i], class_respondsToSelector(class_getSuperclass(c), sel));
            else
                printf("ABSENT %s %s\n", names[n], sels[i]);
        }
    }
    const char *syms[] = {
        "$sSo41CKDeserializeRecordModificationsOperationC12CloudKitCodeE22deserializeResultBlockys0I0OySaySo8CKRecordCG13recordsToSave_SaySo0K2IDCG09recordIDsM6Deletets5Error_pGcSgvs",
        "$sSo39CKSerializeRecordModificationsOperationC12CloudKitCodeE20serializeResultBlockys0I0Oy10Foundation4DataVs5Error_pGcSgvs",
        "$sSo39CKSerializeRecordModificationsOperationC12CloudKitCodeE13recordsToSave09recordIDsI6DeleteABSaySo8CKRecordCGSg_SaySo0N2IDCGSgtcfC",
    };
    for (int i = 0; i < 3; i++) {
        Dl_info info;
        void *p = dlsym(RTLD_DEFAULT, syms[i]);
        printf("SYM %d %s\n", i, p && dladdr(p, &info) ? info.dli_fname : "NOSYM");
    }
}

static void error(const char *tag, NSError *e)
{
    if (!e) { printf("%s error=nil\n", tag); return; }
    printf("%s error domain=%s code=%ld desc=%s\n", tag, e.domain.UTF8String, (long)e.code, e.localizedDescription.UTF8String);
}

// The arity of the completion blocks is unknown: only pointers that are heap or tagged objects are messaged.
static const char *kind(void *p)
{
    if (!p) return "nil";
    if (malloc_size(p) || dladdr(p, &(Dl_info){0})) return object_getClassName((id)p);
    return "not-an-object";
}

static void describe(void *p)
{
    id o = (id)p;
    if (!p || !strcmp(kind(p), "not-an-object")) return;
    if ([o isKindOfClass:[NSError class]]) error("ARG", o);
    else if ([o isKindOfClass:[NSData class]]) printf("DATA length=%lu\n", (unsigned long)[o length]);
    else if ([o isKindOfClass:[NSArray class]]) {
        printf("ARRAY count=%lu\n", (unsigned long)[o count]);
        for (id item in o) {
            if ([item isKindOfClass:objc_getClass("CKRecord")]) {
                id rid = [item valueForKey:@"recordID"];
                printf("RECORD type=%s title=%s name=%s zone=%s owner=%s\n", [[item valueForKey:@"recordType"] UTF8String],
                    [[[item valueForKey:@"title"] description] UTF8String], [[rid valueForKey:@"recordName"] UTF8String],
                    [[rid valueForKeyPath:@"zoneID.zoneName"] UTF8String], [[rid valueForKeyPath:@"zoneID.ownerName"] UTF8String]);
            } else if ([item isKindOfClass:objc_getClass("CKRecordID")]) {
                printf("RECORDID name=%s zone=%s owner=%s\n", [[item valueForKey:@"recordName"] UTF8String],
                    [[item valueForKeyPath:@"zoneID.zoneName"] UTF8String], [[item valueForKeyPath:@"zoneID.ownerName"] UTF8String]);
            }
        }
    }
}

static BOOL useSetter = YES;

static BOOL run(const char *tag, NSOperation *op, const char *const *setters, int count, NSData **out)
{
    dispatch_semaphore_t done = dispatch_semaphore_create(0), called = dispatch_semaphore_create(0);
    BOOL haveSetter = NO;
    for (int i = 0; i < count && !haveSetter; i++) {
        SEL sel = sel_registerName(setters[i]);
        if (!useSetter || ![op respondsToSelector:sel]) continue;
        haveSetter = YES;
        printf("%s uses %s\n", tag, setters[i]);
        MSG(void, id, SEL, id)(op, sel, ^(void *a, void *b) {
            printf("%s block entered a-nil=%d b-nil=%d\n", tag, !a, !b);
            fflush(stdout);
            printf("%s block a=%s b=%s\n", tag, kind(a), kind(b));
            fflush(stdout);
            if (out && a && [(id)a isKindOfClass:[NSData class]]) *out = [(NSData *)a copy];
            describe(a); describe(b);
            fflush(stdout);
            dispatch_semaphore_signal(called);
        });
    }
    op.completionBlock = ^{ dispatch_semaphore_signal(done); };
    NSOperationQueue *q = [[NSOperationQueue alloc] init];
    STAGE("queue");
    if (!strcmp(variant, "start")) [op start]; else [q addOperation:op];
    STAGE("queued");
    long t = dispatch_semaphore_wait(done, dispatch_time(DISPATCH_TIME_NOW, 6 * NSEC_PER_SEC));
    printf("%s finished=%d\n", tag, t == 0);
    fflush(stdout);
    if (t == 0) {
        for (NSString *key in @[ @"serializedModifications", @"recordsToSave", @"recordIDsToDelete" ]) {
            if (![op respondsToSelector:NSSelectorFromString(key)]) continue;
            id v = [op valueForKey:key];
            printf("%s property %s class=%s\n", tag, key.UTF8String, v ? object_getClassName(v) : "nil");
            describe(v);
            if (out && !*out && [v isKindOfClass:[NSData class]]) *out = [v copy];
        }
    }
    if (haveSetter)
        printf("%s block-called=%d\n", tag, dispatch_semaphore_wait(called, dispatch_time(DISPATCH_TIME_NOW, NSEC_PER_SEC)) == 0);
    return haveSetter;
}

static NSData *serialize(void)
{
    STAGE("ids");
    id rid = MSG(id, id, SEL, id)([objc_getClass("CKRecordID") alloc], sel_registerName("initWithRecordName:"), @"probe-save");
    id rec = MSG(id, id, SEL, id, id)([objc_getClass("CKRecord") alloc], sel_registerName("initWithRecordType:recordID:"), @"ProbeType", rid);
    MSG(void, id, SEL, id, id)(rec, sel_registerName("setObject:forKey:"), @"hello", @"title");
    id gone = MSG(id, id, SEL, id)([objc_getClass("CKRecordID") alloc], sel_registerName("initWithRecordName:"), @"probe-delete");
    STAGE("record-made");
    SEL init = sel_registerName("initWithRecordsToSave:recordIDsToDelete:");
    Class c = objc_getClass(SER);
    if (![c instancesRespondToSelector:init]) { printf("SERIALIZE no initializer\n"); return nil; }
    NSOperation *op = MSG(id, id, SEL, id, id)([c alloc], init,
        !strcmp(variant, "delete") ? nil : @[ rec ], !strcmp(variant, "save") ? nil : @[ gone ]);
    STAGE("op-made");
    const char *setters[] = { "setSerializeCompletionBlock:", "setSerializationCompletionBlock:",
        "setSerializeRecordModificationsCompletionBlock:", "setSerializeResultBlock:" };
    NSData *out = nil;
    run("SERIALIZE", op, setters, 4, &out);
    return out;
}

static void deserialize(void)
{
    NSData *data = !strcmp(variant, "junk") ? [NSData dataWithBytes:"x" length:1] : serialize();
    if (!data) { printf("DESERIALIZE no data\n"); return; }
    const char *inits[] = { "initWithSerializedModifications:", "initWithSerializedRecordModifications:",
        "initWithSerializedData:", "initWithModificationData:", "initWithData:" };
    Class c = objc_getClass(DES);
    for (int i = 0; i < 5; i++) {
        SEL sel = sel_registerName(inits[i]);
        if (![c instancesRespondToSelector:sel]) continue;
        printf("DESERIALIZE init %s\n", inits[i]);
        NSOperation *op = MSG(id, id, SEL, id)([c alloc], sel, data);
        const char *setters[] = { "setDeserializeCompletionBlock:", "setDeserializationCompletionBlock:",
            "setDeserializeRecordModificationsCompletionBlock:", "setDeserializeResultBlock:" };
        run("DESERIALIZE", op, setters, 4, NULL);
        return;
    }
    printf("DESERIALIZE no initializer\n");
}

int main(int argc, char **argv)
{
    setvbuf(stdout, NULL, _IOLBF, 0);
    @autoreleasepool {
        if (argc != 3) return 2;
        variant = argv[2];
        signal(SIGSEGV, crashed);
        signal(SIGBUS, crashed);
        signal(SIGABRT, crashed);
        signal(SIGTRAP, crashed);
        signal(SIGILL, crashed);
        images();
        @try {
            if (!strcmp(argv[1], "classes")) classes();
            else if (!strcmp(argv[1], "serialize")) serialize();
            else if (!strcmp(argv[1], "deserialize")) deserialize();
            else { useSetter = NO; serialize(); }
        } @catch (NSException *e) {
            printf("EXCEPTION %s %s\n", e.name.UTF8String, e.reason.UTF8String);
        }
    }
    return 0;
}
