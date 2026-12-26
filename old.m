#import <Foundation/Foundation.h>
@interface NSObject (Old)
- (void)takeValuesFromDictionary:(NSDictionary *)d;
@end
int main(void) { NSMutableDictionary *d = [@{ @"a" : @1 } mutableCopy]; @try { [d takeValuesFromDictionary:@{ @"a" : NSNull.null, @"b" : @2 }]; NSLog(@"takeValuesFromDictionary: %@", d); } @catch (NSException *e) { NSLog(@"takeValuesFromDictionary: %@", e.reason); } }
