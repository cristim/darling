#import <Foundation/Foundation.h>
int main(void) { @autoreleasepool { NSFileManager *m = [NSFileManager defaultManager];
    printf("P override %s\n", getenv("CFFIXED_USER_HOME") ?: "none");
    printf("P container %s\n", [m containerURLForSecurityApplicationGroupIdentifier: @"group.org.darlinghq.test"].path.UTF8String);
    printf("P trash %s\n", [m URLsForDirectory: NSTrashDirectory inDomains: NSUserDomainMask].firstObject.path.UTF8String);
    printf("P home %s\n", NSHomeDirectory().UTF8String); } return 0; }
