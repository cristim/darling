#import <Foundation/Foundation.h>
#define P(...) do { printf("%s\n", [NSString stringWithFormat:__VA_ARGS__].UTF8String); fflush(stdout); } while (0)
static NSArray *types;
@interface R : NSObject <NSItemProviderReading> @end
@implementation R
+ (NSArray *)readableTypeIdentifiersForItemProvider { return types; }
+ (instancetype)objectWithItemProviderData:(NSData *)d typeIdentifier:(NSString *)t error:(NSError **)e { P(@"    asked with type=%@ data=%@", t, [[NSString alloc] initWithData:d encoding:4]); return [R new]; }
@end
static void go(NSArray *registered, NSArray *readable) { types = readable; NSItemProvider *p = [NSItemProvider new]; for (NSString *t in registered) [p registerDataRepresentationForTypeIdentifier:t visibility:0 loadHandler:^NSProgress *(void (^d)(NSData *, NSError *)) { d([t dataUsingEncoding:4], nil); return nil; }];
  P(@"  registered=%@ readable=%@ can=%d", [registered componentsJoinedByString:@" "], [readable componentsJoinedByString:@" "], [p canLoadObjectOfClass:R.class]); dispatch_semaphore_t s = dispatch_semaphore_create(0);
  [p loadObjectOfClass:R.class completionHandler:^(id o, NSError *e) { P(@"    object=%d err=%@ %ld", o != nil, e.domain, (long)e.code); dispatch_semaphore_signal(s); }]; dispatch_semaphore_wait(s, dispatch_time(DISPATCH_TIME_NOW, 5 * NSEC_PER_SEC)); }
int main(void) { @autoreleasepool {
  go(@[@"public.png"], @[@"public.image"]); go(@[@"public.png", @"public.jpeg"], @[@"public.image"]); go(@[@"public.png", @"public.jpeg"], @[@"public.jpeg", @"public.png"]); go(@[@"public.png", @"public.jpeg"], @[@"public.jpeg", @"public.image"]); go(@[@"public.png", @"public.image"], @[@"public.image"]); go(@[@"public.image"], @[@"public.png"]);
  P(@"DONE"); } return 0; }
