#import <AppKit/AppKit.h>
#include <stdio.h>
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; @autoreleasepool { NSTabViewController *t = [[NSTabViewController alloc] init]; [t setView: [t tabView]]; [t release]; } printf("freed\n"); } return 0; }
