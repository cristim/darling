// How NSDateComponentsFormatter drops units with maximumUnitCount. Each result is compared with the
// formatter's own text for a candidate duration; only the matching candidate (our numbers) is printed.
#import <Foundation/Foundation.h>
enum { Y = NSCalendarUnitYear, O = NSCalendarUnitMonth, W = NSCalendarUnitWeekOfMonth, D = NSCalendarUnitDay,
       H = NSCalendarUnitHour, M = NSCalendarUnitMinute, S = NSCalendarUnitSecond };
static NSCalendar *cal; static NSDate *ref;
static NSDateComponentsFormatter *make(NSUInteger units, NSInteger style) {
    NSDateComponentsFormatter *f = [NSDateComponentsFormatter new];
    f.calendar = cal; f.referenceDate = ref; f.unitsStyle = style; f.allowedUnits = units; return f;
}
typedef struct { int v[7]; } C; // y mo w d h m s
static NSString *text(C c, NSInteger style, NSUInteger zeros) {
    static const NSUInteger u[7] = {Y, O, W, D, H, M, S}; NSMutableArray *parts = [NSMutableArray array];
    for (int i = 0; i < 7; i++) if (c.v[i] != -9999) { NSDateComponents *k = [NSDateComponents new]; [k setValue:c.v[i] forComponent:u[i]];
        NSString *t = [make(u[i], style) stringFromDateComponents:k]; if (t) [parts addObject:t]; }
    return [parts componentsJoinedByString:@" "];
}
#define N_ -9999
#define CASE(name, units, secs, max, setup, ...) do { NSDateComponentsFormatter *f = make(units, 1); f.maximumUnitCount = max; setup; \
    NSString *r = [f stringFromTimeInterval:secs]; C cs[] = {__VA_ARGS__}; int hit = -1; \
    for (int i = 0; i < (int)(sizeof cs / sizeof *cs) && hit < 0; i++) if ([r isEqualToString:text(cs[i], f.unitsStyle, f.zeroFormattingBehavior)]) hit = i; \
    printf("== %-34s max %d -> candidate %d of %d (nil %d)", name, (int)max, hit, (int)(sizeof cs / sizeof *cs), r == nil); \
    if (hit >= 0) { printf(":"); for (int i = 0; i < 7; i++) if (cs[hit].v[i] != N_) printf(" %d%s", cs[hit].v[i], (const char *[]){"y","mo","w","d","h","m","s"}[i]); } printf("\n"); } while (0)
