#import <AppKit/AppKit.h>
static NSTextStorage *st; static NSLayoutManager *lm; static NSTextContainer *tc;
static void rects(const char *what, NSRange r, NSRange sel) {
  NSUInteger n=0; NSRect *a=[lm rectArrayForGlyphRange:r withinSelectedGlyphRange:sel inTextContainer:tc rectCount:&n];
  printf("  %s %lu+%lu:",what,(unsigned long)r.location,(unsigned long)r.length);
  for (NSUInteger i=0;i<n;i++) printf(" [x %.2f w %.2f y %.2f h %.2f]",a[i].origin.x,a[i].size.width,a[i].origin.y,a[i].size.height); printf("\n");
}
static void all(const char *name, NSAttributedString *s, NSRange *rs, int c) {
  [st setAttributedString:s]; [lm glyphRangeForTextContainer:tc]; printf("%s\n",name);
  for (NSUInteger g=0; g<[lm numberOfGlyphs];) { NSRange r; NSRect f=[lm lineFragmentRectForGlyphAtIndex:g effectiveRange:&r], u=[lm lineFragmentUsedRectForGlyphAtIndex:g effectiveRange:NULL];
    printf("  line %lu+%lu x %.2f w %.2f y %.2f h %.2f used x %.2f w %.2f y %.2f h %.2f starts",(unsigned long)r.location,(unsigned long)r.length,f.origin.x,f.size.width,f.origin.y,f.size.height,u.origin.x,u.size.width,u.origin.y,u.size.height);
    for (NSUInteger k=r.location;k<NSMaxRange(r);k++) printf(" %.2f",[lm locationForGlyphAtIndex:k].x); printf("\n"); g=NSMaxRange(r); }
  for (int i=0;i<c;i++) { NSRect b=[lm boundingRectForGlyphRange:rs[i] inTextContainer:tc];
    printf("  bounding %lu+%lu: x %.2f w %.2f y %.2f h %.2f\n",(unsigned long)rs[i].location,(unsigned long)rs[i].length,b.origin.x,b.size.width,b.origin.y,b.size.height);
    rects("plain",rs[i],NSMakeRange(NSNotFound,0)); rects("selected",rs[i],rs[i]); }
}
int main(void) { @autoreleasepool {
  [NSApplication sharedApplication];
  st=[[NSTextStorage alloc] init]; lm=[[NSLayoutManager alloc] init]; [st addLayoutManager:lm];
  tc=[[NSTextContainer alloc] initWithContainerSize:NSMakeSize(300,10000)]; [lm addTextContainer:tc];
  NSFont *f=[NSFont fontWithName:@"Helvetica" size:20], *big=[NSFont fontWithName:@"Helvetica" size:30];
  for (int pad=0; pad<=5; pad+=5) for (int align=0; align<3; align++) {
    [tc setLineFragmentPadding:pad]; printf("PADDING %d ALIGNMENT %d\n",pad,align);
    NSMutableParagraphStyle *ps=[[NSMutableParagraphStyle alloc] init];
    [ps setAlignment: align==0?NSTextAlignmentLeft:align==1?NSTextAlignmentCenter:NSTextAlignmentRight];
    if (align==0 && pad==5) { [ps setLineSpacing:4]; [ps setParagraphSpacing:7]; [ps setFirstLineHeadIndent:10]; }
    NSDictionary *d=@{NSFontAttributeName:f,NSParagraphStyleAttributeName:ps};
#define A(s) [[NSMutableAttributedString alloc] initWithString:s attributes:d]
    [tc setContainerSize:NSMakeSize(100,10000)];
    if (align==0) { [ps setHeadIndent: pad*4]; }
    NSRange wrap[]={{0,3},{0,4},{3,1},{2,2},{0,5},{2,4},{0,8},{4,4},{4,3},{0,11},{6,5},{8,3}}; all("wrapped at spaces",A(@"WWW WWW WWW"),wrap,12);
    NSRange chars[]={{0,4},{0,5},{3,1},{4,1},{5,2},{0,8},{2,6}}; all("wrapped in a word",A(@"WWWWWWWWWWWW"),chars,7);
    NSMutableAttributedString *m=A(@"WWW WWW\nWWW"); [m addAttribute:NSForegroundColorAttributeName value:[NSColor redColor] range:NSMakeRange(1,1)]; [m addAttribute:NSForegroundColorAttributeName value:[NSColor redColor] range:NSMakeRange(5,1)];
    NSRange runs[]={{0,2},{1,1},{1,3},{1,5},{0,11},{4,4},{5,3}}; all("runs and lines",m,runs,7);
    NSRange empty[]={{0,1},{0,2},{1,1},{1,2},{0,3},{2,2},{3,1}}; all("empty lines",A(@"W\n\n\nW"),empty,7);
    NSRange sep[]={{0,2},{0,3},{1,1},{0,4}}; all("line separator",A(@"W\u2028WW"),sep,4);
    NSRange last[]={{0,2},{1,1},{0,1}}; all("ends with newline",A(@"W\n"),last,3);
    [ps setBaseWritingDirection:NSWritingDirectionRightToLeft];
    NSRange rtl[]={{0,1},{0,2},{1,1},{0,3},{1,3},{0,5},{3,2}}; all("right to left paragraph",A(@"\u05D0\n\u05D1\u05D2\n"),rtl,7);
    NSRange ltr[]={{0,1},{0,2},{1,1},{0,3},{1,3}}; all("latin in a right to left paragraph",A(@"W\nWW\n"),ltr,5);
  }
} return 0; }
