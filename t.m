#import <AppKit/AppKit.h>
static NSTextStorage *st; static NSTextContainer *tc;
@interface LM : NSLayoutManager @end
@implementation LM
- (void)fillBackgroundRectArray:(const NSRect *)a count:(NSUInteger)n forCharacterRange:(NSRange)r color:(NSColor *)c {
  printf("    background %lu+%lu:",(unsigned long)r.location,(unsigned long)r.length); for (NSUInteger i=0;i<n;i++) printf(" [x %.2f w %.2f y %.2f h %.2f]",a[i].origin.x,a[i].size.width,a[i].origin.y,a[i].size.height); printf("\n"); }
- (void)drawUnderlineForGlyphRange:(NSRange)g underlineType:(NSUnderlineStyle)u baselineOffset:(CGFloat)b lineFragmentRect:(NSRect)l lineFragmentGlyphRange:(NSRange)lg containerOrigin:(NSPoint)o {
  printf("    draw underline %lu+%lu in line %lu+%lu\n",(unsigned long)g.location,(unsigned long)g.length,(unsigned long)lg.location,(unsigned long)lg.length); }
- (void)underlineGlyphRange:(NSRange)g underlineType:(NSUnderlineStyle)u lineFragmentRect:(NSRect)l lineFragmentGlyphRange:(NSRange)lg containerOrigin:(NSPoint)o {
  printf("    underline %lu+%lu in line %lu+%lu\n",(unsigned long)g.location,(unsigned long)g.length,(unsigned long)lg.location,(unsigned long)lg.length); [super underlineGlyphRange:g underlineType:u lineFragmentRect:l lineFragmentGlyphRange:lg containerOrigin:o]; }
- (void)drawStrikethroughForGlyphRange:(NSRange)g strikethroughType:(NSUnderlineStyle)u baselineOffset:(CGFloat)b lineFragmentRect:(NSRect)l lineFragmentGlyphRange:(NSRange)lg containerOrigin:(NSPoint)o {
  printf("    draw strike %lu+%lu in line %lu+%lu\n",(unsigned long)g.location,(unsigned long)g.length,(unsigned long)lg.location,(unsigned long)lg.length); }
- (void)strikethroughGlyphRange:(NSRange)g strikethroughType:(NSUnderlineStyle)u lineFragmentRect:(NSRect)l lineFragmentGlyphRange:(NSRange)lg containerOrigin:(NSPoint)o {
  printf("    strike %lu+%lu in line %lu+%lu\n",(unsigned long)g.location,(unsigned long)g.length,(unsigned long)lg.location,(unsigned long)lg.length); [super strikethroughGlyphRange:g strikethroughType:u lineFragmentRect:l lineFragmentGlyphRange:lg containerOrigin:o]; }
@end
static LM *lm;
static void lines(const char *name) { [lm glyphRangeForTextContainer:tc]; printf("%s\n",name);
  for (NSUInteger g=0; g<[lm numberOfGlyphs];) { NSRange r; NSRect f=[lm lineFragmentRectForGlyphAtIndex:g effectiveRange:&r], u=[lm lineFragmentUsedRectForGlyphAtIndex:g effectiveRange:NULL];
    printf("  line %lu+%lu x %.2f w %.2f y %.2f h %.2f used h %.2f starts",(unsigned long)r.location,(unsigned long)r.length,f.origin.x,f.size.width,f.origin.y,f.size.height,u.size.height);
    for (NSUInteger k=r.location;k<NSMaxRange(r);k++) printf(" %.2f",[lm locationForGlyphAtIndex:k].x); printf("\n"); g=NSMaxRange(r); } }
static void rects(NSRange r) __attribute__((unused)); static void rects(NSRange r) { NSUInteger n=0; NSRect *a=[lm rectArrayForGlyphRange:r withinSelectedGlyphRange:NSMakeRange(NSNotFound,0) inTextContainer:tc rectCount:&n];
  printf("  rects %lu+%lu:",(unsigned long)r.location,(unsigned long)r.length); for (NSUInteger i=0;i<n;i++) printf(" [x %.2f w %.2f y %.2f h %.2f]",a[i].origin.x,a[i].size.width,a[i].origin.y,a[i].size.height); printf("\n"); }
static void draw(void) { NSRange all=NSMakeRange(0,[lm numberOfGlyphs]); printf("  drawing\n"); [lm drawBackgroundForGlyphRange:all atPoint:NSZeroPoint]; [lm drawGlyphsForGlyphRange:all atPoint:NSZeroPoint]; }
int main(void) { @autoreleasepool {
  [NSApplication sharedApplication]; NSFont *f=[NSFont fontWithName:@"Helvetica" size:20];
  NSBitmapImageRep *rep=[[NSBitmapImageRep alloc] initWithBitmapDataPlanes:NULL pixelsWide:200 pixelsHigh:200 bitsPerSample:8 samplesPerPixel:4 hasAlpha:YES isPlanar:NO colorSpaceName:NSCalibratedRGBColorSpace bytesPerRow:0 bitsPerPixel:0];
  [NSGraphicsContext setCurrentContext:[NSGraphicsContext graphicsContextWithBitmapImageRep:rep]];
  st=[[NSTextStorage alloc] init]; lm=[[LM alloc] init]; [st addLayoutManager:lm];
  tc=[[NSTextContainer alloc] initWithContainerSize:NSMakeSize(100,10000)]; [lm addTextContainer:tc];
#define SET(s) [st setAttributedString:[[NSAttributedString alloc] initWithString:s attributes:@{NSFontAttributeName:f,NSParagraphStyleAttributeName:ps}]]
#define R(a,b) rects(NSMakeRange(a,b))
  NSMutableParagraphStyle *ps=[[NSMutableParagraphStyle alloc] init];

  struct { NSString *text; NSRange under, color; } c[]={
    {@"WW WW",{0,3},{0,0}},{@"WW WW",{2,3},{0,0}},{@"WW WW",{2,1},{0,0}},{@"WW WW",{0,5},{2,1}},{@"WW WW",{0,5},{0,2}},{@"WW WW",{0,5},{0,3}},
    {@"WW  \nW",{0,5},{3,1}},{@"WW  \nW",{0,3},{0,0}},{@"  WW",{0,4},{0,1}},{@"  WW",{1,3},{0,0}},{@"WWW WWW",{0,7},{3,1}},{@"WWW WWW",{0,4},{0,0}},{@"W\tW",{0,2},{0,0}},{@"W\tW",{0,3},{1,1}},{@"W\tW",{1,2},{0,0}}};
  for (int kind=0; kind<2; kind++) for (size_t t=0; t<sizeof(c)/sizeof(c[0]); t++) { SET(c[t].text);
    [st addAttribute:kind?NSStrikethroughStyleAttributeName:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleSingle) range:c[t].under]; if (c[t].color.length) [st addAttribute:NSForegroundColorAttributeName value:[NSColor redColor] range:c[t].color];
    printf("CASE %lu KIND %d under %lu+%lu color %lu+%lu\n",(unsigned long)t,kind,(unsigned long)c[t].under.location,(unsigned long)c[t].under.length,(unsigned long)c[t].color.location,(unsigned long)c[t].color.length); lines("own text"); draw(); }
} return 0; }
