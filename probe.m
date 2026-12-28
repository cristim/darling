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
    CASE("3h 29m 59s", hms, 3*3600+29*60+59, 1, , HH(3), HH(4));
    CASE("3h 30m", hms, 3*3600+30*60, 1, , HH(3), HH(4));
    CASE("2h 30m (even)", hms, 2*3600+30*60, 1, , HH(2), HH(3));
    CASE("2h 30m 1s", hms, 2*3600+30*60+1, 1, , HH(2), HH(3));
    CASE("3h 40m", hms, 3*3600+40*60, 1, , HH(3), HH(4));
    CASE("1h 10m 30s", hms, 4230, 2, , HM(1,10), HM(1,11));
    CASE("1h 11m 30s", hms, 4290, 2, , HM(1,11), HM(1,12));
    CASE("1h 10m 40s", hms, 4240, 2, , HM(1,10), HM(1,11));
    CASE("1h 59m 40s carries", hms, 7180, 2, , HM(1,59), HH(2), HM(1,60), HM(2,0));
    CASE("59m 40s carries", hms, 3580, 1, , MM(59), MM(60), HH(1));
    CASE("23h 59m 40s carries", dhms, 86380, 2, , HM(23,59), HH(24), DD(1), HM(23,60));
    CASE("23h 40m carries", dhms, 23*3600+40*60, 1, , HH(23), HH(24), DD(1));
    CASE("1h 0m 50s zero in the middle", hms, 3650, 2, , HMS(1,0,50), HM(1,1), HH(1));
    CASE("1h 0m 20s zero in the middle", hms, 3620, 2, , HMS(1,0,20), HH(1), HM(1,1));
    CASE("1d 0h 5m 0s", dhms, 86700, 2, , {{N_,N_,N_,1,N_,5,N_}}, DD(1), DH(1,1));
    CASE("1d 0h 40m 0s", dhms, 86400+2400, 2, , {{N_,N_,N_,1,N_,40,N_}}, DD(1), DH(1,1));
    CASE("1d 0h 5m 40s", dhms, 86740, 2, , {{N_,N_,N_,1,N_,5,N_}}, {{N_,N_,N_,1,N_,6,N_}}, DD(1), DH(1,1));
    CASE("1d 2h 0m 50s", dhms, 86400+7250, 3, , {{N_,N_,N_,1,2,N_,50}}, {{N_,N_,N_,1,2,1,N_}}, DH(1,2));
    CASE("1d 0h 5m units d,m only", D|M, 86700+40, 1, , DD(1), DD(2));
    CASE("minus 3h 40m", hms, -(3*3600+40*60), 1, , HH(3), HH(4));
    CASE("minus 3h 40m, negative", hms, -(3*3600+40*60), 1, , {{N_,N_,N_,N_,-3,N_,N_}}, {{N_,N_,N_,N_,-4,N_,N_}});
    CASE("59.6s, no limit", hms, 59.6, 0, , SS(59), SS(60), MM(1));
    CASE("1m 0.6s, no limit", hms, 60.6, 0, , MM(1), MS(1,1));
    CASE("2m 30s in minutes", M, 150, 0, , MM(2), MM(3));
    CASE("2m 40s in minutes", M, 160, 0, , MM(2), MM(3));
    CASE("2m 40s in minutes", M, 160, 1, , MM(2), MM(3));
    CASE("1h 2m 40s in h, m", H|M, 3760, 2, , HM(1,2), HM(1,3));
    CASE("1h 2m 40s in h, m", H|M, 3760, 1, , HH(1), HH(2));
    CASE("13 days", all, 13*86400, 1, , {{N_,N_,1,N_,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("10 days", all, 10*86400, 1, , {{N_,N_,1,N_,N_,N_,N_}}, {{N_,N_,2,N_,N_,N_,N_}});
    CASE("1 month 14 days (February)", Y|O|D, 45*86400, 1, , {{N_,1,N_,N_,N_,N_,N_}}, {{N_,2,N_,N_,N_,N_,N_}});
    CASE("1 month 15 days (February)", Y|O|D, 46*86400, 1, , {{N_,1,N_,N_,N_,N_,N_}}, {{N_,2,N_,N_,N_,N_,N_}});
    CASE("1 month 13 days (February)", Y|O|D, 44*86400, 1, , {{N_,1,N_,N_,N_,N_,N_}}, {{N_,2,N_,N_,N_,N_,N_}});
    CASE("1 year 200 days", Y|O|D, (365+200)*86400, 1, , {{1,N_,N_,N_,N_,N_,N_}}, {{2,N_,N_,N_,N_,N_,N_}});
    CASE("11 months 20 days carries", Y|O|D, (365-11)*86400, 1, , {{N_,11,N_,N_,N_,N_,N_}}, {{N_,12,N_,N_,N_,N_,N_}}, {{1,N_,N_,N_,N_,N_,N_}});
    CASE("positional 1h 10m 40s", hms, 4240, 2, f.unitsStyle = 0, HM(1,10), HM(1,11), HMS(1,10,0), HMS(1,11,0));
    CASE("keep zeros 1h 0m 50s", hms, 3650, 2, f.zeroFormattingBehavior = 0, HM(1,0), HM(1,1), HMS(1,0,50), HMS(1,1,0), HMS(1,0,0));
    CASE("keep zeros 0h 5m 40s", hms, 340, 1, f.zeroFormattingBehavior = 0, HMS(0,5,0), HMS(0,6,0), HM(0,5), HM(0,6), MM(5), MM(6), HH(0));
    CASE("keep zeros 0h 5m 40s", hms, 340, 2, f.zeroFormattingBehavior = 0, HMS(0,5,0), HMS(0,6,0), HMS(0,5,40), HM(0,5), HM(0,6), MS(5,40));
    CASE("collapse 1h 5m 40s", hms, 3940, 1, f.collapsesLargestUnit = YES, HH(1), MM(65), MM(66));
    CASE("collapse 1h 5m 40s", hms, 3940, 2, f.collapsesLargestUnit = YES, HM(1,5), HM(1,6), MS(65,40), MM(66));
    CASE("collapse 59m 40s", hms, 3580, 1, f.collapsesLargestUnit = YES, MM(59), MM(60), HH(1));
    CASE("collapse 1h 50m", hms, 6600, 1, f.collapsesLargestUnit = YES, HH(1), HH(2), MM(110));
    printf("== done\n");
} return 0; }
