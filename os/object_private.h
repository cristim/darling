// Only for the test on a Mac, whose SDK lacks this header.
#include <os/object.h>
#import <Foundation/Foundation.h>
#define _OS_OBJECT_HEADER(isa, a, b) isa; int volatile a; int volatile b
@interface OS_object : NSObject
@end
extern void *_os_object_alloc(const void *cls, size_t size);
