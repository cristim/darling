#import <AVFoundation/AVFoundation.h>
#include <stdio.h>
#define P(...) printf("AVQ %s\n", [[[NSString stringWithFormat:__VA_ARGS__] stringByReplacingOccurrencesOfString:@"\n" withString:@" "] UTF8String])
#define Q AVAssetVariantQualifier
int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		for (NSString *k in @[@"peakBitRate", @"averageBitRate", @"URL", @"videoAttributes", @"audioAttributes", @"videoAttributes.videoRange", @"videoAttributes.codecTypes", @"videoAttributes.presentationSize", @"videoAttributes.presentationWidth", @"videoAttributes.presentationHeight", @"videoAttributes.nominalFrameRate", @"videoAttributes.videoLayoutAttributes", @"videoAttributes.videoLayoutAttributes.stereoViewComponents", @"videoAttributes.videoLayoutAttributes.projectionType", @"audioAttributes.formatIDs", @"audioAttributes.renditionSpecificAttributes", @"audioAttributes.channelCount", @"audioAttributes.nonsense", @"videoAttributes.nonsense", @"nonsense", @"channelCount", @"self"])
			for (NSString *f in @[@"%K == 1", @"1 == %K"]) @try { [Q assetVariantQualifierWithPredicate:[NSPredicate predicateWithFormat:f, k]]; P(@"key %@ in %@ accepted", k, f); } @catch (NSException *x) { P(@"key %@ in %@ refused", k, f); }
		for (NSString *f in @[@"1 == 1", @"NOT (peakBitRate > 5)", @"NOT (nonsense > 5)", @"peakBitRate > 5 OR nonsense > 5", @"peakBitRate BETWEEN {1, 5}", @"peakBitRate IN {1, 5}", @"ANY videoAttributes.codecTypes == 1", @"1 IN audioAttributes.formatIDs", @"peakBitRate > averageBitRate", @"videoAttributes.codecTypes.@count > 1", @"peakBitRate + 1 > 5"]) @try { [Q assetVariantQualifierWithPredicate:[NSPredicate predicateWithFormat:f]]; P(@"format %@ accepted", f); } @catch (NSException *x) { P(@"format %@ refused", f); }
		NSPredicate *l[] = { [Q predicateForChannelCount:2 mediaSelectionOption:nil operatorType:NSEqualToPredicateOperatorType], [Q predicateForBinauralAudio:YES mediaSelectionOption:nil], [Q predicateForImmersiveAudio:NO mediaSelectionOption:nil], [Q predicateForDownmixAudio:YES mediaSelectionOption:nil], [Q predicateForAudioSampleRate:44100 mediaSelectionOption:nil operatorType:NSGreaterThanPredicateOperatorType], [Q predicateForPresentationWidth:640.5 operatorType:NSNotEqualToPredicateOperatorType], [Q predicateForChannelCount:2 operatorType:NSEqualToPredicateOperatorType], [Q predicateForBinauralAudio:YES], [Q predicateForImmersiveAudio:YES], [Q predicateForDownmixAudio:YES], [Q predicateForAudioSampleRate:44100 operatorType:NSEqualToPredicateOperatorType] };
		for (int i = 0; i < 11; i++) { P(@"ready %d %@ class %@", i, l[i], [l[i] class]); @try { [Q assetVariantQualifierWithPredicate:l[i]]; P(@"ready %d accepted", i); } @catch (NSException *x) { P(@"ready %d refused", i); } }
		AVAssetVariant *n = nil; @try { P(@"nil variant gives %@", [[Q assetVariantQualifierWithVariant:n] class]); } @catch (NSException *x) { P(@"nil variant raised %@: %@", x.name, x.reason); }
		AVURLAsset *a = [AVURLAsset URLAssetWithURL:[NSURL URLWithString:@"https://localhost:1/a.m3u8"] options:nil];
		AVAssetDownloadConfiguration *k = [AVAssetDownloadConfiguration downloadConfigurationWithAsset:a title:@"t"];
		P(@"primary qualifiers %@ selections %@", k.primaryContentConfiguration.variantQualifiers, k.primaryContentConfiguration.mediaSelections);
		P(@"auxiliary qualifiers %@ selections %@", k.auxiliaryContentConfigurations.firstObject.variantQualifiers, k.auxiliaryContentConfigurations.firstObject.mediaSelections);
		AVAssetDownloadContentConfiguration *c = [AVAssetDownloadContentConfiguration new]; k.auxiliaryContentConfigurations = @[c]; P(@"auxiliary copied %d", k.auxiliaryContentConfigurations.firstObject != c);
		@try { c.variantQualifiers = (NSArray *)(id)nil; P(@"nil qualifiers read %@", c.variantQualifiers); } @catch (NSException *x) { P(@"nil qualifiers raised %@: %@", x.name, x.reason); }
		P(@"end");
	}
	return 0;
}
