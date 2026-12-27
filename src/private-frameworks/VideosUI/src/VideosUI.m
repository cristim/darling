// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#import <darling-stub-class.h>

#pragma clang diagnostic ignored "-Wextern-initializer"
#define EXPORT extern __attribute__((visibility("default")))

EXPORT NSString *const VUILibraryConnectedDevicListDidChange = @"VUILibraryConnectedDeviceListDidChange";
EXPORT NSString *const VUILibraryContentsDidChange = @"VUILibraryContentsDidChange";
EXPORT NSString *const VUILibraryHomeSharingListDidChange = @"VUILibraryHomeSharingListDidChange";
EXPORT NSString *const VUILibraryPlaylistItemsDidChange = @"VUILibraryPlaylistItemsDidChange";
EXPORT NSString *const VUILibraryPublicSharingListDidChange = @"VUILibraryPublicSharingListDidChange";
EXPORT NSString *const VUILibrarySectionItemsDidChange = @"VUILibrarySectionItemsDidChange";
EXPORT NSString *const VUILibrarySidebarItemIdentifier = @"VUILibrarySidebarItemIdentifier";
EXPORT NSString *const VUILibrarySidebarSourceModelLocal = @"VUILibrarySidebarSourceModelLocal";
EXPORT NSString *const VUIPlayableMediaTypeEpisode = @"Episode";
EXPORT NSString *const VUIPlayableMediaTypeInvalid = @"Invalid";
EXPORT NSString *const VUIPlayableMediaTypeLiveService = @"LiveService";
EXPORT NSString *const VUIPlayableMediaTypeMovie = @"Movie";
EXPORT NSString *const VUIPlayableMediaTypeSportingEvent = @"SportingEvent";
EXPORT NSString *const VUIPlayableMediaTypeTrailer = @"Trailer";
EXPORT NSString *const VUIPlaybackStartupCoordinatorMetadataArtworkURLKey = @"artworkURL";
EXPORT NSString *const VUIPlaybackStartupCoordinatorMetadataEpisodeNumberKey = @"episodeNumber";
EXPORT NSString *const VUIPlaybackStartupCoordinatorMetadataFrequencyOfAgeConfirmationKey = @"frequencyOfAgeConfirmation";
EXPORT NSString *const VUIPlaybackStartupCoordinatorMetadataMediaTypeKey = @"mediaType";
EXPORT NSString *const VUIPlaybackStartupCoordinatorMetadataRequiredAgeForPlaybackKey = @"requiredAgeForPlayback";
EXPORT NSString *const VUIPlaybackStartupCoordinatorMetadataSeasonNumberKey = @"seasonNumber";
EXPORT NSString *const VUIPlaybackStartupCoordinatorMetadataShowTitleKey = @"showTitle";
EXPORT NSString *const VUIPlaybackStartupCoordinatorMetadataTitleKey = @"title";
EXPORT NSString *const VUITVAppRootViewControllerCurrentNavigationControllerDidChangeNotification = @"TVAppRootViewControllerCurrentNavigationControllerDidChangeNotification";
EXPORT NSString *const VUIUpNextLockupArtSettingDidChangeNotification = @"VUIUpNextLockupArtSettingDidChangeNotification";
EXPORT NSString *const VUIUpNextRequestDidFinishNotification = @"VUIUpNextRequestDidFinishNotification";

// GUESS: the texts are the names. They are different on macOS.
#define NAME(name) EXPORT NSString *const name = @#name;
NAME(VUILibraryPasteboardUTIPlaylistName)
NAME(VUILibrarySidebarItemDownloadedIdentifier)
NAME(VUILibrarySidebarItemGenresIdentifier)
NAME(VUILibrarySidebarItemHDRIdentifier)
NAME(VUILibrarySidebarItemHomeVideosIdentifier)
NAME(VUILibrarySidebarItemMoviesIdentifier)
NAME(VUILibrarySidebarItemRecentlyAddedIdentifier)
NAME(VUILibrarySidebarItemRentalsIdentifier)
NAME(VUILibrarySidebarItemTVShowsIdentifier)
NAME(VUIUpNextRequestErrorKey)

// Stubs: the methods are not known.
DARLING_STUB_CLASS(VUIMediaShareCoordinator)
DARLING_STUB_CLASS(VUIPlaybackStartupCoordinator)
DARLING_STUB_CLASS(VUIPurchaser)
DARLING_STUB_CLASS(VUITVAppLauncher)
DARLING_STUB_CLASS(VUIUpNextRequestManager)
DARLING_STUB_CLASS(VUIVideosPlayable)
