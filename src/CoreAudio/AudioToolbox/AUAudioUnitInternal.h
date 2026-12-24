/*
 This file is part of Darling.

 Copyright (C) 2026 Lubos Dolezel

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

// What the AUAudioUnit source files share.

#import <AudioToolbox/AUAudioUnitImplementation.h>

// An error in the OSStatus domain.
__attribute__((visibility("hidden"))) NSError *AUAudioUnitMakeError(OSStatus status);
__attribute__((visibility("hidden"))) BOOL AUAudioUnitSetError(NSError **outError, OSStatus status);

@interface AUAudioUnitBus (Internal)
- (void)attachToAudioUnit:(AUAudioUnit *)owner busType:(AUAudioUnitBusType)busType index:(NSUInteger)index;
// Stores a format without the checks of -setFormat:error:.
- (void)storeFormat:(AVAudioFormat *)format;
@end

@interface AUAudioUnitBusArray (Internal)
- (void)detachOwner;
@end

// The unit AUAudioUnit makes for a version 2 component.
__attribute__((visibility("hidden")))
@interface DarlingAUAudioUnitV2 : AUAudioUnit
- (instancetype)initWithComponent:(AudioComponent)component description:(AudioComponentDescription)description error:(NSError **)outError;
@end
