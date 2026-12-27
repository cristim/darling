#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>
#ifdef CATALYST
static const char *names[] = { "MPArtworkCatalog", "MPAVEndpointRoute", "MPAVEndpointRoutingDataSource", "MPAVRoute", "MPAVRoutingController", "MPCloudController", "MPEmptyPlaybackQueue", "MPGenericTracklistPlaybackQueue", "MPIdentifierSet", "MPLocalMediaQueryRemotePlaybackQueue", "MPModalPresentationWindow", "MPModelPodcastChapter", "MPModelPodcastEpisode", "MPNowPlayingContentItem", "MPPropertySet", "MPRemoteCommandStatus", "MPRequestResponseController", "MPTranscriptAlignment", "MPVolumeController", "MPVolumeHardwareButtonController",  "AVBackgroundView", "INUIRemoteViewController", "MFComposeHeaderView", "MFComposeRecipient", "MFComposeRecipientTextView", 0 };
static const char *libs[] = { "/System/iOSSupport/System/Library/Frameworks/MediaPlayer.framework/MediaPlayer", "/System/iOSSupport/System/Library/Frameworks/AVKit.framework/AVKit", "/System/iOSSupport/System/Library/Frameworks/IntentsUI.framework/IntentsUI", "/System/iOSSupport/System/Library/Frameworks/MessageUI.framework/MessageUI", 0 };
#else
static const char *names[] = { "EKAccountRefresher", "EKAutocompleter", "EKCalendarNotificationReference", "EKCalendarVisibilityManager", "EKEventSuggestionGenerator", "EKFamilyCircleManager", "EKICSImporter", "_EKNotificationMonitor", "EKOfficeHour", "EKSpotlightSearch", "EKSyncStatusChangeListener",  0 };
static const char *libs[] = { "/System/Library/Frameworks/EventKit.framework/EventKit", 0 };
#endif
int main(void) { setvbuf(stdout, NULL, _IONBF, 0);
	for (int i = 0; libs[i]; i++) if (!dlopen(libs[i], RTLD_NOW)) printf("CP no library %s\n", dlerror());
	for (int i = 0; names[i]; i++) { void *k = dlsym(RTLD_DEFAULT, [[@"OBJC_CLASS_$_" stringByAppendingString:@(names[i])] UTF8String]); Class q = (__bridge Class)k; printf("CP %s", names[i]); if (!q) { printf(" no exported class, function %d\n", dlsym(RTLD_DEFAULT, names[i]) != 0); continue; } for (Class s = class_getSuperclass(q); s; s = class_getSuperclass(s)) printf(" : %s", class_getName(s));
		printf(" |"); Protocol *p[] = { @protocol(NSCopying), @protocol(NSMutableCopying), @protocol(NSCoding), @protocol(NSSecureCoding), @protocol(NSFastEnumeration) }; for (int j = 0; j < 5; j++) if ([q conformsToProtocol:p[j]]) printf(" %s", protocol_getName(p[j])); printf("\n"); }
#ifndef CATALYST
	printf("CP functions %d %d\n", dlsym(RTLD_DEFAULT, "EKDatabasePerformMigrationIfNeeded") != 0, dlsym(RTLD_DEFAULT, "EKDatabaseTruthFileMigrationMigrationIsComplete") != 0);
#endif
	printf("CP end\n"); return 0; }
