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
@end
static LM *lm;
static void lines(const char *name) { [lm glyphRangeForTextContainer:tc]; printf("%s\n",name);
  for (NSUInteger g=0; g<[lm numberOfGlyphs];) { NSRange r; NSRect f=[lm lineFragmentRectForGlyphAtIndex:g effectiveRange:&r], u=[lm lineFragmentUsedRectForGlyphAtIndex:g effectiveRange:NULL];
    printf("  line %lu+%lu x %.2f w %.2f y %.2f h %.2f used h %.2f starts",(unsigned long)r.location,(unsigned long)r.length,f.origin.x,f.size.width,f.origin.y,f.size.height,u.size.height);
    for (NSUInteger k=r.location;k<NSMaxRange(r);k++) printf(" %.2f",[lm locationForGlyphAtIndex:k].x); printf("\n"); g=NSMaxRange(r); } }
static void rects(NSRange r) { NSUInteger n=0; NSRect *a=[lm rectArrayForGlyphRange:r withinSelectedGlyphRange:NSMakeRange(NSNotFound,0) inTextContainer:tc rectCount:&n];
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
  for (int dir=0; dir<2; dir++) for (int al=0; al<2; al++) { NSMutableParagraphStyle *ps=[[NSMutableParagraphStyle alloc] init]; [ps setLineSpacing:4]; [ps setBaseWritingDirection:dir?NSWritingDirectionRightToLeft:NSWritingDirectionLeftToRight]; [ps setAlignment:al?NSTextAlignmentCenter:NSTextAlignmentLeft];
    printf("DIRECTION %d ALIGNMENT %d\n",dir,al);
    SET(@"WW \u05D0\u05D1\u05D2 \u05D3\u05D4\u05D5\u05D6\u05D7"); lines("latin, two hebrew words"); R(0,12); R(3,9); R(4,4); R(3,4); R(3,3); R(7,5); R(6,3); R(0,8);
    SET(@"\u05D0\u05D1\u05D2 WW WW \u05D3\u05D4"); lines("hebrew, two latin words"); R(0,12); R(4,8); R(4,5); R(4,3); R(4,2); R(0,8);
    SET(@"WW \u05D0\u05D1\nWW"); lines("latin, hebrew, newline"); R(0,8); R(3,3); R(3,2); R(4,3); R(5,2); R(0,6);
    SET(@"\u05D0\u05D1 WW\n\u05D2\u05D3"); lines("hebrew, latin, newline"); R(0,8); R(3,3); R(3,2); R(4,3); R(5,2); R(0,6); }
  NSMutableParagraphStyle *ps=[[NSMutableParagraphStyle alloc] init]; [ps setLineSpacing:4];
#define BG(a,b) [st addAttribute:NSBackgroundColorAttributeName value:[NSColor yellowColor] range:NSMakeRange(a,b)]
#define FG(a,b) [st addAttribute:NSForegroundColorAttributeName value:[NSColor redColor] range:NSMakeRange(a,b)]
#define UL(a,b) [st addAttribute:NSUnderlineStyleAttributeName value:@(NSUnderlineStyleSingle) range:NSMakeRange(a,b)]
  SET(@"WWW WWW"); BG(0,7); FG(4,3); lines("background, colour changes at the wrap"); draw();
  SET(@"WWWWW"); BG(0,4); FG(1,1); lines("background, colour changes in the line"); draw();
  SET(@"WWW WWW"); BG(0,4); [st addAttribute:NSBackgroundColorAttributeName value:[NSColor greenColor] range:NSMakeRange(4,3)]; lines("two backgrounds"); draw();
  SET(@"WWW WWW"); [lm glyphRangeForTextContainer:tc]; [lm addTemporaryAttribute:NSBackgroundColorAttributeName value:[NSColor yellowColor] forCharacterRange:NSMakeRange(0,7)]; [lm addTemporaryAttribute:NSForegroundColorAttributeName value:[NSColor redColor] forCharacterRange:NSMakeRange(4,3)]; lines("temporary background and colour"); draw();
  SET(@"WWW WWW\nWW"); BG(0,10); lines("background over all lines"); printf("  only the second line\n"); [lm drawBackgroundForGlyphRange:NSMakeRange(4,4) atPoint:NSZeroPoint]; printf("  only the first two\n"); [lm drawBackgroundForGlyphRange:NSMakeRange(0,6) atPoint:NSZeroPoint];
  SET(@"WW\nWWW WWW"); UL(0,10); lines("underline over all"); draw();
  SET(@"WW\nWW"); UL(0,3); FG(1,1); lines("underline with the newline"); draw();
  [tc setContainerSize:NSMakeSize(200,10000)]; [tc setExclusionPaths:@[[NSBezierPath bezierPathWithRect:NSMakeRect(80,0,40,40)]]];
  SET(@"WWW WWW WWW WWW WWW WWW"); BG(0,11); lines("exclusion"); R(0,3); R(0,4); R(0,6); R(0,7); R(0,8); R(0,10); R(5,8); R(4,3); draw();
} return 0; }
