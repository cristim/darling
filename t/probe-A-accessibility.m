#import <Accessibility/Accessibility.h>
#import <Foundation/Foundation.h>
#include <stdio.h>
#define T "A"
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

static const char *Attr(NSAttributedString *s)
{
    return Str([s string]);
}

static void value(const char *q, const char *who, AXDataPointValue *v)
{
    if (v == nil)
        printf("A: %s %s = nil\n", q, who);
    else
        printf("A: %s %s = number %g category %s\n", q, who, [v number], Str([v category]));
}

static void point(const char *q, AXDataPoint *p)
{
    value(q, "xValue", [p xValue]);
    value(q, "yValue", [p yValue]);
    printf("A: %s additionalValues nil/count = %d/%lu\n", q, [p additionalValues] == nil,
        (unsigned long)[[p additionalValues] count]);
    printf("A: %s label / attributedLabel = %s / %s\n", q, Str([p label]), Attr([p attributedLabel]));
}

static void seriesInfo(const char *q, AXDataSeriesDescriptor *s)
{
    printf("A: %s name / attributedName = %s / %s\n", q, Str([s name]), Attr([s attributedName]));
    printf("A: %s isContinuous, dataPoints count = %d %lu\n", q, [s isContinuous],
        (unsigned long)[[s dataPoints] count]);
}

static void numericInfo(const char *q, AXNumericDataAxisDescriptor *a)
{
    printf("A: %s title / attributedTitle = %s / %s\n", q, Str([a title]), Attr([a attributedTitle]));
    printf("A: %s bounds, scaleType, gridlines = %g %g %ld %s\n", q, [a lowerBound], [a upperBound],
        (long)[a scaleType], Str([a gridlinePositions]));
    printf("A: %s provider(3) = %s\n", q,
        [a valueDescriptionProvider] ? Str([a valueDescriptionProvider](3)) : "no provider");
}

static void categoryInfo(const char *q, AXCategoricalDataAxisDescriptor *a)
{
    printf("A: %s title / attributedTitle = %s / %s\n", q, Str([a title]), Attr([a attributedTitle]));
    printf("A: %s categoryOrder = %s\n", q, Str([a categoryOrder]));
}

static void chartInfo(const char *q, AXChartDescriptor *c)
{
    CGRect f = [c contentFrame];
    printf("A: %s title / attributedTitle = %s / %s\n", q, Str([c title]), Attr([c attributedTitle]));
    printf("A: %s summary, direction, frame = %s %ld %g,%g,%g,%g\n", q, Str([c summary]), (long)[c contentDirection],
        (double)f.origin.x, (double)f.origin.y, (double)f.size.width, (double)f.size.height);
    printf("A: %s series count, xAxis title, yAxis title, additionalAxes count = %lu %s %s %ld\n", q,
        (unsigned long)[[c series] count], Str([[c xAxis] title]), Str([[c yAxis] title]),
        [c additionalAxes] ? (long)[[c additionalAxes] count] : -1L);
}

static NSAttributedString *styled(NSString *s)
{
    return [[[NSAttributedString alloc] initWithString:s] autorelease];
}

