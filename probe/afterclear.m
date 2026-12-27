#import <Foundation/Foundation.h>
#include <stdio.h>
int main(void) { @autoreleasepool { NSURLCredentialStorage *s = [NSURLCredentialStorage sharedCredentialStorage];
#define C(u) [NSURLCredential credentialWithUser:u password:@"p" persistence:NSURLCredentialPersistenceForSession]
    for (int way = 0; way < 2; way++) { NSURLProtectionSpace *p = [[NSURLProtectionSpace alloc] initWithHost:way ? @"w1.example" : @"w0.example" port:80 protocol:@"http" realm:@"r" authenticationMethod:NSURLAuthenticationMethodHTTPBasic];
        [s setCredential:C(@"a") forProtectionSpace:p]; [s setCredential:C(@"b") forProtectionSpace:p]; if (way) [s removeCredential:C(@"a") forProtectionSpace:p]; else [s setDefaultCredential:nil forProtectionSpace:p];
        printf("%s: default %s", way ? "removed" : "cleared", [s defaultCredentialForProtectionSpace:p].user.UTF8String ?: "none"); [s setCredential:C(@"b") forProtectionSpace:p]; printf(", b set again: %s", [s defaultCredentialForProtectionSpace:p].user.UTF8String ?: "none"); [s setCredential:C(@"c") forProtectionSpace:p]; printf(", c set: %s\n", [s defaultCredentialForProtectionSpace:p].user.UTF8String ?: "none"); } } }
