// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// Names and texts of the private VideosUI framework that the TV application imports, as on macOS 26.
// On a Mac: clang -fno-objc-arc videosui.m -framework Foundation

#import <Foundation/Foundation.h>
#include <dlfcn.h>
#include <objc/runtime.h>
#include <stdio.h>

// For a framework of ours that was built on a Mac: ROOT is its folder.
#ifndef ROOT
#define ROOT ""
#endif

static const char *const classes[] = {
	"VUIMediaShareCoordinator",
	"VUIPlaybackStartupCoordinator",
	"VUIPurchaser",
	"VUITVAppLauncher",
	"VUIUpNextRequestManager",
	"VUIVideosPlayable",
};

// NULL if the text is not known
static const char *const texts[][2] = {
	{ "VUILibraryConnectedDevicListDidChange", "VUILibraryConnectedDeviceListDidChange" },
	{ "VUILibraryContentsDidChange", "VUILibraryContentsDidChange" },
	{ "VUILibraryHomeSharingListDidChange", "VUILibraryHomeSharingListDidChange" },
	{ "VUILibraryPlaylistItemsDidChange", "VUILibraryPlaylistItemsDidChange" },
	{ "VUILibraryPublicSharingListDidChange", "VUILibraryPublicSharingListDidChange" },
	{ "VUILibrarySectionItemsDidChange", "VUILibrarySectionItemsDidChange" },
	{ "VUILibrarySidebarItemIdentifier", "VUILibrarySidebarItemIdentifier" },
	{ "VUILibrarySidebarSourceModelLocal", "VUILibrarySidebarSourceModelLocal" },
	{ "VUIPlayableMediaTypeEpisode", "Episode" },
	{ "VUIPlayableMediaTypeInvalid", "Invalid" },
	{ "VUIPlayableMediaTypeLiveService", "LiveService" },
	{ "VUIPlayableMediaTypeMovie", "Movie" },
	{ "VUIPlayableMediaTypeSportingEvent", "SportingEvent" },
	{ "VUIPlayableMediaTypeTrailer", "Trailer" },
	{ "VUIPlaybackStartupCoordinatorMetadataArtworkURLKey", "artworkURL" },
	{ "VUIPlaybackStartupCoordinatorMetadataEpisodeNumberKey", "episodeNumber" },
	{ "VUIPlaybackStartupCoordinatorMetadataFrequencyOfAgeConfirmationKey", "frequencyOfAgeConfirmation" },
	{ "VUIPlaybackStartupCoordinatorMetadataMediaTypeKey", "mediaType" },
	{ "VUIPlaybackStartupCoordinatorMetadataRequiredAgeForPlaybackKey", "requiredAgeForPlayback" },
	{ "VUIPlaybackStartupCoordinatorMetadataSeasonNumberKey", "seasonNumber" },
	{ "VUIPlaybackStartupCoordinatorMetadataShowTitleKey", "showTitle" },
	{ "VUIPlaybackStartupCoordinatorMetadataTitleKey", "title" },
	{ "VUITVAppRootViewControllerCurrentNavigationControllerDidChangeNotification", "TVAppRootViewControllerCurrentNavigationControllerDidChangeNotification" },
	{ "VUIUpNextLockupArtSettingDidChangeNotification", "VUIUpNextLockupArtSettingDidChangeNotification" },
	{ "VUIUpNextRequestDidFinishNotification", "VUIUpNextRequestDidFinishNotification" },
	{ "VUILibraryPasteboardUTIPlaylistName", NULL },
	{ "VUILibrarySidebarItemDownloadedIdentifier", NULL },
	{ "VUILibrarySidebarItemGenresIdentifier", NULL },
	{ "VUILibrarySidebarItemHDRIdentifier", NULL },
	{ "VUILibrarySidebarItemHomeVideosIdentifier", NULL },
	{ "VUILibrarySidebarItemMoviesIdentifier", NULL },
	{ "VUILibrarySidebarItemRecentlyAddedIdentifier", NULL },
	{ "VUILibrarySidebarItemRentalsIdentifier", NULL },
	{ "VUILibrarySidebarItemTVShowsIdentifier", NULL },
	{ "VUIUpNextRequestErrorKey", NULL },
};

static int failures;

static void expect(BOOL condition, const char *what)
{
	if (condition) return;
	printf("FAIL: %s\n", what);
	failures++;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	@autoreleasepool {
		void *handle = dlopen(ROOT "/System/Library/PrivateFrameworks/VideosUI.framework/VideosUI", RTLD_NOW);
		if (!handle) {
			printf("FAIL: %s\nFAILED\n", dlerror());
			return 1;
		}
		for (size_t i = 0; i < sizeof(classes) / sizeof(*classes); i++) {
			Class class = dlsym(handle, [[NSString stringWithFormat:@"OBJC_CLASS_$_%s", classes[i]] UTF8String]);
			expect(class && class_getSuperclass(class) == [NSObject class], classes[i]);
#ifdef DARLING
			// The classes are stubs here: a message that nobody implements gives nil.
			expect(class && ![(id)class performSelector:@selector(darlingTestMessage)], classes[i]);
#endif
		}
		for (size_t i = 0; i < sizeof(texts) / sizeof(*texts); i++) {
			NSString *const *text = dlsym(handle, texts[i][0]);
			expect(text && (texts[i][1] ? [*text isEqualToString:[NSString stringWithUTF8String:texts[i][1]]] : [*text length] > 0), texts[i][0]);
		}
	}
	puts(failures ? "FAILED" : "PASS");
	return failures != 0;
}
