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
    CASE("control 1h 5m 3s", hms, 3903, 0, , {{N_,N_,N_,N_,1,5,3}});
    CASE("13 days 13h in w d h", W|D|H, 1170000, 2, , {{N_,N_,1,6,N_,N_,N_}}, {{N_,N_,1,7,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("1 year 11 months 20 days", Y|O|D, 61689600, 2, , {{1,11,N_,N_,N_,N_,N_}}, {{1,12,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 11mo 20d", Y|O|D, 62035200, 2, , {{1,11,N_,N_,N_,N_,N_}}, {{1,12,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("6d 23h 40m in w d h m", W|D|H|M, 603600, 2, , {{N_,N_,N_,6,23,N_,N_}}, {{N_,N_,N_,6,24,N_,N_}}, {{N_,N_,N_,7,N_,N_,N_}}, {{N_,N_,1,N_,N_,N_,N_}});
    CASE("1d 23h 40m", dhms, 171600, 2, , {{N_,N_,N_,1,23,N_,N_}}, {{N_,N_,N_,1,24,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("1d 1439m 40s in d m s", D|M|S, 172780, 2, , {{N_,N_,N_,1,N_,1439,N_}}, {{N_,N_,N_,1,N_,1440,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("23h 59m 40s", hms, 86380, 2, , {{N_,N_,N_,N_,23,59,N_}}, {{N_,N_,N_,N_,23,60,N_}}, {{N_,N_,N_,N_,24,N_,N_}});
    CASE("collapse 1h 5m 40s", hms, 3940, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}}, {{N_,N_,N_,N_,N_,66,N_}}, {{N_,N_,N_,N_,2,6,N_}}, {{N_,N_,N_,N_,1,6,N_}}, {{N_,N_,N_,N_,N_,6,N_}}, {{N_,N_,N_,N_,1,66,N_}});
    CASE("collapse 1m 3s", hms, 63, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,N_,N_,63}}, {{N_,N_,N_,N_,N_,1,N_}}, {{N_,N_,N_,N_,N_,1,3}});
    CASE("collapse 1h 40m", hms, 6000, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,N_,100,N_}}, {{N_,N_,N_,N_,2,N_,N_}}, {{N_,N_,N_,N_,1,N_,N_}});
    CASE("fractional 1h 30m", hms, 5400, 1, f.allowsFractionalUnits = YES, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("fractional 1h 30m in h", H, 5400, 0, f.allowsFractionalUnits = YES, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("fractional 1h 20m", hms, 4800, 1, f.allowsFractionalUnits = YES, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("fractional 1h 20m in h", H, 4800, 1, f.allowsFractionalUnits = YES, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("fractional 2.5s", hms, 2.5, 0, f.allowsFractionalUnits = YES, {{N_,N_,N_,N_,N_,N_,2}}, {{N_,N_,N_,N_,N_,N_,3}});
    for (int n = 0; n < 2; n++) { NSDateComponentsFormatter *f = make(n ? H : hms, 1); f.allowsFractionalUnits = YES; f.maximumUnitCount = !n;
        printf("== our 1.5h for 5400 s, units %s: %d\n", n ? "h" : "hms", (int)[[f stringFromTimeInterval:5400] isEqualToString:@"1.5h"]); }
    ref = [NSDate dateWithTimeIntervalSinceReferenceDate:181 * 86400.0]; // 1 July 2001
    CASE("1 year 6 months from July", Y|O, 47433600, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    printf("== done\n");
} return 0; }
