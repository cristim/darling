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

@interface BMFrame : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFrame)
@interface BMFrameStore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMFrameStore)
@interface BMMemoryMapping : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMMemoryMapping)
@interface BMPBStoreBookmark : NSObject {
	id _has;
	id _iterationStartTime;
	id _offset;
	id _segmentName;
	id _streamId;
}
@end
STUBGEN_CLASS_IMPL(BMPBStoreBookmark)
@interface BMPBSubscriptionEvent : NSObject {
	id _bootUUID;
	id _client;
	id _has;
	id _identifier;
	id _starting;
	id _useCase;
}
@end
STUBGEN_CLASS_IMPL(BMPBSubscriptionEvent)
@interface BMPBTombstoneEvent : NSObject {
	id _eventTimestamp;
	id _has;
	id _length;
	id _offset;
	id _policyID;
	id _processName;
	id _reason;
	id _segmentName;
}
@end
STUBGEN_CLASS_IMPL(BMPBTombstoneEvent)
@interface BMPruningPolicy : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMPruningPolicy)
@interface BMSegmentManager : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSegmentManager)
@interface BMSegmentManagerProtectedState : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSegmentManagerProtectedState)
@interface BMStoreBookmark : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreBookmark)
@interface BMStoreConfig : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreConfig)
@interface BMStoreDataClassLogging : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreDataClassLogging)
@interface BMStoreEnumerator : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreEnumerator)
@interface BMStoreEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStoreEvent)
@interface BMStreamDatastore : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamDatastore)
@interface BMStreamDatastoreOutOfProcessWriter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamDatastoreOutOfProcessWriter)
@interface BMStreamDatastorePruner : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamDatastorePruner)
@interface BMStreamDatastoreReader : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamDatastoreReader)
@interface BMStreamDatastoreWriter : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamDatastoreWriter)
@interface BMStreamMetadata : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMStreamMetadata)
@interface BMSubscriptionEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMSubscriptionEvent)
@interface BMTombstoneEvent : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMTombstoneEvent)
@interface BMWriteServer : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWriteServer)
@interface BMWriteServerExported : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWriteServerExported)
@interface BMWriteService : NSObject {
}
@end
STUBGEN_CLASS_IMPL(BMWriteService)
