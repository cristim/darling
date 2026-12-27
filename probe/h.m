// h.m CASE: more geometry of PhotosImagingFoundation and Geode, and texts as equal or not equal to one guess. Never prints a text of macOS.
#import <Foundation/Foundation.h>
#import <CoreGraphics/CoreGraphics.h>
#include <dlfcn.h>
static void *lib(const char *f, const char *n) { char b[300]; snprintf(b, sizeof b, "/System/Library/PrivateFrameworks/%s.framework/%s", f, f); void *m = dlopen(b, RTLD_NOW); void *s = m ? dlsym(m, n) : NULL; if (!s) { printf("%s missing\n", n); exit(3); } return s; }
#define F(n) lib("PhotosImagingFoundation", n)
#define G(n) lib("Geode", n)
#define R CGRectMake
#define P CGPointMake
typedef CGRect Q; typedef CGPoint T; typedef CGSize Z;
static void r(const char *n, Q q) { printf("%s = %.6g %.6g %.6g %.6g\n", n, q.origin.x, q.origin.y, q.size.width, q.size.height); }
static void p(const char *n, T q) { printf("%s = %.6g %.6g\n", n, q.x, q.y); }
#define SR(e) r(#e, e)
#define SP(e) p(#e, e)
static const char *const guesses[][3] = {
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Flavor_AutoLoop", "autoLoop" },
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Flavor_LongExposure", "longExposure" },
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Flavor_Mirror", "mirror" },
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Flavor", "flavor" },
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Identifier", "AutoLoop" },
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_AutoLoop_Recipe", "recipe" },
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_HighResolutionFusion_Identifier", "HighResolutionFusion" },
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_KeyFrame_Identifier", "LivePhotoKeyFrame" },
	{ "PhotosImagingFoundation", "IPALivePhotoAdjustment_Mute_Identifier", "Mute" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_CinematicDepthEffect_Identifier", "CinematicDepthEffect" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_Crop_Identifier", "Crop" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_DepthEffect_Aperture", "aperture" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_DepthEffect_DepthInfo", "depthInfo" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_DepthEffect_FocusRect", "focusRect" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_DepthEffect_GlassesMatteAllowed", "glassesMatteAllowed" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_DepthEffect_Identifier", "DepthEffect" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_Effect_Identifier", "Effect" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_PortraitEffect_Identifier", "PortraitEffect" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_PortraitEffect_PortraitEffectFilterName", "portraitEffectFilterName" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_PortraitEffect_PortraitInfo", "portraitInfo" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_PortraitEffect_SpillMatteAllowed", "spillMatteAllowed" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_PortraitEffect_Strength", "strength" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_RedEyeBB_Identifier", "RedEyeBB" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_Retouch_Identifier", "Retouch" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_SloMo_Identifier", "SlowMotion" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_SmartBlackAndWhite_Identifier", "SmartBlackAndWhite" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_SmartColor_Identifier", "SmartColor" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_SmartTone_Identifier", "SmartTone" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_SpatialAudio_Identifier", "SpatialAudio" },
	{ "PhotosImagingFoundation", "IPAPhotoAdjustment_WhiteBalance_Identifier", "WhiteBalance" },
	{ "Geode", "IPAPhotoEffectOperation_Input_EffectIntensity", "effectIntensity" },
	{ "Geode", "IPAPhotoEffectOperation_Input_EffectNumber", "effectNumber" },
	{ "Geode", "IPAPhotoEffectOperation_Input_EffectVersion", "effectVersion" },
	{ "PhotosImagingFoundation", "IPAVideoAdjustment_Trim_Identifier", "Trim" },
	{ "PhotosImagingFoundation", "IPAVideoAdjustment_Trim_Key_EndTime", "endTime" },
	{ "PhotosImagingFoundation", "IPAVideoAdjustment_Trim_Key_StartTime", "startTime" },
	{ "Geode", "kDGLevelsInputBlackDstBlue", "inputBlackDstBlue" },
	{ "Geode", "kDGLevelsInputBlackDstGreen", "inputBlackDstGreen" },
	{ "Geode", "kDGLevelsInputBlackDstRed", "inputBlackDstRed" },
	{ "Geode", "kDGLevelsInputBlackDstRGB", "inputBlackDstRGB" },
	{ "Geode", "kDGLevelsInputBlackSrcBlue", "inputBlackSrcBlue" },
	{ "Geode", "kDGLevelsInputBlackSrcGreen", "inputBlackSrcGreen" },
	{ "Geode", "kDGLevelsInputBlackSrcRed", "inputBlackSrcRed" },
	{ "Geode", "kDGLevelsInputBlackSrcRGB", "inputBlackSrcRGB" },
	{ "Geode", "kDGLevelsInputHilightDstBlue", "inputHilightDstBlue" },
	{ "Geode", "kDGLevelsInputHilightDstGreen", "inputHilightDstGreen" },
	{ "Geode", "kDGLevelsInputHilightDstRed", "inputHilightDstRed" },
	{ "Geode", "kDGLevelsInputHilightDstRGB", "inputHilightDstRGB" },
	{ "Geode", "kDGLevelsInputHilightSrcBlue", "inputHilightSrcBlue" },
	{ "Geode", "kDGLevelsInputHilightSrcGreen", "inputHilightSrcGreen" },
	{ "Geode", "kDGLevelsInputHilightSrcRed", "inputHilightSrcRed" },
	{ "Geode", "kDGLevelsInputHilightSrcRGB", "inputHilightSrcRGB" },
	{ "Geode", "kDGLevelsInputMidDstBlue", "inputMidDstBlue" },
	{ "Geode", "kDGLevelsInputMidDstGreen", "inputMidDstGreen" },
	{ "Geode", "kDGLevelsInputMidDstRed", "inputMidDstRed" },
	{ "Geode", "kDGLevelsInputMidDstRGB", "inputMidDstRGB" },
	{ "Geode", "kDGLevelsInputMidSrcBlue", "inputMidSrcBlue" },
	{ "Geode", "kDGLevelsInputMidSrcGreen", "inputMidSrcGreen" },
	{ "Geode", "kDGLevelsInputMidSrcRed", "inputMidSrcRed" },
	{ "Geode", "kDGLevelsInputMidSrcRGB", "inputMidSrcRGB" },
	{ "Geode", "kDGLevelsInputMode", "inputMode" },
	{ "Geode", "kDGLevelsInputShadowDstBlue", "inputShadowDstBlue" },
	{ "Geode", "kDGLevelsInputShadowDstGreen", "inputShadowDstGreen" },
	{ "Geode", "kDGLevelsInputShadowDstRed", "inputShadowDstRed" },
	{ "Geode", "kDGLevelsInputShadowDstRGB", "inputShadowDstRGB" },
	{ "Geode", "kDGLevelsInputShadowSrcBlue", "inputShadowSrcBlue" },
	{ "Geode", "kDGLevelsInputShadowSrcGreen", "inputShadowSrcGreen" },
	{ "Geode", "kDGLevelsInputShadowSrcRed", "inputShadowSrcRed" },
	{ "Geode", "kDGLevelsInputShadowSrcRGB", "inputShadowSrcRGB" },
	{ "Geode", "kDGLevelsInputWhiteDstBlue", "inputWhiteDstBlue" },
	{ "Geode", "kDGLevelsInputWhiteDstGreen", "inputWhiteDstGreen" },
	{ "Geode", "kDGLevelsInputWhiteDstRed", "inputWhiteDstRed" },
	{ "Geode", "kDGLevelsInputWhiteDstRGB", "inputWhiteDstRGB" },
	{ "Geode", "kDGLevelsInputWhiteSrcBlue", "inputWhiteSrcBlue" },
	{ "Geode", "kDGLevelsInputWhiteSrcGreen", "inputWhiteSrcGreen" },
	{ "Geode", "kDGLevelsInputWhiteSrcRed", "inputWhiteSrcRed" },
	{ "Geode", "kDGLevelsInputWhiteSrcRGB", "inputWhiteSrcRGB" },
	{ "Geode", "kDGOperationIdentifier_Color", "DGOperationColor" },
	{ "Geode", "kDGOperationIdentifier_Curves", "DGOperationCurves" },
	{ "Geode", "kDGOperationIdentifier_Definition2", "DGOperationDefinition2" },
	{ "Geode", "kDGOperationIdentifier_Levels", "DGOperationLevels" },
	{ "Geode", "kDGOperationIdentifier_NoiseReduction", "DGOperationNoiseReduction" },
	{ "Geode", "kDGOperationIdentifier_RawDecode", "DGOperationRawDecode" },
	{ "Geode", "kDGOperationIdentifier_RAWReduceNoise", "DGOperationRAWReduceNoise" },
	{ "Geode", "kDGOperationIdentifier_RedEye", "DGOperationRedEye" },
	{ "Geode", "kDGOperationIdentifier_SelectiveColor", "DGOperationSelectiveColor" },
	{ "Geode", "kDGOperationIdentifier_VignetteEffect", "DGOperationVignetteEffect" },
	{ "Geode", "kDGOperationSmartTone_InputLocalLight", "inputLocalLight" },
	{ "Geode", "kDGOperationWhiteBalance_InputColorType", "inputColorType" },
	{ "Geode", "kDGOperationWhiteBalance_InputFaceWarmth", "inputFaceWarmth" },
	{ "Geode", "kDGOperationWhiteBalance_InputGrayWarmth", "inputGrayWarmth" },
	{ "Geode", "kDGOperationWhiteBalance_InputTemperature", "inputTemperature" },
	{ "Geode", "kDGOperationWhiteBalance_InputTint", "inputTint" },
	{ "Geode", "kDGOperationWhiteBalance_WarmTemp", "warmTemp" },
	{ "Geode", "kDGOperationWhiteBalance_WarmTint", "warmTint" },
	{ "Geode", "kDGRedEyeInputSizeKey", "inputSize" },
	{ "PhotosImagingFoundation", "PAAutoCalculator_Identifier_CurvesGrayscale_v2", "Curves2" },
	{ "PhotosImagingFoundation", "PAAutoCalculator_Identifier_CurvesSeparateChannels", "CurvesSeparateCha" },
	{ "PhotosImagingFoundation", "PAAutoCalculator_Identifier_Default", "Identifier" },
	{ "PhotosImagingFoundation", "PAAutoCalculator_Identifier_LevelsLuminance", "Luminance" },
	{ "PhotosImagingFoundation", "PAAutoCalculator_Identifier_LevelsRGB", "RGB" },
};
int main(int c, char **v) { @autoreleasepool { int k = atoi(v[1]); setbuf(stdout, NULL);
	Q wide = R(10, 20, 100, 50), tall = R(10, 20, 50, 100), big = R(5, 7, 300, 200), empty = R(1, 2, 0, 0);
	if (k == 0) for (int i = 0; i < (int)(sizeof guesses / sizeof guesses[0]); i++) printf("%s: equal to the guess \"%s\": %d\n", guesses[i][1], guesses[i][2], [*(NSString **)lib(guesses[i][0], guesses[i][1]) isEqualToString:[NSString stringWithUTF8String:guesses[i][2]]]);
	if (k == 1) { Q (*f)(Q, Q, long, long) = F("PFRectAlignWithRect"); for (long x = -1; x < 5; x++) for (long y = -1; y < 5; y++) if (x == 0 || y == 0) { printf("x %ld y %ld: ", x, y); SR(f(wide, big, x, y)); } }
	if (k == 2) { T (*f)(Q, long) = F("PFRectPoint"); for (long i = -1; i < 11; i++) { printf("%ld: ", i); SP(f(wide, i)); } }
	if (k == 3) { BOOL (*f)(Q, T) = F("PFRectContainPoint"); printf("PFRectContainPoint inside %d, origin %d, right edge %d, bottom edge %d, both %d, outside %d\n", f(wide, P(50, 40)), f(wide, P(10, 20)), f(wide, P(110, 40)), f(wide, P(50, 70)), f(wide, P(110, 70)), f(wide, P(0, 0))); }
	const char *n[] = { "PFRectCenteredScaleToContain", "PFRectCenteredScaleToFill", "PFRectCenteredScaleToFillByCropping", "PFRectCenteredScaleToFit", "PFRectScaleToFill" };
	if (k == 4) for (int i = 0; i < 5; i++) { Q (*f)(Q, Q) = F(n[i]); puts(n[i]); SR(f(tall, big)); SR(f(R(0, 0, 600, 100), big)); SR(f(R(0, 0, 100, 600), big)); SR(f(wide, R(0, 0, 20, 80))); }
	if (k == 5) for (int i = 0; i < 5; i++) { Q (*f)(Q, Q) = F(n[i]); puts(n[i]); SR(f(empty, big)); SR(f(wide, empty)); }
	if (k == 6) { Q (*f)(T, T) = F("PFRectFromPoints"); SR(f(P(3, 4), P(1, 2))); SR(f(P(1, 4), P(3, 2))); SR(f(P(1, 1), P(1, 1))); }
	if (k == 7) { Q (*f)(Q, CGFloat, CGFloat) = F("PFRectScale"); SR(f(wide, -1, 0)); Q (*u)(Q, CGFloat) = F("PFRectUniformScale"); SR(u(wide, -2)); Q (*m)(Q, Q, Q) = F("PFRectMapRect"); SR(m(wide, empty, big)); T (*q)(T, Q, Q) = F("PFPointMapToRect"); SP(q(P(20, 30), empty, big)); }
	if (k == 8) { T (*f)(T, Q) = F("PARelativePointInRect"), (*g)(T, Q) = F("PAAbsolutePointInRect"); SP(f(P(20, 30), empty)); SP(g(P(2, -1), wide)); }
	if (k == 9) { Q (*f)(Q, T, T) = F("PARectRescaleRelativeXY"); SR(f(wide, P(1, 1), P(0, 0))); SR(f(wide, P(2, 3), P(0.5, 0.5))); SR(f(wide, P(2, 3), P(0, 1))); SR(f(wide, P(-1, 0), P(1, 1))); }
	if (k == 10) { Q (*f)(Q, Q, T) = F("PARectResizeToFitInRect"); SR(f(wide, big, P(0.5, 0.5))); SR(f(wide, R(0, 0, 60, 60), P(0.5, 0.5))); SR(f(wide, R(0, 0, 60, 60), P(0, 0))); SR(f(wide, R(0, 0, 60, 60), P(1, 1))); SR(f(R(500, 500, 10, 10), big, P(0.5, 0.5))); }
	const char *cw[] = { "PAAspectRatioConformHeight", "PAAspectRatioConformWidth" };
	if (k == 11) for (int i = 0; i < 2; i++) { long (*f)(long, long, long, long) = F(cw[i]); printf("%s(4 3, 200 300) as integer %ld\n", cw[i], f(4, 3, 200, 300)); printf("(4 3, 400 300) %ld, (4 3, 200 600) %ld, (3 4, 200 300) %ld, (4 3, 201 301) %ld\n", f(4, 3, 400, 300), f(4, 3, 200, 600), f(3, 4, 200, 300), f(4, 3, 201, 301)); double (*g)(long, long, double, double) = F(cw[i]); printf("%s(4 3, 200. 300.) as double %g %g\n", cw[i], g(4, 3, 200, 300), g(4, 3, 400, 300)); }
	typedef struct { long w, h; } A; if (k == 12) { A (*f)(long, long, long) = F("PAAspectRatioWithOrientation"); for (long o = -1; o < 10; o++) { A a = f(4, 3, o), b = f(3, 4, o); printf("PAAspectRatioWithOrientation %ld: 4 3 gives %ld %ld, 3 4 gives %ld %ld\n", o, a.w, a.h, b.w, b.h); } }
	if (k == 13) { A (*f)(long, long) = F("PAAspectRatioMake"); A a = f(32, 18), b = f(0, 0), d = f(-4, 3); double (*g)(long, long) = F("PAAspectRatioValue"); printf("Make 32 18: %ld %ld, 0 0: %ld %ld, -4 3: %ld %ld; Value 4 3 %.17g, 0 0 %g, 4 0 %g\n", a.w, a.h, b.w, b.h, d.w, d.h, g(4, 3), g(0, 0), g(4, 0)); BOOL (*e)(long, long, long, long) = F("PAAspectRatioIsEqual"); printf("IsEqual 4 3 8 6 %d, 4 3 4 3 %d, 4 3 3 4 %d, 0 0 0 0 %d\n", e(4, 3, 8, 6), e(4, 3, 4, 3), e(4, 3, 3, 4), e(0, 0, 0, 0)); }
	if (k == 14) { Q (*f)(Q, long, long, T) = F("PARectAspectConstrain"); (void)f; Q (*g)(Q, long, long, double, double, double, double) = F("PARectAspectConstrain"); SR(g(wide, 1, 1, 0.5, 0.5, 1, 1)); SR(g(wide, 1, 1, 0, 0, 1, 1)); SR(g(wide, 1, 1, 1, 1, 0, 0)); SR(g(wide, 1, 1, 0, 0, 0, 0)); SR(g(wide, 2, 1, 0.5, 0.5, 1, 1)); SR(g(wide, 4, 1, 0, 0, 1, 1)); SR(g(wide, 4, 1, 1, 1, 0, 0)); }
	if (k == 15) { Q (*g)(Q, long, long, double, double, double, double) = F("PARectEnforceMinimumSizeAndAspectRatio"); SR(g(wide, 1, 1, 0, 0, 0, 0)); SR(g(wide, 1, 1, 200, 100, 0, 0)); SR(g(wide, 1, 1, 200, 100, 0.5, 0.5)); SR(g(wide, 1, 1, 200, 100, 1, 1)); SR(g(wide, 2, 1, 10, 10, 1, 1)); SR(g(wide, 2, 1, 200, 10, 1, 1)); SR(g(wide, 2, 1, 200, 10, 0, 0)); SR(g(wide, 0, 0, 200, 80, 0, 0)); }
	if (k == 16) { Q (*g)(Q, T, T) = F("PARectResizeByMovingRelativePoint"); for (int i = 0; i < 3; i++) SR(g(wide, P(1, 1), P(20, 10))); SR(g(wide, P(0, 0), P(20, 10))); SR(g(wide, P(0.5, 0.5), P(20, 10))); SR(g(wide, P(1, 0), P(20, 10))); SR(g(wide, P(1, 1), P(200, 200))); SR(g(wide, P(0, 0), P(200, 200))); }
	if (k == 17) { T (*f)(T, T) = G("CGPointOffset"); SP(f(P(1, 2), P(10, 20))); Q (*s)(Q, double, double) = G("CGRectScale"); SR(s(wide, 2, 3)); SP(((T (*)(T, double, double))G("CGVectorScale"))(P(1, 2), 2, 3)); }
	if (k == 18) { typedef struct { float x, y, w, h; } S4; typedef struct { int x, y, w, h; } I4; Q (*f)(Q, Q) = G("DGIntersectionRect"), (*g)(Q, Q) = G("DGUnionRect"); SR(f(wide, big)); SR(f(wide, R(50, 50, 500, 500))); SR(f(wide, R(900, 900, 1, 1))); SR(g(wide, big)); SR(g(wide, empty)); }
	if (k == 19) { long (*f)(long, long) = F("IPAOrientationConcat"); printf("IPAOrientationConcat(0, 1) = %ld\n", f(0, 1)); }
	if (k == 20) { long (*f)(double, long) = F("IPAOrientationFromClockwiseRotation"); printf("rotation as double 90 with integer 0: %ld, double 0 with integer 90: %ld\n", f(90, 0), f(0, 90)); }
	if (k == 21) { long (*f)(long) = F("IPAOrientationInverse"); printf("IPAOrientationInverse(0) = %ld\n", f(0)); }
	if (k == 22) { T (*f)(long, T) = F("IPAOrientationTransformVector"); SP(f(0, P(1, 2))); }
	if (k == 23) { T (*f)(long, T) = F("IPAOrientationTransformImageSize"); SP(f(0, P(1, 2))); }
	return 0; } }
