#import <AppKit/AppKit.h>
#include <stdio.h>
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; @autoreleasepool { NSTabViewController *t = [[NSTabViewController alloc] init]; [t setView: [t tabView]]; for (NSString *n in @[@"A", @"B"]) { NSViewController *v = [[[NSViewController alloc] init] autorelease]; [v setTitle: n]; [v setView: [[[NSView alloc] initWithFrame: NSMakeRect(0,0,20,20)] autorelease]]; [t addTabViewItem: [NSTabViewItem tabViewItemWithViewController: v]]; } [t setSelectedTabViewItemIndex: 1]; [t release]; } printf("freed\n"); } return 0; }
