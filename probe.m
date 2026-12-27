// The default of -[NSView wantsExtendedDynamicRangeOpenGLSurface] and whether it is archived. Numbers only.
#import <AppKit/AppKit.h>
#include <stdio.h>
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; for (int k = 0; k < 2; k++) { NSView *v = k ? [[NSOpenGLView alloc] initWithFrame:NSMakeRect(0,0,9,9)] : [[NSView alloc] initWithFrame:NSMakeRect(0,0,9,9)];
  printf("kind %d default %d", k, v.wantsExtendedDynamicRangeOpenGLSurface); v.wantsExtendedDynamicRangeOpenGLSurface = YES; printf(" set %d kvc %d", v.wantsExtendedDynamicRangeOpenGLSurface, [[v valueForKey:@"wantsExtendedDynamicRangeOpenGLSurface"] boolValue]);
  v.wantsBestResolutionOpenGLSurface = NO; NSView *c = [NSKeyedUnarchiver unarchiveObjectWithData:[NSKeyedArchiver archivedDataWithRootObject:v]]; printf(" archived %d best %d\n", c.wantsExtendedDynamicRangeOpenGLSurface, c.wantsBestResolutionOpenGLSurface); } puts("END"); } return 0; }
