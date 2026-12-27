// Only for the test on a Mac, whose SDK lacks this header.
#pragma once
#ifdef __OBJC__
#import <Foundation/Foundation.h>
#include <os/object.h>
#define _OS_OBJECT_HEADER(isa, a, b) isa; int volatile a; int volatile b
extern void *_os_object_alloc(const void *cls, size_t size);
#endif
