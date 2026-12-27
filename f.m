#import <Foundation/Foundation.h>
#define main cmain
#include "c.c"
#undef main
int main(int argc, char **argv) { NSUserDefaults *d = NSUserDefaults.standardUserDefaults; printf("CA std word %s volatile %s\n", [d stringForKey:@"word"].UTF8String, [[[d volatileDomainForName:NSArgumentDomain] description] stringByReplacingOccurrencesOfString:@"\n" withString:@" "].UTF8String); [d setVolatileDomain:@{@"word": @"replaced", @"new": @7} forName:NSArgumentDomain]; puts("CA replaced arguments"); return cmain(argc, argv); }
