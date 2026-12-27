// Compares constants of HelpData with guesses. Prints the kind of object, its length and equal or not, never a text of macOS.
#import <Foundation/Foundation.h>
#include <dlfcn.h>
int main(void) { @autoreleasepool {
	void *m = dlopen("/System/Library/PrivateFrameworks/HelpData.framework/HelpData", RTLD_NOW);
	NSDictionary *g = @{ @"HPDHelpArticleResult": @[@"HelpArticle", @"article"], @"HPDHelpBookExtension": @[@"help", @".help"], @"HPDHelpSuggestionResult": @[@"HelpSuggestion", @"suggestion"],
	@"HPDHelpViewerBundleID": @[@"com.apple.helpviewer", @"com.apple.HelpViewer", @"com.apple.tips"], @"HPDIndexDidChangeNotification": @[@"HPDIndexDidChange"], @"HPDMacHelpIconPath": @[@"/System/Library/CoreServices/HelpViewer.app/Contents/Resources/HelpViewer.icns", @"/System/Library/CoreServices/Tips.app"],
	@"HPDQueryAnchorSearchOptionKey": @[@"HPDQueryAnchorSearchOption", @"AnchorSearch", @"anchorSearch"], @"HPDQuerySearchAllBooksOptionKey": @[@"HPDQuerySearchAllBooksOption", @"SearchAllBooks", @"searchAllBooks"],
	@"HPDResultAppVersionKey": @[@"HPDResultAppVersion", @"AppVersion", @"appVersion"], @"HPDResultIsDuplicateAppKey": @[@"HPDResultIsDuplicateApp", @"IsDuplicateApp", @"isDuplicateApp"], @"HPDResultURLKey": @[@"HPDResultURL", @"URL", @"url"],
	@"HPDXcodeHelpBookID": @[@"com.apple.Xcode.help", @"com.apple.dt.Xcode.help"], @"HVDDMURLParamBookID": @[@"bookID", @"bookId", @"book"], @"HVDDMURLParamTopic": @[@"topic", @"topicID"], @"HVMacHelpbookID": @[@"com.apple.machelp", @"com.apple.MacHelp"],
	@"HVOfflineHelpbookID": @[@"com.apple.offlinehelp", @"com.apple.helpviewer.help"], @"HVOfflineHelpTopicNotConnected": @[@"notconnected", @"not-connected", @"NotConnected"], @"HVOfflineHelpTopicNotFound": @[@"notfound", @"not-found", @"NotFound"],
	@"HVTaskType": @[@"taskType", @"TaskType"], @"HVURLAnchorCommand": @[@"anchor", @"anchor="], @"HVURLBookIDKey": @[@"bookID", @"bookID="], @"HVURLBookmarkCommand": @[@"bookmark", @"bookmark="], @"HVURLOpenbookCommand": @[@"openbook", @"openbook="],
	@"HVURLSchemeHelp": @[@"help"], @"HVURLSchemeHelpWithColon": @[@"help:"], @"HVURLSchemeSpotlightIndex": @[@"spotlight", @"spotlightindex", @"x-help-spotlight"], @"WK_DDMAssetURLProtocolRequest": @[@"DDMAssetURLProtocolRequest"] };
	for (NSString *n in [[g allKeys] sortedArrayUsingSelector:@selector(compare:)]) { @autoreleasepool {
		void **p = dlsym(m, [n UTF8String]); const char *N = [n UTF8String]; if (!p) { printf("%s missing\n", N); continue; }
		Dl_info i; if (!dladdr(p, &i) || !*p) { printf("%s holds 0\n", N); continue; }
		if (!dladdr(*p, &i)) { printf("%s holds no address of a constant\n", N); continue; } // an integer, or an object made at run time
		id o = *p; if (![o isKindOfClass:[NSString class]]) { printf("%s holds no string\n", N); continue; }
		const char *hit = "no guess equal"; char b[160]; for (NSString *x in [g[n] arrayByAddingObject:n]) if ([o isEqualToString:x]) { snprintf(b, 160, "equal to the guess %s", [x UTF8String]); hit = b; }
		printf("%s length %lu %s\n", N, (unsigned long)[o length], hit); fflush(stdout); } }
	puts("all done"); return 0; } }