#define HM(h, m) {{N_, N_, N_, N_, h, m, N_}}
#define HH(h) {{N_, N_, N_, N_, h, N_, N_}}
#define DH(d, h) {{N_, N_, N_, d, h, N_, N_}}
#define DD(d) {{N_, N_, N_, d, N_, N_, N_}}
#define MS(m, s) {{N_, N_, N_, N_, N_, m, s}}
#define MM(m) {{N_, N_, N_, N_, N_, m, N_}}
#define SS(s) {{N_, N_, N_, N_, N_, N_, s}}
#define HMS(h, m, s) {{N_, N_, N_, N_, h, m, s}}
int main(void) { @autoreleasepool {
    cal = [[NSCalendar alloc] initWithCalendarIdentifier:NSCalendarIdentifierGregorian];
    cal.timeZone = [NSTimeZone timeZoneForSecondsFromGMT:0]; cal.locale = [NSLocale localeWithLocaleIdentifier:@"en_US"];
    ref = [NSDate dateWithTimeIntervalSinceReferenceDate:0]; // 1 January 2001
    NSUInteger hms = H|M|S, dhms = D|H|M|S, all = Y|O|W|D|H|M|S;
    { NSString *g[] = {@"2:00", @"2", @"2h", @"2:00:00", @"1:60"}; NSDateComponentsFormatter *f = make(hms, 0); f.maximumUnitCount = 2;  NSString *r = [f stringFromTimeInterval:7180]; int hit = -1; for (int i = 0; i < 5; i++) if ([r isEqualToString:g[i]]) hit = i; printf("== 1h 59m 40s, two units, positional: guess %d %s (length %d)\n", hit, hit < 0 ? "" : g[hit].UTF8String, (int)r.length); }
    { NSString *g[] = {@"2h", @"2h 0m", @"2h 0m 0s"}; NSDateComponentsFormatter *f = make(hms, 1); f.maximumUnitCount = 2; f.zeroFormattingBehavior = 0; NSString *r = [f stringFromTimeInterval:7180]; int hit = -1; for (int i = 0; i < 3; i++) if ([r isEqualToString:g[i]]) hit = i; printf("== 1h 59m 40s, two units, keep zeros: guess %d %s (length %d)\n", hit, hit < 0 ? "" : g[hit].UTF8String, (int)r.length); }
    { NSString *g[] = {@"0:05", @"5", @"5s", @"0:00:05"}; NSDateComponentsFormatter *f = make(hms, 0); f.maximumUnitCount = 1;  NSString *r = [f stringFromTimeInterval:5]; int hit = -1; for (int i = 0; i < 4; i++) if ([r isEqualToString:g[i]]) hit = i; printf("== 5s, one unit, positional: guess %d %s (length %d)\n", hit, hit < 0 ? "" : g[hit].UTF8String, (int)r.length); }
    { NSString *g[] = {@"5:00", @"5", @"0:05"}; NSDateComponentsFormatter *f = make(hms, 0); f.maximumUnitCount = 1;  NSString *r = [f stringFromTimeInterval:300]; int hit = -1; for (int i = 0; i < 3; i++) if ([r isEqualToString:g[i]]) hit = i; printf("== 5m, one unit, positional: guess %d %s (length %d)\n", hit, hit < 0 ? "" : g[hit].UTF8String, (int)r.length); }
    { NSString *g[] = {@"1d", @"1d 0h", @"1d 0h 0m"}; NSDateComponentsFormatter *f = make(dhms, 1); f.maximumUnitCount = 2; f.zeroFormattingBehavior = 0; NSString *r = [f stringFromTimeInterval:86380]; int hit = -1; for (int i = 0; i < 3; i++) if ([r isEqualToString:g[i]]) hit = i; printf("== 23h 59m 40s, two units, keep zeros: guess %d %s (length %d)\n", hit, hit < 0 ? "" : g[hit].UTF8String, (int)r.length); }
    { NSString *g[] = {@"4", @"04", @"4h"}; NSDateComponentsFormatter *f = make(hms, 0); f.maximumUnitCount = 1; f.zeroFormattingBehavior = 65536; NSString *r = [f stringFromTimeInterval:13220]; int hit = -1; for (int i = 0; i < 3; i++) if ([r isEqualToString:g[i]]) hit = i; printf("== 3h 40m 20s, one unit, positional, pad: guess %d %s (length %d)\n", hit, hit < 0 ? "" : g[hit].UTF8String, (int)r.length); }
    { NSString *g[] = {@"1d", @"1", @"1d 2h"}; NSDateComponentsFormatter *f = make(dhms, 0); f.maximumUnitCount = 1;  NSString *r = [f stringFromTimeInterval:92400]; int hit = -1; for (int i = 0; i < 3; i++) if ([r isEqualToString:g[i]]) hit = i; printf("== 1d 1h 40m, one unit, positional: guess %d %s (length %d)\n", hit, hit < 0 ? "" : g[hit].UTF8String, (int)r.length); }
    { NSString *g[] = {@"-6", @"6", @"-0:06"}; NSDateComponentsFormatter *f = make(hms, 0); f.maximumUnitCount = 1;  NSString *r = [f stringFromTimeInterval:-340]; int hit = -1; for (int i = 0; i < 3; i++) if ([r isEqualToString:g[i]]) hit = i; printf("== minus 5m 40s, one unit, positional: guess %d %s (length %d)\n", hit, hit < 0 ? "" : g[hit].UTF8String, (int)r.length); }
    printf("== done\n");
} return 0; }
