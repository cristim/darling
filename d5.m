#import <AppKit/AppKit.h>
#include <stdio.h>
int main(void) { @autoreleasepool { [NSApplication sharedApplication]; @autoreleasepool { NSKeyedUnarchiver *u = [[NSKeyedUnarchiver alloc] initForReadingWithData: [NSKeyedArchiver archivedDataWithRootObject: @"none"]]; NSTabViewController *t = [[NSTabViewController alloc] initWithCoder: u]; printf("style %ld options %lu propagate %d\n", (long) [t tabStyle], (unsigned long) [t transitionOptions], [t canPropagateSelectedChildViewControllerTitle]); [t release]; } printf("freed\n"); } return 0; }
