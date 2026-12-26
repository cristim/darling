#import <AppKit/AppKit.h>
#include <stdio.h>
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; @autoreleasepool { NSTabViewController *t = [[NSTabViewController alloc] init]; [t view]; [t setView: [t view]]; [t release]; } printf("freed\n"); } return 0; }
