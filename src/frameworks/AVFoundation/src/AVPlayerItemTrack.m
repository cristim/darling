/*
 This file is part of Darling.

 Copyright (C) 2017 Lubos Dolezel

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#import <AVFoundation/AVPlayerItemTrack.h>
#import <AVFoundation/AVPlayerItemTrackInternal.h>
#import <AVFoundation/AVAssetTrack.h>
#import <darling-stub-forwarding.h>

@implementation AVPlayerItemTrack

- (instancetype)initWithAssetTrack:(AVAssetTrack *)assetTrack
{
    if ((self = [super init])) {
        _playerItemTrack = [[AVPlayerItemTrackInternal alloc] init];
        _playerItemTrack->assetTrack = [assetTrack retain];
        _playerItemTrack->enabled = assetTrack ? [assetTrack isEnabled] : YES;
    }
    return self;
}

- (void)dealloc
{
    if (_playerItemTrack) {
        [_playerItemTrack->assetTrack release];
        [_playerItemTrack release];
    }
    [super dealloc];
}

- (AVAssetTrack *)assetTrack
{
    return _playerItemTrack ? _playerItemTrack->assetTrack : nil;
}

- (BOOL)isEnabled
{
    return _playerItemTrack ? _playerItemTrack->enabled : NO;
}

- (void)setEnabled:(BOOL)enabled
{
    if (_playerItemTrack)
        _playerItemTrack->enabled = enabled;
}

- (float)currentVideoFrameRate
{
    if (_playerItemTrack && _playerItemTrack->enabled && _playerItemTrack->assetTrack)
        return [_playerItemTrack->assetTrack nominalFrameRate];
    return 0.0f;
}

- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
    return [super methodSignatureForSelector: aSelector] ?: DarlingStubMethodSignature(aSelector);
}

- (void)forwardInvocation:(NSInvocation *)anInvocation {
    DarlingStubForwardInvocation(self, anInvocation);
}

+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector {
    return [super methodSignatureForSelector: aSelector] ?: DarlingStubMethodSignature(aSelector);
}

+ (void)forwardInvocation:(NSInvocation *)anInvocation {
    DarlingStubForwardInvocation(self, anInvocation);
}

@end
