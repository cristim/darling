// SPDX-License-Identifier: GPL-3.0-or-later
// Copyright (C) 2026 Darling Developers

// Private classes from _LocationEssentials.tbd. Probe X118 established only their shape on macOS
// 26.1: subclasses of NSObject, NSCopying and NSSecureCoding (+supportsSecureCoding is YES), and
// -init returns an instance (not observed for CLLocationTrackRunInfo, whose probe child stopped in
// objc's fork check before calling it). Their properties are not known, so these are stubs: instances carry no
// state, archive nothing, and other messages go to Darling's stub forwarding.
#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

#define CL_SHAPE_ONLY_CLASS(name)                                                                  \
    @interface name : NSObject <NSCopying, NSSecureCoding>                                         \
    @end                                                                                            \
    @implementation name                                                                           \
    + (BOOL)supportsSecureCoding { return YES; }                                                   \
    - (id)copyWithZone:(NSZone *)zone { return [self retain]; }                                    \
    - (void)encodeWithCoder:(NSCoder *)coder {}                                                    \
    - (instancetype)initWithCoder:(NSCoder *)coder { return [self init]; }                         \
    - (NSMethodSignature *)methodSignatureForSelector:(SEL)sel                                     \
    {                                                                                              \
        return [super methodSignatureForSelector:sel] ?: DarlingStubMethodSignature(sel);          \
    }                                                                                              \
    - (void)forwardInvocation:(NSInvocation *)invocation                                           \
    {                                                                                              \
        DarlingStubForwardInvocation(self, invocation);                                            \
    }                                                                                              \
    @end

CL_SHAPE_ONLY_CLASS(CLLocationGnssOdometerInfo)
CL_SHAPE_ONLY_CLASS(CLLocationMatchInfo)
CL_SHAPE_ONLY_CLASS(CLLocationTrackRunInfo)
CL_SHAPE_ONLY_CLASS(_CLLocationFusionInfo)
CL_SHAPE_ONLY_CLASS(_CLLocationGroundAltitude)
