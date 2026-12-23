// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-forwarding.h>

// Answers every message it does not implement with a zero result and reports it to libdarlingstubs.
#define STUBGEN_CLASS_IMPL(name) \
	@implementation name \
	- (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	- (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	+ (NSMethodSignature *)methodSignatureForSelector:(SEL)aSelector \
	{ \
		return [super methodSignatureForSelector:aSelector] ?: DarlingStubMethodSignature(aSelector); \
	} \
	+ (void)forwardInvocation:(NSInvocation *)anInvocation \
	{ \
		DarlingStubForwardInvocationLogged(self, anInvocation); \
	} \
	@end

@interface IPAddInputSourceSheetController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPAddInputSourceSheetController)
@interface IPAddLanguageSheetController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPAddLanguageSheetController)
@interface IPFormat : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPFormat)
@interface IPDateFormat : IPFormat {
}
@end
STUBGEN_CLASS_IMPL(IPDateFormat)
@interface IPInputSource : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPInputSource)
@interface IPInternationalAnalytics : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPInternationalAnalytics)
@interface IPKeyboardLayoutWebView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPKeyboardLayoutWebView)
@interface IPLanguage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPLanguage)
@interface IPLanguageCellView : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPLanguageCellView)
@interface IPLanguageListManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPLanguageListManager)
@interface IPLanguageListGenerator : IPLanguageListManager {
}
@end
STUBGEN_CLASS_IMPL(IPLanguageListGenerator)
@interface IPLanguageTextFieldCell : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPLanguageTextFieldCell)
@interface IPNumberFormat : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPNumberFormat)
@interface IPPronounPickerButtonController : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPPronounPickerButtonController)
@interface IPPronounValidator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPPronounValidator)
@interface IPSettingsUtilities : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPSettingsUtilities)
@interface IPSystemDefaultsManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(IPSystemDefaultsManager)
@interface ISMigrator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(ISMigrator)
@interface IP_HK_MO_yue_Hant_migrator : ISMigrator {
}
@end
STUBGEN_CLASS_IMPL(IP_HK_MO_yue_Hant_migrator)
@interface IP_Zawgyi_migrator : ISMigrator {
}
@end
STUBGEN_CLASS_IMPL(IP_Zawgyi_migrator)
@interface IP_advancedSettings_migrator : ISMigrator {
}
@end
STUBGEN_CLASS_IMPL(IP_advancedSettings_migrator)
@interface IP_emptyPreferences_migrator : ISMigrator {
}
@end
STUBGEN_CLASS_IMPL(IP_emptyPreferences_migrator)
@interface IP_pa_Arab_to_pa_Aran_migrator : ISMigrator {
}
@end
STUBGEN_CLASS_IMPL(IP_pa_Arab_to_pa_Aran_migrator)
@interface IP_scriptSelection_migrator : ISMigrator {
}
@end
STUBGEN_CLASS_IMPL(IP_scriptSelection_migrator)
@interface ISRootMigrator : ISMigrator {
}
@end
STUBGEN_CLASS_IMPL(ISRootMigrator)
@interface IntlUtility : NSObject {
	id mBidiLanguagesArray;
	id mBidiTestedLanguagesArray;
}
@end
STUBGEN_CLASS_IMPL(IntlUtility)
@interface NSPersonNameComponentsFormatterPreferences : NSObject {
}
@end
STUBGEN_CLASS_IMPL(NSPersonNameComponentsFormatterPreferences)