int main(void)
{
    setvbuf(stdout, NULL, _IONBF, 0);
    NSAutoreleasePool *pool = [[NSAutoreleasePool alloc] init];

    STEP("point", {
        AXDataPointValue *x = [AXDataPointValue valueWithCategory:@"AB"];
        AXDataPoint *p = [[[AXDataPoint alloc] initWithX:x y:[AXDataPointValue valueWithNumber:4.5]] autorelease];
        point("point(x,y)", p);
        printf("A: point(x,y) xValue is the argument = %d\n", [p xValue] == x);
        [x setCategory:@"O"];
        value("after argument change,", "xValue", [p xValue]);
        [p setLabel:@"plain"];
        printf("A: after setLabel label / attributedLabel = %s / %s\n", Str([p label]), Attr([p attributedLabel]));
        [p setAttributedLabel:styled(@"styled")];
        printf("A: after setAttributedLabel label / attributedLabel = %s / %s\n", Str([p label]),
            Attr([p attributedLabel]));
        [p setLabel:@"again"];
        printf("A: after second setLabel label / attributedLabel = %s / %s\n", Str([p label]),
            Attr([p attributedLabel]));
        AXDataPoint *c = [[p copy] autorelease];
        printf("A: point copy is same pointer = %d, same xValue pointer = %d\n", c == p, [c xValue] == [p xValue]);
        point("point original", p);
        point("point copy", c);
    });

    STEP("series", {
        AXDataPoint *p = [[[AXDataPoint alloc] initWithX:[AXDataPointValue valueWithNumber:1] y:nil] autorelease];
        AXDataSeriesDescriptor *s = [[[AXDataSeriesDescriptor alloc] initWithName:@"cars" isContinuous:YES
            dataPoints:[NSArray arrayWithObject:p]] autorelease];
        seriesInfo("series initWithName", s);
        [s setAttributedName:styled(@"bikes")];
        seriesInfo("series after setAttributedName", s);
        [s setName:@"vans"];
        seriesInfo("series after setName", s);
        AXDataSeriesDescriptor *c = [[s copy] autorelease];
        printf("A: series copy is same pointer = %d, same first point = %d\n", c == s,
            [[c dataPoints] firstObject] == [[s dataPoints] firstObject]);
        seriesInfo("series original", s);
        seriesInfo("series copy", c);
        [c setName:@"trucks"];
        seriesInfo("series original after copy setName", s);
    });

    STEP("numeric axis", {
        AXNumericDataAxisDescriptor *a = [[[AXNumericDataAxisDescriptor alloc] initWithTitle:@"speed" lowerBound:1
            upperBound:10 gridlinePositions:[NSArray arrayWithObject:[NSNumber numberWithInt:5]]
            valueDescriptionProvider:^NSString *(double v) { return [NSString stringWithFormat:@"%.0f km/h", v]; }]
            autorelease];
        numericInfo("numeric fresh", a);
        [a setAttributedTitle:styled(@"styled")];
        numericInfo("numeric after setAttributedTitle", a);
        [a setTitle:@"plain"];
        numericInfo("numeric after setTitle", a);
        [a setScaleType:AXScaleTypeLog10];
        AXNumericDataAxisDescriptor *c = [[a copy] autorelease];
        printf("A: numeric copy is same pointer = %d\n", c == a);
        numericInfo("numeric original", a);
        numericInfo("numeric copy", c);
    });

    STEP("categorical axis", {
        NSMutableArray *order = [NSMutableArray arrayWithObjects:@"AB", @"A", nil];
        AXCategoricalDataAxisDescriptor *a = [[[AXCategoricalDataAxisDescriptor alloc] initWithTitle:@"type"
            categoryOrder:order] autorelease];
        [order removeAllObjects];
        categoryInfo("categorical, caller array emptied,", a);
        [a setCategoryOrder:[NSArray arrayWithObjects:@"B", @"C", nil]];
        [a setAttributedTitle:styled(@"styled")];
        categoryInfo("categorical after setAttributedTitle", a);
        [a setTitle:@"plain"];
        categoryInfo("categorical after setTitle", a);
        AXCategoricalDataAxisDescriptor *c = [[a copy] autorelease];
        printf("A: categorical copy is same pointer = %d\n", c == a);
        categoryInfo("categorical original", a);
        categoryInfo("categorical copy", c);
    });

    STEP("chart", {
        AXCategoricalDataAxisDescriptor *x = [[[AXCategoricalDataAxisDescriptor alloc] initWithTitle:@"xt"
            categoryOrder:[NSArray arrayWithObject:@"AB"]] autorelease];
        AXNumericDataAxisDescriptor *y = [[[AXNumericDataAxisDescriptor alloc] initWithTitle:@"yt" lowerBound:0
            upperBound:1 gridlinePositions:nil valueDescriptionProvider:^NSString *(double v) { return @""; }]
            autorelease];
        AXDataSeriesDescriptor *s = [[[AXDataSeriesDescriptor alloc] initWithName:@"s" isContinuous:NO
            dataPoints:[NSArray array]] autorelease];
        AXChartDescriptor *chart = [[[AXChartDescriptor alloc] initWithTitle:@"first" summary:@"sum"
            xAxisDescriptor:x yAxisDescriptor:y additionalAxes:[NSArray arrayWithObject:y]
            series:[NSArray arrayWithObject:s]] autorelease];
        chartInfo("chart initWithTitle", chart);
        [chart setAttributedTitle:styled(@"styled")];
        chartInfo("chart after setAttributedTitle", chart);
        [chart setTitle:@"plain"];
        chartInfo("chart after setTitle", chart);
        [chart setContentDirection:AXChartContentDirectionRadialClockwise];
        [chart setContentFrame:CGRectMake(1, 2, 3, 4)];
        AXChartDescriptor *c = [[chart copy] autorelease];
        printf("A: chart copy is same pointer = %d; same xAxis, yAxis, first series = %d %d %d\n", c == chart,
            [c xAxis] == [chart xAxis], [c yAxis] == [chart yAxis],
            [[c series] firstObject] == [[chart series] firstObject]);
        chartInfo("chart original", chart);
        chartInfo("chart copy", c);
    });
    [pool drain];
    return 0;
}
