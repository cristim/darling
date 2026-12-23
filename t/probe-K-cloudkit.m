#import <CloudKit/CloudKit.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#include <signal.h>
#include <unistd.h>
#define T "K-cloudkit"
static const char *Str(id o)
{
    if (o == nil)
        return "nil";
    return [[[o description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String];
}

#define STEP(q, ...) \
    do { \
        @try { __VA_ARGS__; } \
        @catch (NSException *x_) { printf("%s: %s: exception = %s: %s\n", T, q, Str([x_ name]), Str([x_ reason])); } \
        @catch (id x_) { printf("%s: %s: exception = %s\n", T, q, Str(x_)); } \
    } while (0)
static const char *Err(NSError *e)
{
    if (e == nil)
        return "nil";
    return [[NSString stringWithFormat:@"%@ %ld", [e domain], (long)[e code]] UTF8String];
}

static void on_signal(int sig)
{
    static const char ill[] = "K-cloudkit: signal = SIGILL in the last printed call\n";
    static const char trap[] = "K-cloudkit: signal = SIGTRAP in the last printed call\n";
    static const char other[] = "K-cloudkit: signal = SIGABRT or SIGALRM in the last printed call\n";
    if (sig == SIGILL)
        write(STDOUT_FILENO, ill, sizeof(ill) - 1);
    else if (sig == SIGTRAP)
        write(STDOUT_FILENO, trap, sizeof(trap) - 1);
    else
        write(STDOUT_FILENO, other, sizeof(other) - 1);
    _exit(3);
}

static void options(const char *q, CKAllowedSharingOptions *o)
{
    if (o == nil) {
        printf("K-cloudkit: %s = nil\n", q);
        return;
    }
    printf("K-cloudkit: %s: permission, access options = %lu %lu\n", q,
        (unsigned long)[o allowedParticipantPermissionOptions], (unsigned long)[o allowedParticipantAccessOptions]);
    STEP(q, printf("K-cloudkit: %s: allowsAccessRequests = %d\n", q, [o allowsAccessRequests]));
    STEP(q, printf("K-cloudkit: %s: allowsParticipantsToInviteOthers = %d\n", q, [o allowsParticipantsToInviteOthers]));
}

#define BEFORE(call) printf("K-cloudkit: calling %s = now\n", call)
#define AFTER(call) printf("K-cloudkit: %s = returned\n", call)

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    signal(SIGILL, on_signal);
    signal(SIGTRAP, on_signal);
    signal(SIGABRT, on_signal);
    signal(SIGALRM, on_signal);
    alarm(30);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];
    __block CKAllowedSharingOptions *made = nil;
    STEP("standardOptions", {
        BEFORE("standardOptions");
        CKAllowedSharingOptions *standard = [CKAllowedSharingOptions standardOptions];
        AFTER("standardOptions");
        options("standardOptions", standard);
    });
    STEP("init", {
        BEFORE("initWithAllowedParticipantPermissionOptions");
        made = [[CKAllowedSharingOptions alloc]
            initWithAllowedParticipantPermissionOptions:CKSharingParticipantPermissionOptionReadOnly
            allowedParticipantAccessOptions:CKSharingParticipantAccessOptionSpecifiedRecipientsOnly];
        AFTER("initWithAllowedParticipantPermissionOptions");
        options("made", made);
    });
    STEP("copy", {
        BEFORE("copy");
        CKAllowedSharingOptions *copy = [[made copy] autorelease];
        AFTER("copy");
        printf("K-cloudkit: copy is same pointer = %d\n", copy == made);
        options("copy", copy);
    });
    STEP("archive", {
        NSError *error = nil;
        BEFORE("archive");
        NSData *data = [NSKeyedArchiver archivedDataWithRootObject:made requiringSecureCoding:YES error:&error];
        printf("K-cloudkit: archive length, error = %lu %s\n", (unsigned long)[data length], Err(error));
        BEFORE("unarchive");
        CKAllowedSharingOptions *decoded = data == nil ? nil
            : [NSKeyedUnarchiver unarchivedObjectOfClass:[CKAllowedSharingOptions class] fromData:data error:&error];
        printf("K-cloudkit: unarchive error = %s\n", Err(error));
        options("decoded", decoded);
    });
    __block CKContainer *container = nil;
    STEP("containerWithIdentifier", {
        BEFORE("containerWithIdentifier");
        container = [CKContainer containerWithIdentifier:@"iCloud.org.example.probe"];
        AFTER("containerWithIdentifier");
        printf("K-cloudkit: container is nil = %d\n", container == nil);
    });
    STEP("observer", {
        BEFORE("CKSystemSharingUIObserver initWithContainer");
        CKSystemSharingUIObserver *observer = [[[CKSystemSharingUIObserver alloc] initWithContainer:container]
            autorelease];
        AFTER("CKSystemSharingUIObserver initWithContainer");
        printf("K-cloudkit: observer nil, save block nil, stop block nil = %d %d %d\n", observer == nil,
            [observer systemSharingUIDidSaveShareBlock] == nil, [observer systemSharingUIDidStopSharingBlock] == nil);
    });
    [made release];
    [pool drain];
    return 0;
}
