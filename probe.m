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
    static const NSUInteger u[7] = {Y, O, W, D, H, M, S}; NSUInteger units = 0; NSDateComponents *k = [NSDateComponents new];
    for (int i = 0; i < 7; i++) if (c.v[i] != -9999) { units |= u[i]; [k setValue:c.v[i] forComponent:u[i]]; }
    NSDateComponentsFormatter *f = make(units, style); f.zeroFormattingBehavior = zeros; return [f stringFromDateComponents:k];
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
    CASE("1h 0m 50s", hms, 3650, 1, , {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("1d 0h 40m", dhms, 88800, 1, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("1d 0h 40m in d m", D|M, 88800, 1, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("1d 800m in d m", D|M, 134400, 1, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("1h 1900s in h s", H|S, 5500, 1, , {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("1h 29m 40s", hms, 5380, 1, , {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("1d 11h 40m", dhms, 128400, 1, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("1d 12h", dhms, 129600, 1, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("59m 40s in m s", M|S, 3580, 1, , {{N_,N_,N_,N_,N_,59,N_}}, {{N_,N_,N_,N_,N_,60,N_}});
    CASE("23h 40m in h m", H|M, 85200, 1, , {{N_,N_,N_,N_,23,N_,N_}}, {{N_,N_,N_,N_,24,N_,N_}});
    CASE("10 days in w d", W|D, 864000, 1, , {{N_,N_,1,N_,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("11 days in w d", W|D, 950400, 1, , {{N_,N_,1,N_,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("10 days 13h in w d h", W|D|H, 910800, 1, , {{N_,N_,1,N_,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("10 days 13h in w d h", W|D|H, 910800, 2, , {{N_,N_,1,3,N_,N_,N_}}, {{N_,N_,1,4,N_,N_,N_}});
    CASE("6 days 13h in w d h", W|D|H, 565200, 1, , {{N_,N_,N_,6,N_,N_,N_}}, {{N_,N_,N_,7,N_,N_,N_}}, {{N_,N_,1,N_,N_,N_,N_}});
    CASE("13 days 13h in w d h", W|D|H, 1170000, 2, , {{N_,N_,1,6,N_,N_,N_}}, {{N_,N_,1,7,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("27 days 13h in mo w d h", O|W|D|H, 2379600, 1, , {{N_,N_,3,N_,N_,N_,N_}}, {{N_,N_,4,N_,N_,N_,N_}}, {{N_,1,N_,N_,N_,N_,N_}});
    CASE("3 months 14 days (April)", O|D, 8985600, 1, , {{N_,3,N_,N_,N_,N_,N_}}, {{N_,4,N_,N_,N_,N_,N_}});
    CASE("3 months 15 days (April)", O|D, 9072000, 1, , {{N_,3,N_,N_,N_,N_,N_}}, {{N_,4,N_,N_,N_,N_,N_}});
    CASE("3 months 16 days (April)", O|D, 9158400, 1, , {{N_,3,N_,N_,N_,N_,N_}}, {{N_,4,N_,N_,N_,N_,N_}});
    CASE("2 months 15 days (March)", O|D, 6393600, 1, , {{N_,2,N_,N_,N_,N_,N_}}, {{N_,3,N_,N_,N_,N_,N_}});
    CASE("2 months 16 days (March)", O|D, 6480000, 1, , {{N_,2,N_,N_,N_,N_,N_}}, {{N_,3,N_,N_,N_,N_,N_}});
    CASE("1 month 2 weeks 1 day", O|W|D, 3974400, 1, , {{N_,1,N_,N_,N_,N_,N_}}, {{N_,2,N_,N_,N_,N_,N_}});
    CASE("1 month 3 weeks", O|W|D, 4492800, 1, , {{N_,1,N_,N_,N_,N_,N_}}, {{N_,2,N_,N_,N_,N_,N_}});
    CASE("1 year 6 months", Y|O, 47174400, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1 year 7 months", Y|O, 49852800, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1 year 8 months", Y|O, 52531200, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1 year 11 months", Y|O, 60393600, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1 year 200 days in y d", Y|D, 48816000, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("11 months 20 days in y mo d", Y|O|D, 30585600, 2, , {{N_,11,N_,20,N_,N_,N_}}, {{N_,11,N_,N_,N_,N_,N_}}, {{N_,12,N_,N_,N_,N_,N_}});
    CASE("1 year 11 months 20 days", Y|O|D, 62121600, 2, , {{1,11,N_,N_,N_,N_,N_}}, {{1,12,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("collapse 1h 5m 40s", hms, 3940, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,N_,60,N_}}, {{N_,N_,N_,N_,N_,65,40}}, {{N_,N_,N_,N_,N_,N_,3940}}, {{N_,N_,N_,N_,N_,N_,3600}}, {{N_,N_,N_,N_,1,6,N_}}, {{N_,N_,N_,N_,1,5,40}}, {{N_,N_,N_,N_,2,N_,N_}}, {{N_,N_,N_,N_,N_,65,N_}}, {{N_,N_,N_,N_,N_,66,N_}});
    CASE("collapse 1h 5m 20s", hms, 3920, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,N_,60,N_}}, {{N_,N_,N_,N_,N_,65,20}}, {{N_,N_,N_,N_,N_,N_,3920}}, {{N_,N_,N_,N_,N_,N_,3600}}, {{N_,N_,N_,N_,N_,65,N_}}, {{N_,N_,N_,N_,1,N_,N_}});
    CASE("collapse 1h 5m", hms, 3900, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,N_,65,N_}}, {{N_,N_,N_,N_,N_,60,N_}}, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,N_,N_,3900}});
    CASE("collapse 1h 5m in h m", H|M, 3900, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,N_,65,N_}}, {{N_,N_,N_,N_,N_,60,N_}}, {{N_,N_,N_,N_,1,N_,N_}});
    CASE("collapse 1d 1h 5m 40s", dhms, 90340, 2, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,25,6,N_}}, {{N_,N_,N_,N_,25,5,N_}}, {{N_,N_,N_,N_,25,N_,N_}}, {{N_,N_,N_,1,1,N_,N_}}, {{N_,N_,N_,N_,25,5,40}});
    CASE("collapse 1d 1h 5m 40s", dhms, 90340, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,25,N_,N_}}, {{N_,N_,N_,N_,24,N_,N_}}, {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,N_,N_,1505,N_}}, {{N_,N_,N_,N_,N_,1506,N_}}, {{N_,N_,N_,N_,25,5,40}});
    CASE("collapse 1h exactly", hms, 3600, 0, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,N_,60,N_}}, {{N_,N_,N_,N_,N_,N_,3600}});
    CASE("collapse 1h exactly", hms, 3600, 1, f.collapsesLargestUnit = YES, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,N_,60,N_}}, {{N_,N_,N_,N_,N_,N_,3600}});
    CASE("fractional 1h 40m 30s", hms, 6030, 2, f.allowsFractionalUnits = YES, {{N_,N_,N_,N_,1,40,N_}}, {{N_,N_,N_,N_,1,41,N_}});
    printf("== done\n");
} return 0; }
