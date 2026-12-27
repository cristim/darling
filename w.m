#import <AppKit/AppKit.h>
#include <stdio.h>
int main(void) { NSFont *f = [NSFont fontWithName: @"Helvetica" size: 20];
 for (NSDictionary *a in @[@{NSStrikethroughStyleAttributeName: @0x8000}, @{NSStrikethroughStyleAttributeName: @0x100}, @{NSStrikethroughColorAttributeName: NSColor.redColor}]) { NSMutableAttributedString *s = [[NSMutableAttributedString alloc] initWithString: @"abc" attributes: @{NSFontAttributeName: f}]; [s addAttributes: a range: NSMakeRange(1, 1)];
  NSAttributedString *b = [[NSAttributedString alloc] initWithRTF: [s RTFFromRange: NSMakeRange(0, 3) documentAttributes: @{}] documentAttributes: NULL]; NSDictionary *d = [b attributesAtIndex: 1 effectiveRange: NULL];
  printf("S style back %s color %d\n", d[NSStrikethroughStyleAttributeName] ? [d[NSStrikethroughStyleAttributeName] description].UTF8String : "-", d[NSStrikethroughColorAttributeName] != nil); } return 0; }
