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

@interface CCAppCuratedEntityContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCuratedEntityContent)
@interface CCAppCuratedEntityMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCuratedEntityMetaContent)
@interface CCAppCustomCarNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomCarNameContent)
@interface CCAppCustomCarNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomCarNameMetaContent)
@interface CCAppCustomCarProfileNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomCarProfileNameContent)
@interface CCAppCustomCarProfileNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomCarProfileNameMetaContent)
@interface CCAppCustomContactGroupNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomContactGroupNameContent)
@interface CCAppCustomContactGroupNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomContactGroupNameMetaContent)
@interface CCAppCustomContactNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomContactNameContent)
@interface CCAppCustomContactNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomContactNameMetaContent)
@interface CCAppCustomMediaAudiobookAuthorNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaAudiobookAuthorNameContent)
@interface CCAppCustomMediaAudiobookAuthorNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaAudiobookAuthorNameMetaContent)
@interface CCAppCustomMediaAudiobookTitleContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaAudiobookTitleContent)
@interface CCAppCustomMediaAudiobookTitleMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaAudiobookTitleMetaContent)
@interface CCAppCustomMediaMusicArtistNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaMusicArtistNameContent)
@interface CCAppCustomMediaMusicArtistNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaMusicArtistNameMetaContent)
@interface CCAppCustomMediaPlaylistTitleContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaPlaylistTitleContent)
@interface CCAppCustomMediaPlaylistTitleMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaPlaylistTitleMetaContent)
@interface CCAppCustomMediaShowTitleContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaShowTitleContent)
@interface CCAppCustomMediaShowTitleMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomMediaShowTitleMetaContent)
@interface CCAppCustomNotebookItemGroupNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomNotebookItemGroupNameContent)
@interface CCAppCustomNotebookItemGroupNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomNotebookItemGroupNameMetaContent)
@interface CCAppCustomNotebookItemTitleContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomNotebookItemTitleContent)
@interface CCAppCustomNotebookItemTitleMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomNotebookItemTitleMetaContent)
@interface CCAppCustomPaymentsAccountNicknameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomPaymentsAccountNicknameContent)
@interface CCAppCustomPaymentsAccountNicknameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomPaymentsAccountNicknameMetaContent)
@interface CCAppCustomPaymentsOrganizationNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomPaymentsOrganizationNameContent)
@interface CCAppCustomPaymentsOrganizationNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomPaymentsOrganizationNameMetaContent)
@interface CCAppCustomPhotoAlbumNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomPhotoAlbumNameContent)
@interface CCAppCustomPhotoAlbumNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomPhotoAlbumNameMetaContent)
@interface CCAppCustomPhotoTagContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomPhotoTagContent)
@interface CCAppCustomPhotoTagMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomPhotoTagMetaContent)
@interface CCAppCustomVoiceCommandNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomVoiceCommandNameContent)
@interface CCAppCustomVoiceCommandNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomVoiceCommandNameMetaContent)
@interface CCAppCustomWorkoutActivityNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomWorkoutActivityNameContent)
@interface CCAppCustomWorkoutActivityNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppCustomWorkoutActivityNameMetaContent)
@interface CCAppEntityDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppEntityDisplayRepresentation)
@interface CCAppEntityTypeDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppEntityTypeDisplayRepresentation)
@interface CCAppEnumCase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppEnumCase)
@interface CCAppEnumCaseDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppEnumCaseDisplayRepresentation)
@interface CCAppEnumTypeDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppEnumTypeDisplayRepresentation)
@interface CCAppGlobalMediaAudiobookAuthorContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaAudiobookAuthorContent)
@interface CCAppGlobalMediaAudiobookAuthorMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaAudiobookAuthorMetaContent)
@interface CCAppGlobalMediaAudiobookTitleContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaAudiobookTitleContent)
@interface CCAppGlobalMediaAudiobookTitleMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaAudiobookTitleMetaContent)
@interface CCAppGlobalMediaMusicArtistNameContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaMusicArtistNameContent)
@interface CCAppGlobalMediaMusicArtistNameMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaMusicArtistNameMetaContent)
@interface CCAppGlobalMediaPlaylistTitleContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaPlaylistTitleContent)
@interface CCAppGlobalMediaPlaylistTitleMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaPlaylistTitleMetaContent)
@interface CCAppGlobalMediaShowTitleContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaShowTitleContent)
@interface CCAppGlobalMediaShowTitleMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppGlobalMediaShowTitleMetaContent)
@interface CCAppIntentsExtractedEntityAppointment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityAppointment)
@interface CCAppIntentsExtractedEntityBusinessMembershipCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityBusinessMembershipCard)
@interface CCAppIntentsExtractedEntityContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityContent)
@interface CCAppIntentsExtractedEntityFlightReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityFlightReservation)
@interface CCAppIntentsExtractedEntityHotelReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityHotelReservation)
@interface CCAppIntentsExtractedEntityMedicalInsuranceCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityMedicalInsuranceCard)
@interface CCAppIntentsExtractedEntityMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityMetaContent)
@interface CCAppIntentsExtractedEntityParty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityParty)
@interface CCAppIntentsExtractedEntityPersonalId : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityPersonalId)
@interface CCAppIntentsExtractedEntityRentalCarReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityRentalCarReservation)
@interface CCAppIntentsExtractedEntityRestaurantReservation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityRestaurantReservation)
@interface CCAppIntentsExtractedEntityTicketedShow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityTicketedShow)
@interface CCAppIntentsExtractedEntityTicketedTransportation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityTicketedTransportation)
@interface CCAppIntentsExtractedEntityTransitCard : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsExtractedEntityTransitCard)
@interface CCAppIntentsIndexedEntityContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsIndexedEntityContent)
@interface CCAppIntentsIndexedEntityMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsIndexedEntityMetaContent)
@interface CCAppIntentsIndexedEnumContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsIndexedEnumContent)
@interface CCAppIntentsIndexedEnumMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppIntentsIndexedEnumMetaContent)
@interface CCAppShortcutEntityContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppShortcutEntityContent)
@interface CCAppShortcutEntityMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppShortcutEntityMetaContent)
@interface CCAppShortcutPhraseContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppShortcutPhraseContent)
@interface CCAppShortcutPhraseMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAppShortcutPhraseMetaContent)
@interface CCAssistantSchema : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAssistantSchema)
@interface CCAssistantSchemaVersion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCAssistantSchemaVersion)
@interface CCCalendarEventContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCCalendarEventContent)
@interface CCCalendarEventMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCCalendarEventMetaContent)
@interface CCContactContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactContent)
@interface CCContactDate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactDate)
@interface CCContactEmailAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactEmailAddress)
@interface CCContactInstantMessageAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactInstantMessageAddress)
@interface CCContactMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactMetaContent)
@interface CCContactPhoneNumber : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactPhoneNumber)
@interface CCContactPostalAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactPostalAddress)
@interface CCContactRelation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactRelation)
@interface CCContactSocialProfile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactSocialProfile)
@interface CCContactURLAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCContactURLAddress)
@interface CCFindMyDeviceContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCFindMyDeviceContent)
@interface CCFindMyDeviceMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCFindMyDeviceMetaContent)
@interface CCFindMyDeviceOwner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCFindMyDeviceOwner)
@interface CCFitnessGuestContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCFitnessGuestContent)
@interface CCFitnessGuestMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCFitnessGuestMetaContent)
@interface CCHealthMedicationContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHealthMedicationContent)
@interface CCHealthMedicationMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHealthMedicationMetaContent)
@interface CCHome : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHome)
@interface CCHomeAccessory : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeAccessory)
@interface CCHomeContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeContent)
@interface CCHomeMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeMetaContent)
@interface CCHomeRoom : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeRoom)
@interface CCHomeScene : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeScene)
@interface CCHomeService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeService)
@interface CCHomeServiceArea : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeServiceArea)
@interface CCHomeServiceAreaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeServiceAreaContent)
@interface CCHomeServiceAreaMap : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeServiceAreaMap)
@interface CCHomeServiceAreaMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeServiceAreaMetaContent)
@interface CCHomeServiceGroup : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeServiceGroup)
@interface CCHomeTrigger : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeTrigger)
@interface CCHomeZone : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCHomeZone)
@interface CCInstalledAppContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCInstalledAppContent)
@interface CCInstalledAppMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCInstalledAppMetaContent)
@interface CCMediaAlbum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaAlbum)
@interface CCMediaAlbumArtist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaAlbumArtist)
@interface CCMediaAudiobook : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaAudiobook)
@interface CCMediaAudiobookArtist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaAudiobookArtist)
@interface CCMediaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaContent)
@interface CCMediaGenre : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaGenre)
@interface CCMediaLinkedIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaLinkedIdentifier)
@interface CCMediaMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaMetaContent)
@interface CCMediaMovie : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaMovie)
@interface CCMediaMusicVideo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaMusicVideo)
@interface CCMediaPlaylist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaPlaylist)
@interface CCMediaSong : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaSong)
@interface CCMediaSongArtist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaSongArtist)
@interface CCMediaTVEpisode : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaTVEpisode)
@interface CCMediaTVShow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMediaTVShow)
@interface CCMontaraSharedPreferencesContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMontaraSharedPreferencesContent)
@interface CCMontaraSharedPreferencesMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCMontaraSharedPreferencesMetaContent)
@interface CCSiriCompanionContextAudioContentMediaCategoriesRepeatedEnum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSiriCompanionContextAudioContentMediaCategoriesRepeatedEnum)
@interface CCMutableSiriCompanionContextAudioContentMediaCategoriesRepeatedEnum : CCSiriCompanionContextAudioContentMediaCategoriesRepeatedEnum {
}
@end
STUBGEN_CLASS_IMPL(CCMutableSiriCompanionContextAudioContentMediaCategoriesRepeatedEnum)
@interface CCToolKitToolToolDefinitionVersion1FlagsRepeatedEnum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1FlagsRepeatedEnum)
@interface CCMutableToolKitToolToolDefinitionVersion1FlagsRepeatedEnum : CCToolKitToolToolDefinitionVersion1FlagsRepeatedEnum {
}
@end
STUBGEN_CLASS_IMPL(CCMutableToolKitToolToolDefinitionVersion1FlagsRepeatedEnum)
@interface CCToolKitToolToolDefinitionVersion1ParameterFlagsRepeatedEnum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterFlagsRepeatedEnum)
@interface CCMutableToolKitToolToolDefinitionVersion1ParameterFlagsRepeatedEnum : CCToolKitToolToolDefinitionVersion1ParameterFlagsRepeatedEnum {
}
@end
STUBGEN_CLASS_IMPL(CCMutableToolKitToolToolDefinitionVersion1ParameterFlagsRepeatedEnum)
@interface CCToolKitToolToolDefinitionVersion1VisibilityFlagsRepeatedEnum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1VisibilityFlagsRepeatedEnum)
@interface CCMutableToolKitToolToolDefinitionVersion1VisibilityFlagsRepeatedEnum : CCToolKitToolToolDefinitionVersion1VisibilityFlagsRepeatedEnum {
}
@end
STUBGEN_CLASS_IMPL(CCMutableToolKitToolToolDefinitionVersion1VisibilityFlagsRepeatedEnum)
@interface CCToolKitToolTriggerDefinitionVersion1FlagsRepeatedEnum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTriggerDefinitionVersion1FlagsRepeatedEnum)
@interface CCMutableToolKitToolTriggerDefinitionVersion1FlagsRepeatedEnum : CCToolKitToolTriggerDefinitionVersion1FlagsRepeatedEnum {
}
@end
STUBGEN_CLASS_IMPL(CCMutableToolKitToolTriggerDefinitionVersion1FlagsRepeatedEnum)
@interface CCToolKitToolTypeDefinitionVersion1EntityRuntimeFlagsRepeatedEnum : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1EntityRuntimeFlagsRepeatedEnum)
@interface CCMutableToolKitToolTypeDefinitionVersion1EntityRuntimeFlagsRepeatedEnum : CCToolKitToolTypeDefinitionVersion1EntityRuntimeFlagsRepeatedEnum {
}
@end
STUBGEN_CLASS_IMPL(CCMutableToolKitToolTypeDefinitionVersion1EntityRuntimeFlagsRepeatedEnum)
@interface CCPeopleSuggesterContactPriorContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPeopleSuggesterContactPriorContent)
@interface CCPeopleSuggesterContactPriorMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPeopleSuggesterContactPriorMetaContent)
@interface CCPhotosPetRelationshipContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPhotosPetRelationshipContent)
@interface CCPhotosPetRelationshipMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPhotosPetRelationshipMetaContent)
@interface CCPodcastContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPodcastContent)
@interface CCPodcastMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPodcastMetaContent)
@interface CCPodcastPlaylist : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPodcastPlaylist)
@interface CCPodcastShow : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCPodcastShow)
@interface CCRadioStationContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCRadioStationContent)
@interface CCRadioStationMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCRadioStationMetaContent)
@interface CCSerializedSetDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSerializedSetDescriptor)
@interface CCSerializedSetDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSerializedSetDevice)
@interface CCSerializedSetItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSerializedSetItem)
@interface CCSerializedSetItemInstance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSerializedSetItemInstance)
@interface CCSerializedSetMessage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSerializedSetMessage)
@interface CCSerializedSetSharedItem : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSerializedSetSharedItem)
@interface CCSetLibraryConfigurationRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSetLibraryConfigurationRegistry)
@interface CCSignificantLocationAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSignificantLocationAddress)
@interface CCSignificantLocationContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSignificantLocationContent)
@interface CCSignificantLocationMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSignificantLocationMetaContent)
@interface CCSignificantLocationSubPremise : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSignificantLocationSubPremise)
@interface CCSiriCompanionContextAudioContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSiriCompanionContextAudioContent)
@interface CCSiriCompanionContextAudioMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSiriCompanionContextAudioMetaContent)
@interface CCSiriLearnedContactContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSiriLearnedContactContent)
@interface CCSiriLearnedContactMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSiriLearnedContactMetaContent)
@interface CCSiriLearnedMediaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSiriLearnedMediaContent)
@interface CCSiriLearnedMediaMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCSiriLearnedMediaMetaContent)
@interface CCToolKitToolAllPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAllPredicate)
@interface CCToolKitToolAny : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAny)
@interface CCToolKitToolAppDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAppDefinition)
@interface CCToolKitToolAppDefinitionDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAppDefinitionDevice)
@interface CCToolKitToolAssistantSchemaIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAssistantSchemaIdentifier)
@interface CCToolKitToolAssistantSchemaVersion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAssistantSchemaVersion)
@interface CCToolKitToolAssistantToolSchemaDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAssistantToolSchemaDefinition)
@interface CCToolKitToolAssistantTypeSchemaDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAssistantTypeSchemaDefinition)
@interface CCToolKitToolAssistantTypeSchemaDefinitionEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAssistantTypeSchemaDefinitionEntity)
@interface CCToolKitToolAssistantTypeSchemaDefinitionEnumeration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolAssistantTypeSchemaDefinitionEnumeration)
@interface CCToolKitToolCoercionDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolCoercionDefinition)
@interface CCToolKitToolComparisonPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolComparisonPredicate)
@interface CCToolKitToolComparisonPredicateComparison : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolComparisonPredicateComparison)
@interface CCToolKitToolComparisonPredicateComparisonPair : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolComparisonPredicateComparisonPair)
@interface CCToolKitToolComparisonPredicateComparisonTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolComparisonPredicateComparisonTemplate)
@interface CCToolKitToolComparisonPredicateTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolComparisonPredicateTemplate)
@interface CCToolKitToolCompoundPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolCompoundPredicate)
@interface CCToolKitToolContainerDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContainerDefinition)
@interface CCToolKitToolContainerDefinitionDevice : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContainerDefinitionDevice)
@interface CCToolKitToolContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContent)
@interface CCToolKitToolContentItemClassDescriptor : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContentItemClassDescriptor)
@interface CCToolKitToolContentItemClassDescriptorLinkCodableContentItemClass : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContentItemClassDescriptorLinkCodableContentItemClass)
@interface CCToolKitToolContentItemClassDescriptorLinkEntityContentItemClass : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContentItemClassDescriptorLinkEntityContentItemClass)
@interface CCToolKitToolContentItemClassDescriptorLinkEnumContentItemClass : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContentItemClassDescriptorLinkEnumContentItemClass)
@interface CCToolKitToolContentLocalizedStringTable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContentLocalizedStringTable)
@interface CCToolKitToolContentLocalizedStringTableEntriesEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolContentLocalizedStringTableEntriesEntry)
@interface CCToolKitToolDefinitionContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDefinitionContent)
@interface CCToolKitToolDefinitionMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDefinitionMetaContent)
@interface CCToolKitToolDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentation)
@interface CCToolKitToolDisplayRepresentationAltText : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationAltText)
@interface CCToolKitToolDisplayRepresentationAltTextStatic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationAltTextStatic)
@interface CCToolKitToolDisplayRepresentationDisplayValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationDisplayValue)
@interface CCToolKitToolDisplayRepresentationDisplayValueStatic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationDisplayValueStatic)
@interface CCToolKitToolDisplayRepresentationImage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationImage)
@interface CCToolKitToolDisplayRepresentationImageStatic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationImageStatic)
@interface CCToolKitToolDisplayRepresentationImageStaticSymbol : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationImageStaticSymbol)
@interface CCToolKitToolDisplayRepresentationStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationStorage)
@interface CCToolKitToolDisplayRepresentationSubtitle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationSubtitle)
@interface CCToolKitToolDisplayRepresentationSubtitleStatic : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolDisplayRepresentationSubtitleStatic)
@interface CCToolKitToolIdSearchPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolIdSearchPredicate)
@interface CCToolKitToolIdSearchPredicateTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolIdSearchPredicateTemplate)
@interface CCToolKitToolMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolMetaContent)
@interface CCToolKitToolPluginModelData : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolPluginModelData)
@interface CCToolKitToolQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolQuery)
@interface CCToolKitToolQueryAnyPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolQueryAnyPredicate)
@interface CCToolKitToolRestrictionContext : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContext)
@interface CCToolKitToolRestrictionContextInInclusiveRange : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextInInclusiveRange)
@interface CCToolKitToolRestrictionContextInSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextInSet)
@interface CCToolKitToolRestrictionContextInSetValueSet : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextInSetValueSet)
@interface CCToolKitToolRestrictionContextInSetValueSetContentPropertyPossibleValues : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextInSetValueSetContentPropertyPossibleValues)
@interface CCToolKitToolRestrictionContextInSetValueSetDynamicEnumeration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextInSetValueSetDynamicEnumeration)
@interface CCToolKitToolRestrictionContextInSetValueSetDynamicTriggerEnumeration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextInSetValueSetDynamicTriggerEnumeration)
@interface CCToolKitToolRestrictionContextInSetValueSetLinkQuery : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextInSetValueSetLinkQuery)
@interface CCToolKitToolRestrictionContextMeasurementExpressibleAs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextMeasurementExpressibleAs)
@interface CCToolKitToolRestrictionContextRepresentableAs : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextRepresentableAs)
@interface CCToolKitToolRestrictionContextTextTypedWith : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRestrictionContextTextTypedWith)
@interface CCToolKitToolRuntimePlatformVersion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRuntimePlatformVersion)
@interface CCToolKitToolRuntimeRequirement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRuntimeRequirement)
@interface CCToolKitToolRuntimeRequirementAvailabilityAnnotation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRuntimeRequirementAvailabilityAnnotation)
@interface CCToolKitToolRuntimeRequirementDeviceCapability : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRuntimeRequirementDeviceCapability)
@interface CCToolKitToolRuntimeRequirementDeviceCapabilityMobileGestalt : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRuntimeRequirementDeviceCapabilityMobileGestalt)
@interface CCToolKitToolRuntimeRequirementFeatureFlag : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolRuntimeRequirementFeatureFlag)
@interface CCToolKitToolSampleInvocationDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSampleInvocationDefinition)
@interface CCToolKitToolSearchableItemPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSearchableItemPredicate)
@interface CCToolKitToolSearchableItemPredicateTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSearchableItemPredicateTemplate)
@interface CCToolKitToolStringSearchPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolStringSearchPredicate)
@interface CCToolKitToolStringSearchPredicateTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolStringSearchPredicateTemplate)
@interface CCToolKitToolSuggestedPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSuggestedPredicate)
@interface CCToolKitToolSystemToolProtocol : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocol)
@interface CCToolKitToolSystemToolProtocolAppIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolAppIntent)
@interface CCToolKitToolSystemToolProtocolAssistantSchema : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolAssistantSchema)
@interface CCToolKitToolSystemToolProtocolConditionallyEnabled : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolConditionallyEnabled)
@interface CCToolKitToolSystemToolProtocolEntityUpdating : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolEntityUpdating)
@interface CCToolKitToolSystemToolProtocolIntentSideEffect : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolIntentSideEffect)
@interface CCToolKitToolSystemToolProtocolPlayVideo : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolPlayVideo)
@interface CCToolKitToolSystemToolProtocolPropertyUpdater : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolPropertyUpdater)
@interface CCToolKitToolSystemToolProtocolShowInAppStringSearchResults : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolShowInAppStringSearchResults)
@interface CCToolKitToolSystemToolProtocolSiriKitIntent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolSiriKitIntent)
@interface CCToolKitToolSystemToolProtocolSynthesizedToolProtocol : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemToolProtocolSynthesizedToolProtocol)
@interface CCToolKitToolSystemTypeProtocol : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemTypeProtocol)
@interface CCToolKitToolSystemTypeProtocolAssistantSchema : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemTypeProtocolAssistantSchema)
@interface CCToolKitToolSystemTypeProtocolIntentUpdatableEntity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemTypeProtocolIntentUpdatableEntity)
@interface CCToolKitToolSystemTypeProtocolPersistentFileIdentifiable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolSystemTypeProtocolPersistentFileIdentifiable)
@interface CCToolKitToolTimestamp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTimestamp)
@interface CCToolKitToolToolDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinition)
@interface CCToolKitToolToolDefinitionVersion1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1)
@interface CCToolKitToolToolDefinitionVersion1Category : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1Category)
@interface CCToolKitToolToolDefinitionVersion1Deprecation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1Deprecation)
@interface CCToolKitToolToolDefinitionVersion1Parameter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1Parameter)
@interface CCToolKitToolToolDefinitionVersion1ParameterBooleanMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterBooleanMetadata)
@interface CCToolKitToolToolDefinitionVersion1ParameterRelationship : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterRelationship)
@interface CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelation)
@interface CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationContains : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationContains)
@interface CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationDoesNotContain : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationDoesNotContain)
@interface CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationEquals : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationEquals)
@interface CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationGreaterThan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationGreaterThan)
@interface CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationLessThan : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationLessThan)
@interface CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationNotEquals : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterRelationshipRelationNotEquals)
@interface CCToolKitToolToolDefinitionVersion1ParameterToolMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ParameterToolMetadata)
@interface CCToolKitToolToolDefinitionVersion1ToolIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ToolIcon)
@interface CCToolKitToolToolDefinitionVersion1ToolIconToolExternalAsset : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ToolIconToolExternalAsset)
@interface CCToolKitToolToolDefinitionVersion1ToolIconToolSymbolIcon : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolDefinitionVersion1ToolIconToolSymbolIcon)
@interface CCToolKitToolToolInvocation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolInvocation)
@interface CCToolKitToolToolInvocationOptions : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolInvocationOptions)
@interface CCToolKitToolToolInvocationParameterValuesEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolInvocationParameterValuesEntry)
@interface CCToolKitToolToolInvocationSignature : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolInvocationSignature)
@interface CCToolKitToolToolInvocationSignatureListOfRelations : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolInvocationSignatureListOfRelations)
@interface CCToolKitToolToolInvocationSignatureValueConstraintsEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolInvocationSignatureValueConstraintsEntry)
@interface CCToolKitToolToolSummaryString : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolSummaryString)
@interface CCToolKitToolToolSummaryStringComponent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolToolSummaryStringComponent)
@interface CCToolKitToolTriggerDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTriggerDefinition)
@interface CCToolKitToolTriggerDefinitionVersion1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTriggerDefinitionVersion1)
@interface CCToolKitToolTypeDefinition : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinition)
@interface CCToolKitToolTypeDefinitionVersion1 : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1)
@interface CCToolKitToolTypeDefinitionVersion1Codable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1Codable)
@interface CCToolKitToolTypeDefinitionVersion1Entity : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1Entity)
@interface CCToolKitToolTypeDefinitionVersion1EntityProperty : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1EntityProperty)
@interface CCToolKitToolTypeDefinitionVersion1Enumeration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1Enumeration)
@interface CCToolKitToolTypeDefinitionVersion1EnumerationCase : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1EnumerationCase)
@interface CCToolKitToolTypeDefinitionVersion1Query : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1Query)
@interface CCToolKitToolTypeDefinitionVersion1QueryPredicateTemplates : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1QueryPredicateTemplates)
@interface CCToolKitToolTypeDefinitionVersion1QueryPredicateTemplatesPredicateMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDefinitionVersion1QueryPredicateTemplatesPredicateMetadata)
@interface CCToolKitToolTypeDisplayRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeDisplayRepresentation)
@interface CCToolKitToolTypeIdentifier : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeIdentifier)
@interface CCToolKitToolTypeIdentifierAttributed : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeIdentifierAttributed)
@interface CCToolKitToolTypeIdentifierBuiltin : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeIdentifierBuiltin)
@interface CCToolKitToolTypeIdentifierCodable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeIdentifierCodable)
@interface CCToolKitToolTypeIdentifierCustom : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeIdentifierCustom)
@interface CCToolKitToolTypeIdentifierPrimitive : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeIdentifierPrimitive)
@interface CCToolKitToolTypeInstance : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeInstance)
@interface CCToolKitToolTypeInstanceConstrained : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeInstanceConstrained)
@interface CCToolKitToolTypeInstanceDeferred : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeInstanceDeferred)
@interface CCToolKitToolTypeInstanceOptional : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeInstanceOptional)
@interface CCToolKitToolTypeInstanceRestricted : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeInstanceRestricted)
@interface CCToolKitToolTypeInstanceUnion : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypeInstanceUnion)
@interface CCToolKitToolTypedValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValue)
@interface CCToolKitToolTypedValueCodableValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueCodableValue)
@interface CCToolKitToolTypedValueCollectionValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueCollectionValue)
@interface CCToolKitToolTypedValueDeferredValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueDeferredValue)
@interface CCToolKitToolTypedValueDeferredValueStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueDeferredValueStorage)
@interface CCToolKitToolTypedValueDeferredValueStorageActionParameterDefaultValueStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueDeferredValueStorageActionParameterDefaultValueStorage)
@interface CCToolKitToolTypedValueDeferredValueStorageContentItemPropertyStorage : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueDeferredValueStorageContentItemPropertyStorage)
@interface CCToolKitToolTypedValueEntityIdentifierValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueEntityIdentifierValue)
@interface CCToolKitToolTypedValueEntityValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueEntityValue)
@interface CCToolKitToolTypedValueEntityValuePropertiesEntry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueEntityValuePropertiesEntry)
@interface CCToolKitToolTypedValueEnumerationValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueEnumerationValue)
@interface CCToolKitToolTypedValueID : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueID)
@interface CCToolKitToolTypedValuePrimitiveValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValue)
@interface CCToolKitToolTypedValuePrimitiveValueApp : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueApp)
@interface CCToolKitToolTypedValuePrimitiveValueCurrencyAmount : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueCurrencyAmount)
@interface CCToolKitToolTypedValuePrimitiveValueDateComponents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueDateComponents)
@interface CCToolKitToolTypedValuePrimitiveValueDateComponentsCalendar : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueDateComponentsCalendar)
@interface CCToolKitToolTypedValuePrimitiveValueDateInterval : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueDateInterval)
@interface CCToolKitToolTypedValuePrimitiveValueDecimal : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueDecimal)
@interface CCToolKitToolTypedValuePrimitiveValueDecimalMantissa : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueDecimalMantissa)
@interface CCToolKitToolTypedValuePrimitiveValueDuration : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueDuration)
@interface CCToolKitToolTypedValuePrimitiveValueFile : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueFile)
@interface CCToolKitToolTypedValuePrimitiveValueMeasurement : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueMeasurement)
@interface CCToolKitToolTypedValuePrimitiveValuePaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValuePaymentMethod)
@interface CCToolKitToolTypedValuePrimitiveValuePerson : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValuePerson)
@interface CCToolKitToolTypedValuePrimitiveValuePersonHandle : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValuePersonHandle)
@interface CCToolKitToolTypedValuePrimitiveValuePersonNameComponents : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValuePersonNameComponents)
@interface CCToolKitToolTypedValuePrimitiveValuePersonNameComponentsPhoneticRepresentation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValuePersonNameComponentsPhoneticRepresentation)
@interface CCToolKitToolTypedValuePrimitiveValuePlacemark : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValuePlacemark)
@interface CCToolKitToolTypedValuePrimitiveValueRecurrenceRule : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueRecurrenceRule)
@interface CCToolKitToolTypedValuePrimitiveValueRecurrenceRuleRecurrenceRuleEnd : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueRecurrenceRuleRecurrenceRuleEnd)
@interface CCToolKitToolTypedValuePrimitiveValueRecurrenceRuleRecurrenceRuleMonth : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueRecurrenceRuleRecurrenceRuleMonth)
@interface CCToolKitToolTypedValuePrimitiveValueRecurrenceRuleRecurrenceRuleWeekday : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueRecurrenceRuleRecurrenceRuleWeekday)
@interface CCToolKitToolTypedValuePrimitiveValueShortcut : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValuePrimitiveValueShortcut)
@interface CCToolKitToolTypedValueQueryValue : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueQueryValue)
@interface CCToolKitToolTypedValueResolvable : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolTypedValueResolvable)
@interface CCToolKitToolValidPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolValidPredicate)
@interface CCToolKitToolValueSearchPredicate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolValueSearchPredicate)
@interface CCToolKitToolValueSearchPredicateTemplate : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCToolKitToolValueSearchPredicateTemplate)
@interface CCTypeIdentifierRegistry : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCTypeIdentifierRegistry)
@interface CCUserAccountIdentityContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCUserAccountIdentityContent)
@interface CCUserAccountIdentityMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCUserAccountIdentityMetaContent)
@interface CCWalletExtractedOrderContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletExtractedOrderContent)
@interface CCWalletExtractedOrderContentExtractedEmail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletExtractedOrderContentExtractedEmail)
@interface CCWalletExtractedOrderContentExtractedEmailOrderDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletExtractedOrderContentExtractedEmailOrderDetails)
@interface CCWalletExtractedOrderContentExtractedEmailShippingDetails : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletExtractedOrderContentExtractedEmailShippingDetails)
@interface CCWalletExtractedOrderContentShippingFulfillment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletExtractedOrderContentShippingFulfillment)
@interface CCWalletExtractedOrderMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletExtractedOrderMetaContent)
@interface CCWalletPassContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPassContent)
@interface CCWalletPassEventContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPassEventContent)
@interface CCWalletPassMetaContent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPassMetaContent)
@interface CCWalletPaymentsCommerceOrderEmail : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmail)
@interface CCWalletPaymentsCommerceOrderEmailAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmailAddress)
@interface CCWalletPaymentsCommerceOrderEmailCustomer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmailCustomer)
@interface CCWalletPaymentsCommerceOrderEmailEmailMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmailEmailMetadata)
@interface CCWalletPaymentsCommerceOrderEmailMerchant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmailMerchant)
@interface CCWalletPaymentsCommerceOrderEmailPaymentInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmailPaymentInformation)
@interface CCWalletPaymentsCommerceOrderEmailPaymentInformationPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmailPaymentInformationPaymentMethod)
@interface CCWalletPaymentsCommerceOrderEmailShippingInformation : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmailShippingInformation)
@interface CCWalletPaymentsCommerceOrderEmailShippingRecipient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceOrderEmailShippingRecipient)
@interface CCWalletPaymentsCommerceTrackedOrder : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrder)
@interface CCWalletPaymentsCommerceTrackedOrderAddress : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrderAddress)
@interface CCWalletPaymentsCommerceTrackedOrderCustomer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrderCustomer)
@interface CCWalletPaymentsCommerceTrackedOrderMerchant : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrderMerchant)
@interface CCWalletPaymentsCommerceTrackedOrderPayment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrderPayment)
@interface CCWalletPaymentsCommerceTrackedOrderShippingFulfillment : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrderShippingFulfillment)
@interface CCWalletPaymentsCommerceTrackedOrderShippingRecipient : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrderShippingRecipient)
@interface CCWalletPaymentsCommerceTrackedOrderTransaction : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrderTransaction)
@interface CCWalletPaymentsCommerceTrackedOrderTransactionPaymentMethod : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CCWalletPaymentsCommerceTrackedOrderTransactionPaymentMethod)
@interface _TtCOOOOO27IntelligencePlatformLibrary7Library7Streams16IntelligenceFlow9Telemetry7Indexes46Datestamp_ClientSessionID_ClientRequestIDIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCOOOOO27IntelligencePlatformLibrary7Library7Streams16IntelligenceFlow9Telemetry7Indexes46Datestamp_ClientSessionID_ClientRequestIDIndex)
@interface _TtCOOOOO27IntelligencePlatformLibrary7Library7Streams4Siri18PostSiriEngagement7Indexes21Datestamp_TaskIdIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCOOOOO27IntelligencePlatformLibrary7Library7Streams4Siri18PostSiriEngagement7Indexes21Datestamp_TaskIdIndex)
@interface _TtCOOOOO27IntelligencePlatformLibrary7Library7Streams4Siri18PostSiriEngagement7Indexes28Datestamp_LastRequestIdIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCOOOOO27IntelligencePlatformLibrary7Library7Streams4Siri18PostSiriEngagement7Indexes28Datestamp_LastRequestIdIndex)
@interface _TtCOOOOO27IntelligencePlatformLibrary7Library7Streams4Siri18PostSiriEngagement7Indexes30Datestamp_ClientSessionIdIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCOOOOO27IntelligencePlatformLibrary7Library7Streams4Siri18PostSiriEngagement7Indexes30Datestamp_ClientSessionIdIndex)
@interface _TtCOOOOOO27IntelligencePlatformLibrary7Library7Streams16IntelligenceFlow10Transcript10Datastream7Indexes22Datestamp_EventIDIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCOOOOOO27IntelligencePlatformLibrary7Library7Streams16IntelligenceFlow10Transcript10Datastream7Indexes22Datestamp_EventIDIndex)
@interface _TtCOOOOOO27IntelligencePlatformLibrary7Library7Streams16IntelligenceFlow10Transcript10Datastream7Indexes24Datestamp_SessionIDIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCOOOOOO27IntelligencePlatformLibrary7Library7Streams16IntelligenceFlow10Transcript10Datastream7Indexes24Datestamp_SessionIDIndex)
@interface _TtCOOOOOO27IntelligencePlatformLibrary7Library7Streams16IntelligenceFlow10Transcript10Datastream7Indexes46Datestamp_ClientSessionID_ClientRequestIDIndex : NSObject {
}
@end
STUBGEN_CLASS_IMPL(_TtCOOOOOO27IntelligencePlatformLibrary7Library7Streams16IntelligenceFlow10Transcript10Datastream7Indexes46Datestamp_ClientSessionID_ClientRequestIDIndex)
