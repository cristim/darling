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

#import <Foundation/Foundation.h>
#import <CoreMedia/CMTimeRange.h>

NS_ASSUME_NONNULL_BEGIN

// Downloads of streams for later. Darling cannot make one yet: a download that is started fails.

@class AVAggregateAssetDownloadTask, AVAssetDownloadContentConfiguration, AVAssetDownloadTask, AVAssetDownloadURLSession, AVAssetVariant;
@class AVAssetVariantQualifier, AVMediaSelection, AVURLAsset;

API_AVAILABLE(macos(12.0))
@interface AVAssetDownloadConfiguration : NSObject {
    AVURLAsset *_asset;
    NSData *_artworkData;
    AVAssetDownloadContentConfiguration *_primaryContentConfiguration;
    NSArray *_auxiliaryContentConfigurations;
    BOOL _optimizesAuxiliaryContentConfigurations;
    BOOL _downloadsInterstitialAssets;
}
+ (instancetype)new NS_UNAVAILABLE;
- (instancetype)init NS_UNAVAILABLE;
+ (instancetype)downloadConfigurationWithAsset:(AVURLAsset *)asset title:(NSString *)title;
@property (nonatomic, copy, nullable) NSData *artworkData;
@property (nonatomic, readonly) AVAssetDownloadContentConfiguration *primaryContentConfiguration;
@property (nonatomic, copy) NSArray<AVAssetDownloadContentConfiguration *> *auxiliaryContentConfigurations;
@property (nonatomic) BOOL optimizesAuxiliaryContentConfigurations;
@property (nonatomic) BOOL downloadsInterstitialAssets;
@end

API_AVAILABLE(macos(12.0))
@interface AVAssetDownloadContentConfiguration : NSObject <NSCopying> {
    NSArray *_variantQualifiers;
    NSArray *_mediaSelections;
}
@property (nonatomic, copy) NSArray<AVAssetVariantQualifier *> *variantQualifiers;
@property (nonatomic, copy) NSArray<AVMediaSelection *> *mediaSelections;
@end

@protocol AVAssetDownloadDelegate <NSURLSessionTaskDelegate>
@optional
- (void)URLSession:(NSURLSession *)session assetDownloadTask:(AVAssetDownloadTask *)assetDownloadTask willDownloadToURL:(NSURL *)location;
- (void)URLSession:(NSURLSession *)session assetDownloadTask:(AVAssetDownloadTask *)assetDownloadTask didFinishDownloadingToURL:(NSURL *)location;
- (void)URLSession:(NSURLSession *)session assetDownloadTask:(AVAssetDownloadTask *)assetDownloadTask didLoadTimeRange:(CMTimeRange)timeRange totalTimeRangesLoaded:(NSArray<NSValue *> *)loadedTimeRanges timeRangeExpectedToLoad:(CMTimeRange)timeRangeExpectedToLoad;
- (void)URLSession:(NSURLSession *)session assetDownloadTask:(AVAssetDownloadTask *)assetDownloadTask didResolveMediaSelection:(AVMediaSelection *)resolvedMediaSelection;
- (void)URLSession:(NSURLSession *)session assetDownloadTask:(AVAssetDownloadTask *)assetDownloadTask willDownloadVariants:(NSArray<AVAssetVariant *> *)variants;
- (void)URLSession:(NSURLSession *)session aggregateAssetDownloadTask:(AVAggregateAssetDownloadTask *)aggregateAssetDownloadTask willDownloadToURL:(NSURL *)location;
- (void)URLSession:(NSURLSession *)session aggregateAssetDownloadTask:(AVAggregateAssetDownloadTask *)aggregateAssetDownloadTask didCompleteForMediaSelection:(AVMediaSelection *)mediaSelection;
- (void)URLSession:(NSURLSession *)session aggregateAssetDownloadTask:(AVAggregateAssetDownloadTask *)aggregateAssetDownloadTask didLoadTimeRange:(CMTimeRange)timeRange totalTimeRangesLoaded:(NSArray<NSValue *> *)loadedTimeRanges timeRangeExpectedToLoad:(CMTimeRange)timeRangeExpectedToLoad forMediaSelection:(AVMediaSelection *)mediaSelection;
@end

NS_ASSUME_NONNULL_END
