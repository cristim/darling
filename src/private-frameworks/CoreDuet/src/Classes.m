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

@interface CDMonitorManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(CDMonitorManager)
@interface CloudFamilyAnalysisPETCloudFamilyAnalysisEvent : NSObject {
	id _batch;
	id _collectionId;
	id _contactEvents;
	id _sessionId;
}
@end
STUBGEN_CLASS_IMPL(CloudFamilyAnalysisPETCloudFamilyAnalysisEvent)
@interface CloudFamilyAnalysisPETContactEvent : NSObject {
	id _callAvgDur;
	id _callBirthday;
	id _callDayRatio;
	id _callDurEveFri;
	id _callDurEveSat;
	id _callDurEveSun;
	id _callDurEveWeekday;
	id _callDurMorningFri;
	id _callDurMorningSat;
	id _callDurMorningSun;
	id _callDurMorningWeekday;
	id _callDurNightFri;
	id _callDurNightSat;
	id _callDurNightSun;
	id _callDurNightWeekday;
	id _callDurNoonFri;
	id _callDurNoonSat;
	id _callDurNoonSun;
	id _callDurNoonWeekday;
	id _callEveFri;
	id _callEveSat;
	id _callEveSun;
	id _callEveWeekday;
	id _callLongEveFri;
	id _callLongEveSat;
	id _callLongEveSun;
	id _callLongEveWeekday;
	id _callLongMorningFri;
	id _callLongMorningSat;
	id _callLongMorningSun;
	id _callLongMorningWeekday;
	id _callLongNightFri;
	id _callLongNightSat;
	id _callLongNightSun;
	id _callLongNightWeekday;
	id _callLongNoonFri;
	id _callLongNoonSat;
	id _callLongNoonSun;
	id _callLongNoonWeekday;
	id _callLongRatio;
	id _callMaxDur;
	id _callMorningFri;
	id _callMorningSat;
	id _callMorningSun;
	id _callMorningWeekday;
	id _callNightFri;
	id _callNightSat;
	id _callNightSun;
	id _callNightWeekday;
	id _callNoonFri;
	id _callNoonSat;
	id _callNoonSun;
	id _callNoonWeekday;
	id _callOutgoingRatio;
	id _callSixWeeks;
	id _callTotal;
	id _callTotalDur;
	id _callTwelveWeeks;
	id _callTwoWeeks;
	id _contactEmergency;
	id _contactEmergencyFamily;
	id _contactFamilyName;
	id _contactFamilyRelation;
	id _contactFavorite;
	id _contactInAirDrop;
	id _contactInAirDropAtHome;
	id _contactInFMFFavorite;
	id _contactInFMFFollowingMe;
	id _contactInFMFSharingWithMe;
	id _contactInHome;
	id _contactInPhotos;
	id _contactParent;
	id _contactRelation;
	id _firstPartyMsgDayRatio;
	id _firstPartyMsgEveFri;
	id _firstPartyMsgEveSat;
	id _firstPartyMsgEveSun;
	id _firstPartyMsgEveWeekday;
	id _firstPartyMsgMorningFri;
	id _firstPartyMsgMorningSat;
	id _firstPartyMsgMorningSun;
	id _firstPartyMsgMorningWeekday;
	id _firstPartyMsgNightFri;
	id _firstPartyMsgNightSat;
	id _firstPartyMsgNightSun;
	id _firstPartyMsgNightWeekday;
	id _firstPartyMsgNoonFri;
	id _firstPartyMsgNoonSat;
	id _firstPartyMsgNoonSun;
	id _firstPartyMsgNoonWeekday;
	id _firstPartyMsgOutgoingRatio;
	id _firstPartyMsgSixWeeks;
	id _firstPartyMsgTotal;
	id _firstPartyMsgTwoWeeks;
	id _has;
	id _thirdPartyMsgDayRatio;
	id _thirdPartyMsgEveFri;
	id _thirdPartyMsgEveSat;
	id _thirdPartyMsgEveSun;
	id _thirdPartyMsgEveWeekday;
	id _thirdPartyMsgMorningFri;
	id _thirdPartyMsgMorningSat;
	id _thirdPartyMsgMorningSun;
	id _thirdPartyMsgMorningWeekday;
	id _thirdPartyMsgNightFri;
	id _thirdPartyMsgNightSat;
	id _thirdPartyMsgNightSun;
	id _thirdPartyMsgNightWeekday;
	id _thirdPartyMsgNoonFri;
	id _thirdPartyMsgNoonSat;
	id _thirdPartyMsgNoonSun;
	id _thirdPartyMsgNoonWeekday;
	id _thirdPartyMsgTotal;
	id _thirdPartyMsgTwoWeeks;
}
@end
STUBGEN_CLASS_IMPL(CloudFamilyAnalysisPETContactEvent)
@interface CloudFamilyAnalysisPETContactEvents : NSObject {
	id _contactEvents;
}
@end
STUBGEN_CLASS_IMPL(CloudFamilyAnalysisPETContactEvents)
@interface FTCPPETInteraction : NSObject {
	id _duration;
	id _isInbound;
	id _mechanism;
	id _participants;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(FTCPPETInteraction)
@interface FTCPPETInteractionLogEvent : NSObject {
	id _hashedUserId;
	id _interactions;
	id _snapshotTimestamp;
}
@end
STUBGEN_CLASS_IMPL(FTCPPETInteractionLogEvent)
@interface FTCPPETParticipant : NSObject {
	id _hashedId;
	id _isContact;
}
@end
STUBGEN_CLASS_IMPL(FTCPPETParticipant)
@interface InteractionAnalysisPETInteractionEvent : NSObject {
	id _associatedMemberIDs;
	id _bundleID;
	id _direction;
	id _eventMechanism;
	id _interactionID;
	id _timestamp;
}
@end
STUBGEN_CLASS_IMPL(InteractionAnalysisPETInteractionEvent)
@interface InteractionAnalysisPETInteractionEvents : NSObject {
	id _deviceID;
	id _interactionEvents;
}
@end
STUBGEN_CLASS_IMPL(InteractionAnalysisPETInteractionEvents)
@interface MailIntelligencePETContactEvent : NSObject {
	id _callAvgDur;
	id _callBirthday;
	id _callDurEveFri;
	id _callDurEveSat;
	id _callDurEveSun;
	id _callDurEveWeekday;
	id _callDurMorningFri;
	id _callDurMorningSat;
	id _callDurMorningSun;
	id _callDurMorningWeekday;
	id _callDurNightFri;
	id _callDurNightSat;
	id _callDurNightSun;
	id _callDurNightWeekday;
	id _callDurNoonFri;
	id _callDurNoonSat;
	id _callDurNoonSun;
	id _callDurNoonWeekday;
	id _callEveFri;
	id _callEveSat;
	id _callEveSun;
	id _callEveWeekday;
	id _callLongEveFri;
	id _callLongEveSat;
	id _callLongEveSun;
	id _callLongEveWeekday;
	id _callLongMorningFri;
	id _callLongMorningSat;
	id _callLongMorningSun;
	id _callLongMorningWeekday;
	id _callLongNightFri;
	id _callLongNightSat;
	id _callLongNightSun;
	id _callLongNightWeekday;
	id _callLongNoonFri;
	id _callLongNoonSat;
	id _callLongNoonSun;
	id _callLongNoonWeekday;
	id _callLongRatio;
	id _callMaxDur;
	id _callMorningFri;
	id _callMorningSat;
	id _callMorningSun;
	id _callMorningWeekday;
	id _callNightFri;
	id _callNightSat;
	id _callNightSun;
	id _callNightWeekday;
	id _callNoonFri;
	id _callNoonSat;
	id _callNoonSun;
	id _callNoonWeekday;
	id _callOutgoingRatio;
	id _callTotal;
	id _callTotalDur;
	id _contactEmergency;
	id _contactEmergencyFamily;
	id _contactFamilyName;
	id _contactFamilyRelation;
	id _contactFavorite;
	id _contactInAirDrop;
	id _contactInAirDropAtHome;
	id _contactInFMFFavorite;
	id _contactInFMFFollowingMe;
	id _contactInFMFSharingWithMe;
	id _contactInHome;
	id _contactInPhotos;
	id _contactParent;
	id _contactRelation;
	id _firstPartyMsgEveFri;
	id _firstPartyMsgEveSat;
	id _firstPartyMsgEveSun;
	id _firstPartyMsgEveWeekday;
	id _firstPartyMsgMorningFri;
	id _firstPartyMsgMorningSat;
	id _firstPartyMsgMorningSun;
	id _firstPartyMsgMorningWeekday;
	id _firstPartyMsgNightFri;
	id _firstPartyMsgNightSat;
	id _firstPartyMsgNightSun;
	id _firstPartyMsgNightWeekday;
	id _firstPartyMsgNoonFri;
	id _firstPartyMsgNoonSat;
	id _firstPartyMsgNoonSun;
	id _firstPartyMsgNoonWeekday;
	id _firstPartyMsgOutgoingRatio;
	id _firstPartyMsgTotal;
	id _has;
	id _mailIntelligenceContactId;
	id _thirdPartyMsgEveFri;
	id _thirdPartyMsgEveSat;
	id _thirdPartyMsgEveSun;
	id _thirdPartyMsgEveWeekday;
	id _thirdPartyMsgMorningFri;
	id _thirdPartyMsgMorningSat;
	id _thirdPartyMsgMorningSun;
	id _thirdPartyMsgMorningWeekday;
	id _thirdPartyMsgNightFri;
	id _thirdPartyMsgNightSat;
	id _thirdPartyMsgNightSun;
	id _thirdPartyMsgNightWeekday;
	id _thirdPartyMsgNoonFri;
	id _thirdPartyMsgNoonSat;
	id _thirdPartyMsgNoonSun;
	id _thirdPartyMsgNoonWeekday;
	id _thirdPartyMsgTotal;
}
@end
STUBGEN_CLASS_IMPL(MailIntelligencePETContactEvent)
@interface MailIntelligencePETContactEvents : NSObject {
	id _contactEvents;
}
@end
STUBGEN_CLASS_IMPL(MailIntelligencePETContactEvents)
@interface MailIntelligencePETMailIntelligenceAnalysisEvent : NSObject {
	id _batch;
	id _collectionId;
	id _contactEvents;
	id _mailIntelligenceUserId;
	id _sessionId;
}
@end
STUBGEN_CLASS_IMPL(MailIntelligencePETMailIntelligenceAnalysisEvent)
@interface PersonLinkingLinkedPairEvent : NSObject {
	id _pairs;
	id _userID;
}
@end
STUBGEN_CLASS_IMPL(PersonLinkingLinkedPairEvent)
@interface PersonLinkingPerson : NSObject {
	id _emails;
	id _name;
}
@end
STUBGEN_CLASS_IMPL(PersonLinkingPerson)
@interface PersonLinkingPersonPair : NSObject {
	id _confidence;
	id _grade;
	id _has;
	id _reason;
	id _sourcePerson;
	id _targetPerson;
}
@end
STUBGEN_CLASS_IMPL(PersonLinkingPersonPair)
@interface VisionSignalGradingEntry : NSObject {
	id _count;
	id _has;
	id _identifier;
}
@end
STUBGEN_CLASS_IMPL(VisionSignalGradingEntry)
@interface VisionSignalGradingVisionGrade : NSObject {
	id _cameraRollGrade;
	id _childAge;
	id _childGrade;
	id _extractedGrade;
	id _extractedSignals;
	id _has;
	id _identifier;
	id _imageGrade;
	id _numPeople;
}
@end
STUBGEN_CLASS_IMPL(VisionSignalGradingVisionGrade)
@interface VisionSignalGradingVisionGradeEvent : NSObject {
	id _popularityEntries;
	id _visionGrades;
}
@end
STUBGEN_CLASS_IMPL(VisionSignalGradingVisionGradeEvent)
@interface _CDAdvisedInteraction : NSObject {
}
@end
