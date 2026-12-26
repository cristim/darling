/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Developers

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

#import <AVFoundation/AVAssetDownloadTask.h>
#import <AVFoundation/AVError.h>
#import <AVFoundation/AVURLAsset.h>

// As observed with the public API on macOS 26.7.3, except that a download fails once it is started. macOS keeps trying
// when it cannot connect, but here an app would wait forever. Test: tests/src/avfoundation_asset_downloads.m

@implementation AVAssetDownloadContentConfiguration

@synthesize variantQualifiers = _variantQualifiers, mediaSelections = _mediaSelections;

- (instancetype)init
{
    if ((self = [super init])) {
        _variantQualifiers = [[NSArray alloc] init];
        _mediaSelections = [[NSArray alloc] init];
    }
    return self;
}

- (void)dealloc
{
    [_variantQualifiers release];
    [_mediaSelections release];
    [super dealloc];
}

- (id)copyWithZone:(NSZone *)zone
{
    AVAssetDownloadContentConfiguration *copy = [[[self class] allocWithZone:zone] init];
    copy.variantQualifiers = _variantQualifiers;
    copy.mediaSelections = _mediaSelections;
    return copy;
}

@end

@implementation AVAssetDownloadConfiguration

@synthesize artworkData = _artworkData, primaryContentConfiguration = _primaryContentConfiguration;
@synthesize auxiliaryContentConfigurations = _auxiliaryContentConfigurations;
@synthesize optimizesAuxiliaryContentConfigurations = _optimizesAuxiliaryContentConfigurations;
@synthesize downloadsInterstitialAssets = _downloadsInterstitialAssets;

// The title is for the system's list of downloads, which Darling does not have.
+ (instancetype)downloadConfigurationWithAsset:(AVURLAsset *)asset title:(NSString *)title
{
    AVAssetDownloadConfiguration *configuration = [[[self alloc] init] autorelease];
    configuration->_asset = [asset retain];
    return configuration;
}

- (instancetype)init
{
    if ((self = [super init])) {
        _primaryContentConfiguration = [[AVAssetDownloadContentConfiguration alloc] init];
        _auxiliaryContentConfigurations = [@[ [[[AVAssetDownloadContentConfiguration alloc] init] autorelease] ] retain];
        _optimizesAuxiliaryContentConfigurations = YES;
    }
    return self;
}

- (void)dealloc
{
    [_asset release];
    [_artworkData release];
    [_primaryContentConfiguration release];
    [_auxiliaryContentConfigurations release];
    [super dealloc];
}

- (AVURLAsset *)_asset
{
    return _asset;
}

@end
