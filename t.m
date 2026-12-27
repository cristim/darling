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
  NSArray *texts=@[@"WW  ",@"WW \n",@"WW\t",@"WW\t\nW",@"WWW  WWW",@"  WW",@"\nWW",@"W W",@"WW\u00A0\nW",@"WW\u2003\nW",@"WW\u2028W",@"WWWWWW",@"WW W  \n",@"   \nW",@"\u05D0\u05D1 \n\u05D2"];
  for (int kind=0; kind<3; kind++) for (NSUInteger t=0; t<[texts count]; t++) { NSString *x=[texts objectAtIndex:t]; SET(x); NSRange all=NSMakeRange(0,[x length]);
    if (kind==0) [st addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleSingle) range:all];
    if (kind==1) [st addAttribute:NSStrikethroughStyleAttributeName value:@(NSUnderlineStyleSingle) range:all];
    if (kind==2) [st addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleSingle|NSUnderlineByWord) range:all];
    printf("TEXT %lu KIND %d\n",(unsigned long)t,kind); lines("own text"); draw(); }
} return 0; }
