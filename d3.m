#import <AppKit/AppKit.h>
#include <stdio.h>
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; @autoreleasepool { NSTabViewController *t = [[NSTabViewController alloc] init]; NSView *v = [[[NSView alloc] initWithFrame: NSMakeRect(0,0,400,300)] autorelease]; [v addSubview: [t tabView]]; [t setView: v]; [t release]; } printf("freed\n"); } return 0; }
