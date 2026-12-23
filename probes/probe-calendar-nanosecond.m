// What -[NSCalendar components:fromDate:toDate:options:] returns for nanosecond edge cases.
// Public API only. Each case runs in its own process with a time limit.
#import <Foundation/Foundation.h>
#include <math.h>
#include <stdio.h>
#include <sys/wait.h>
#include <unistd.h>

struct probe { const char *name; NSCalendarUnit units; double from, to; };

static void field(const char *name, NSInteger v)
{
	if (v == NSDateComponentUndefined) printf(" %s=undefined", name);
	else printf(" %s=%lld", name, (long long) v);
}

static void run(const struct probe *p)
{
	@autoreleasepool {
		NSCalendar *cal = [[NSCalendar alloc] initWithCalendarIdentifier: NSCalendarIdentifierGregorian];
		cal.timeZone = [NSTimeZone timeZoneForSecondsFromGMT: 0];
		@try {
			NSDateComponents *c = [cal components: p->units
				fromDate: [NSDate dateWithTimeIntervalSinceReferenceDate: p->from]
				toDate: [NSDate dateWithTimeIntervalSinceReferenceDate: p->to] options: 0];
			if (!c) { printf("%s nil\n", p->name); return; }
			printf("%s", p->name);
			field("era", c.era); field("day", c.day); field("weekday", c.weekday);
			field("second", c.second); field("nanosecond", c.nanosecond);
			printf("\n");
		} @catch (NSException *e) {
			printf("%s exception %s\n", p->name, e.name.UTF8String);
		}
	}
}

int main(void)
{
	const NSCalendarUnit ns = NSCalendarUnitNanosecond, s = NSCalendarUnitSecond;
	const double t = 800000000.25;
	const struct probe probes[] = {
		// counts that may not fit
		{ "ns 9.2e9s", ns, 0, 9.2e9 }, { "ns 1e10s", ns, 0, 1e10 }, { "ns -1e10s", ns, 0, -1e10 },
		{ "second+ns 3e9s", s | ns, 0, 3e9 }, { "second 3e9s", s, 0, 3e9 },
		{ "era+ns 3e9s", NSCalendarUnitEra | ns, 0, 3e9 },
		{ "weekday+ns 3e9s", NSCalendarUnitWeekday | ns, 0, 3e9 },
		// past 2^31 ns, which matters for a 32-bit NSInteger
		{ "ns 30days", ns, t, t + 30 * 86400.0 }, { "day+ns 30days+3600.5s", NSCalendarUnitDay | ns, t, t + 30 * 86400.0 + 3600.5 },
		{ "ns 3s", ns, t, t + 3 },
		// non-finite dates
		{ "ns nan", ns, 0, NAN }, { "second+ns nan", s | ns, 0, NAN }, { "second nan", s, 0, NAN },
		{ "ns inf", ns, 0, INFINITY }, { "second+ns inf", s | ns, 0, INFINITY }, { "second inf", s, 0, INFINITY },
		// short of a second by less than a millisecond
		{ "second+ns 1-2^-11", s | ns, 0x1p-11, 1 }, { "second 1-2^-11", s, 0x1p-11, 1 },
		{ "second+ns -(1-2^-11)", s | ns, 1, 0x1p-11 },
		{ "second+ns 1-2^-40", s | ns, 0, 1 - 0x1p-40 }, { "ns 1-2^-40", ns, 0, 1 - 0x1p-40 },
		{ "second+ns 1.5us", s | ns, t, t + 0.0000015 },
	};
	const int n = sizeof(probes) / sizeof(probes[0]);
	printf("sizeof(NSInteger)=%zu\n", sizeof(NSInteger));
	for (int i = 0; i < n; i++) {
		fflush(stdout);
		pid_t pid = fork();
		if (pid == 0) {
			alarm(30);
			run(&probes[i]);
			fflush(stdout);
			_exit(0);
		}
		int status = 0;
		if (pid < 0 || waitpid(pid, &status, 0) != pid) { printf("INVALID: fork or wait failed\n"); return 1; }
		if (!WIFEXITED(status) || WEXITSTATUS(status))
			printf("%s died, wait status %d\n", probes[i].name, status);
	}
	printf("DONE %d cases\n", n);
	return 0;
}
