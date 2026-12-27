#import <AppKit/AppKit.h>
int main(void) { @autoreleasepool {
  [NSApplication sharedApplication];
  NSFont *font=[NSFont fontWithName:@"Helvetica" size:20];
  NSTextStorage *st=[[NSTextStorage alloc] init]; NSLayoutManager *lm=[[NSLayoutManager alloc] init]; [st addLayoutManager:lm];
  NSTextContainer *tc=[[NSTextContainer alloc] initWithContainerSize:NSMakeSize(300,10000)]; [tc setLineFragmentPadding:0]; [lm addTextContainer:tc];
  unichar seps[]={0x2028,0x2029,0x0A,0x0B,0x0C,0x0D,0x85};
  for (int spaced=0; spaced<2; spaced++) for (int k=0;k<7;k++) for (int form=0; form<3; form++) {
    NSMutableParagraphStyle *ps=[[NSMutableParagraphStyle alloc] init];
    [ps setFirstLineHeadIndent:20]; [ps setHeadIndent:40];
    if (spaced) { [ps setLineSpacing:5]; [ps setParagraphSpacing:9]; [ps setParagraphSpacingBefore:3]; }
    NSString *c=[NSString stringWithCharacters:&seps[k] length:1];
    NSString *t= form==0?[NSString stringWithFormat:@"HH%@HH",c]: form==1?[NSString stringWithFormat:@"HH%@",c]:[NSString stringWithFormat:@"HH%@%@HH",c,c];
    [st setAttributedString:[[NSAttributedString alloc] initWithString:t attributes:@{NSFontAttributeName:font,NSParagraphStyleAttributeName:ps}]];
    [lm glyphRangeForTextContainer:tc];
    printf("U+%04X form %d spaced %d action %ld:",seps[k],form,spaced,(long)[[lm typesetter] actionForControlCharacterAtIndex:2]);
    for (NSUInteger g=0; g<[lm numberOfGlyphs];) { NSRange r; NSRect f=[lm lineFragmentRectForGlyphAtIndex:g effectiveRange:&r], u=[lm lineFragmentUsedRectForGlyphAtIndex:g effectiveRange:NULL];
      printf(" [%lu+%lu y %g h %g used y %g h %g x %g]",(unsigned long)r.location,(unsigned long)r.length,f.origin.y,f.size.height,u.origin.y,u.size.height,u.origin.x); g=NSMaxRange(r); }
    NSRect e=[lm extraLineFragmentRect], eu=[lm extraLineFragmentUsedRect]; printf(" extra y %g h %g x %g\n",e.origin.y,e.size.height,eu.origin.x);
  }
} return 0; }
