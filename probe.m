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
    CASE("1d 29m in d m", D|M, 88140, 1, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("1d 30m in d m", D|M, 88200, 1, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("1h 20s in h s", H|S, 3620, 1, , {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("1h 40s in h s", H|S, 3640, 1, , {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,2,N_,N_}});
    CASE("1d 40s in d s", D|S, 86440, 1, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("1w 11h in w h", W|H, 644400, 1, , {{N_,N_,1,N_,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("1w 13h in w h", W|H, 651600, 1, , {{N_,N_,1,N_,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("1w 40m in w m", W|M, 607200, 1, , {{N_,N_,1,N_,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("1mo 11h in mo h", O|H, 2718000, 1, , {{N_,1,N_,N_,N_,N_,N_}}, {{N_,2,N_,N_,N_,N_,N_}});
    CASE("1mo 13h in mo h", O|H, 2725200, 1, , {{N_,1,N_,N_,N_,N_,N_}}, {{N_,2,N_,N_,N_,N_,N_}});
    CASE("1y 14d in y d", Y|D, 32745600, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 20d in y d", Y|D, 33264000, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 100d in y d", Y|D, 40176000, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 182d in y d", Y|D, 47260800, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 183d in y d", Y|D, 47347200, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 2w in y w", Y|W, 32745600, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 3w in y w", Y|W, 33350400, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 20w in y w", Y|W, 43632000, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 27w in y w", Y|W, 47865600, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1y 13h in y h", Y|H, 31582800, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("1d 1439m 40s in d m s", D|M|S, 172780, 2, , {{N_,N_,N_,1,N_,N_,N_}}, {{N_,N_,N_,1,N_,1380,N_}}, {{N_,N_,N_,1,N_,0,N_}}, {{N_,N_,N_,1,N_,1439,N_}}, {{N_,N_,N_,2,N_,N_,N_}});
    CASE("2h 30m, keep zeros", hms, 9000, 1, f.zeroFormattingBehavior = 0, {{N_,N_,N_,N_,3,N_,N_}}, {{N_,N_,N_,N_,3,0,N_}});
    CASE("59m 40s, keep zeros", hms, 3580, 1, f.zeroFormattingBehavior = 0, {{N_,N_,N_,N_,1,N_,N_}}, {{N_,N_,N_,N_,1,0,N_}}, {{N_,N_,N_,N_,1,0,0}});
    { NSString *g[] = {@"0:06", @"6:00", @"0:06:00", @"6m", @"6", @"0:06m"}, *e[] = {@"1:00", @"1h", @"1:00:00", @"1", @"0:60", @"60:00"};
      for (int n = 0; n < 2; n++) { NSDateComponentsFormatter *f = make(hms, 0); f.maximumUnitCount = 1; NSString *r = [f stringFromTimeInterval:n ? 3580 : 340]; int hit = -1;
        for (int i = 0; i < 6; i++) if ([r isEqualToString:n ? e[i] : g[i]]) hit = i;
        printf("== positional, one unit, %s: guess %d %s (length %d)\n", n ? "59m 40s" : "5m 40s", hit, hit < 0 ? "" : (n ? e : g)[hit].UTF8String, (int)r.length); } }
    printf("== done\n");
} return 0; }
