// Do handlers of UNUserNotificationCenter overlap, in which order do they come, may one wait for another? Numbers only.
#import <Cocoa/Cocoa.h>
#import <UserNotifications/UserNotifications.h>
#include <stdatomic.h>
#include <stdio.h>
static UNUserNotificationCenter *c; static atomic_int active, peak, seq;
static void ask(int kind, void (^h)(void)) { if (kind == 0) [c getNotificationSettingsWithCompletionHandler:^(id s) { h(); }]; else if (kind == 1) [c getNotificationCategoriesWithCompletionHandler:^(id s) { h(); }]; else if (kind == 2) [c getPendingNotificationRequestsWithCompletionHandler:^(id s) { h(); }]; else [c getDeliveredNotificationsWithCompletionHandler:^(id s) { h(); }]; }
static void burst(const char *name, int a, int b) { dispatch_group_t g = dispatch_group_create(); atomic_store(&peak, 0); atomic_store(&seq, 0); __block atomic_int wrong = 0; int n = 12;
    for (int i = 0; i < n; i++) { dispatch_group_enter(g); ask(i % 2 ? b : a, ^{ int now = atomic_fetch_add(&active, 1) + 1, p = atomic_load(&peak); while (now > p && !atomic_compare_exchange_weak(&peak, &p, now)); if (atomic_fetch_add(&seq, 1) != i) atomic_fetch_add(&wrong, 1); usleep(100000); atomic_fetch_sub(&active, 1); dispatch_group_leave(g); }); }
    long r = dispatch_group_wait(g, dispatch_time(DISPATCH_TIME_NOW, 6 * NSEC_PER_SEC)); printf("burst %-22s done %d, most at once %d, out of order %d of %d\n", name, r == 0, atomic_load(&peak), atomic_load(&wrong), n); }
int main(void) { setvbuf(stdout, NULL, _IONBF, 0); @autoreleasepool { c = [UNUserNotificationCenter currentNotificationCenter];
    burst("settings", 0, 0); burst("categories", 1, 1); burst("pending", 2, 2); burst("settings+categories", 0, 1); burst("settings+delivered", 0, 3); burst("pending+delivered", 2, 3);
    for (int k = 0; k < 4; k++) { dispatch_semaphore_t o = dispatch_semaphore_create(0); __block int inner = -1; ask(k, ^{ dispatch_semaphore_t s = dispatch_semaphore_create(0); ask(k, ^{ dispatch_semaphore_signal(s); }); inner = dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 2 * NSEC_PER_SEC)) == 0; dispatch_semaphore_signal(o); }); dispatch_semaphore_wait(o, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)); printf("nested kind %d: inner wait ok %d\n", k, inner); }
    } return 0; }
