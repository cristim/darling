#include <SystemConfiguration/SystemConfiguration.h>
#include <Network/Network.h>
#include <arpa/inet.h>
#include <pthread.h>
#include <stdio.h>
static CFAbsoluteTime start;
static const void *hold(const void *i) { printf("P   context of %s retained\n", (const char *)i); return i; }
static void drop(const void *i) { printf("P   context of %s released\n", (const char *)i); }
static void changed(SCNetworkReachabilityRef t, SCNetworkReachabilityFlags f, void *info)
{
	printf("P   call for %s: flags %#x after %.2f s, main thread %d\n", (const char *)info, f, CFAbsoluteTimeGetCurrent() - start, pthread_main_np());
}
static void spin(double s) { CFRunLoopRunInMode(kCFRunLoopDefaultMode, s, false); }
static SCNetworkReachabilityRef address(const char *text, int v6)
{
	if (v6) { struct sockaddr_in6 a = { .sin6_len = sizeof a, .sin6_family = AF_INET6 }; inet_pton(AF_INET6, text, &a.sin6_addr); return SCNetworkReachabilityCreateWithAddress(NULL, (void *)&a); }
	struct sockaddr_in a = { .sin_len = sizeof a, .sin_family = AF_INET }; inet_pton(AF_INET, text, &a.sin_addr); return SCNetworkReachabilityCreateWithAddress(NULL, (void *)&a);
}
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0); start = CFAbsoluteTimeGetCurrent();
	dispatch_queue_t q = dispatch_queue_create("q", NULL);
	struct { const char *name; SCNetworkReachabilityRef t; } all[] = {
		{ "0.0.0.0", address("0.0.0.0", 0) }, { "::", address("::", 1) }, { "127.0.0.1", address("127.0.0.1", 0) }, { "8.8.8.8", address("8.8.8.8", 0) }, { "2001:db8::1", address("2001:db8::1", 1) },
		{ "apple.com", SCNetworkReachabilityCreateWithName(NULL, "apple.com") }, { "no-such-host.invalid", SCNetworkReachabilityCreateWithName(NULL, "no-such-host.invalid") } };
	for (int i = 0; i < 7; i++) {
		SCNetworkReachabilityFlags f = 0xdead; Boolean ok = SCNetworkReachabilityGetFlags(all[i].t, &f); printf("P flags of %s: %d %#x\n", all[i].name, ok, f);
		SCNetworkReachabilityContext c = { 0, (void *)all[i].name, hold, drop, NULL };
		printf("P queue without callback: %d", SCNetworkReachabilitySetDispatchQueue(all[i].t, q)); printf(", off %d\n", SCNetworkReachabilitySetDispatchQueue(all[i].t, NULL));
		printf("P callback %d\n", SCNetworkReachabilitySetCallback(all[i].t, changed, &c)); start = CFAbsoluteTimeGetCurrent();
		if (i % 2) printf("P run loop %d\n", SCNetworkReachabilityScheduleWithRunLoop(all[i].t, CFRunLoopGetMain(), kCFRunLoopDefaultMode));
		else printf("P queue %d\n", SCNetworkReachabilitySetDispatchQueue(all[i].t, q));
		spin(2);
		if (i % 2) printf("P run loop off %d, again %d\n", SCNetworkReachabilityUnscheduleFromRunLoop(all[i].t, CFRunLoopGetMain(), kCFRunLoopDefaultMode), SCNetworkReachabilityUnscheduleFromRunLoop(all[i].t, CFRunLoopGetMain(), kCFRunLoopDefaultMode));
		else { printf("P queue again %d, run loop too %d\n", SCNetworkReachabilitySetDispatchQueue(all[i].t, q), SCNetworkReachabilityScheduleWithRunLoop(all[i].t, CFRunLoopGetMain(), kCFRunLoopDefaultMode)); printf("P queue off %d, again %d\n", SCNetworkReachabilitySetDispatchQueue(all[i].t, NULL), SCNetworkReachabilitySetDispatchQueue(all[i].t, NULL)); }
	}
	/* Scheduled without a callback, which is set later. */
	SCNetworkReachabilityRef late = address("0.0.0.0", 0); SCNetworkReachabilityContext c = { 0, (void *)"late", NULL, NULL, NULL };
	printf("P late queue %d\n", SCNetworkReachabilitySetDispatchQueue(late, q)); spin(1); start = CFAbsoluteTimeGetCurrent(); printf("P late callback %d\n", SCNetworkReachabilitySetCallback(late, changed, &c)); spin(2);
	/* Scheduled a second time after the first call. */
	SCNetworkReachabilitySetDispatchQueue(late, NULL); start = CFAbsoluteTimeGetCurrent(); printf("P late queue again %d\n", SCNetworkReachabilitySetDispatchQueue(late, q)); spin(2);
	nw_path_monitor_t m = nw_path_monitor_create(); nw_path_monitor_set_queue(m, q); start = CFAbsoluteTimeGetCurrent();
	nw_path_monitor_set_update_handler(m, ^(nw_path_t p) { printf("P path status %d after %.2f s\n", nw_path_get_status(p), CFAbsoluteTimeGetCurrent() - start); }); nw_path_monitor_start(m); spin(2);
	printf("P done\n"); return 0;
}
