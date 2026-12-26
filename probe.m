#import <UIKit/UIKit.h>
#include <stdio.h>
@interface UIImage (P) + (UIImage *)_systemImageNamed:(NSString *)n; @end
int main(void) { @autoreleasepool { for (NSString *n in @[ @"news", @"newspaper", @"newspaper.fill", @"doc.text", @"star" ]) { UIImage *a = [UIImage systemImageNamed:n], *b = [UIImage _systemImageNamed:n]; printf("P %-16s public %s %.1fx%.1f private %s %.1fx%.1f\n", n.UTF8String, a ? "image" : "nil", a.size.width, a.size.height, b ? "image" : "nil", b.size.width, b.size.height); } } return 0; }
