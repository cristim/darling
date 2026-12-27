// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

#import <Foundation/Foundation.h>
#include <dispatch/dispatch.h>
#include <stdatomic.h>
#include <stdlib.h>

#define FC_EXPORT extern __attribute__((visibility("default")))
#pragma clang diagnostic ignored "-Wextern-initializer"

extern NSString *const FCDefaultsSuiteName, *const FCSensitiveDefaultsSuiteName;

@interface FCAppleAccount : NSObject
@end

// The object if it is of the class, or else nil
FC_EXPORT id FCDynamicCast(Class class, id object)
{
	return [object isKindOfClass:class] ? object : nil;
}

// No difference from FCDynamicCast was seen.
FC_EXPORT id FCCheckedDynamicCast(Class class, id object)
{
	return FCDynamicCast(class, object);
}

FC_EXPORT id FCProtocolCast(Protocol *protocol, id object)
{
	return [object conformsToProtocol:protocol] ? object : nil;
}

FC_EXPORT void FCPerformIfNonNil(id object, void (^block)(id object))
{
	if (object) block(object);
}

// At once on the main thread, later from another one
FC_EXPORT void FCPerformBlockOnMainThread(dispatch_block_t block)
{
	if ([NSThread isMainThread])
		block();
	else
		dispatch_async(dispatch_get_main_queue(), block);
}

// The global queue of the class. A number that is no class gives the default queue.
FC_EXPORT dispatch_queue_t FCDispatchQueueForQualityOfService(NSQualityOfService qos)
{
	switch ((NSInteger)qos) {
		case QOS_CLASS_BACKGROUND:
		case QOS_CLASS_UTILITY:
		case QOS_CLASS_USER_INITIATED:
		case QOS_CLASS_USER_INTERACTIVE:
			return dispatch_get_global_queue(qos, 0);
		default:
			return dispatch_get_global_queue(QOS_CLASS_DEFAULT, 0);
	}
}

FC_EXPORT void FCDispatchAsyncWithQualityOfService(dispatch_queue_t queue, NSQualityOfService qos, dispatch_block_t block)
{
	dispatch_block_t withClass = dispatch_block_create_with_qos_class(DISPATCH_BLOCK_ENFORCE_QOS_CLASS, (qos_class_t)qos, 0, block);
	// NULL: the number is no class.
	dispatch_async(queue, withClass ?: block);
	if (withClass) Block_release(withClass);
}

// dispatch_async already hands on the class of the caller.
FC_EXPORT void FCDispatchAsyncWithQoSPropagation(dispatch_queue_t queue, dispatch_block_t block)
{
	dispatch_async(queue, block);
}

FC_EXPORT BOOL FCDispatchGroupIsEmpty(dispatch_group_t group)
{
	return dispatch_group_wait(group, DISPATCH_TIME_NOW) == 0;
}

// Runs the block once, when the group is empty or at the given time, whichever is first.
FC_EXPORT void FCDispatchGroupNotifyWithTimeout(dispatch_group_t group, dispatch_queue_t queue, dispatch_time_t time, void (^block)(BOOL timedOut))
{
	__block atomic_bool done = false;
	dispatch_group_notify(group, queue, ^{
		if (!atomic_exchange(&done, true)) block(NO);
	});
	if (time == DISPATCH_TIME_FOREVER) return;
	dispatch_after(time, queue, ^{
		if (!atomic_exchange(&done, true)) block(YES);
	});
}

// From 0 to 1
FC_EXPORT double FCRandom(void)
{
	return random() / (double)0x7fffffff;
}

// 1.2.3 is 1002003. Further numbers do not count.
FC_EXPORT NSInteger FCIntegerRepresentationOfBundleShortVersionString(NSString *version)
{
	NSArray *parts = [version componentsSeparatedByString:@"."];
	NSInteger result = 0;
	for (NSUInteger i = 0; i < 3; i++)
		result = result * 1000 + (i < [parts count] ? [[parts objectAtIndex:i] integerValue] : 0);
	return result;
}

// The meaning of the two numbers is not known.
FC_EXPORT BOOL FCAccountQueueIsDestructiveActionType(NSInteger type)
{
	return type == 3 || type == 6;
}

FC_EXPORT NSBundle *FCBundle(void)
{
	return [NSBundle bundleForClass:[FCAppleAccount class]];
}

FC_EXPORT NSUserDefaults *NewsCoreUserDefaults(void)
{
	static NSUserDefaults *defaults;
	static dispatch_once_t once;
	dispatch_once(&once, ^{ defaults = [[NSUserDefaults alloc] initWithSuiteName:FCDefaultsSuiteName]; });
	return defaults;
}

FC_EXPORT NSUserDefaults *NewsCoreSensitiveUserDefaults(void)
{
	static NSUserDefaults *defaults;
	static dispatch_once_t once;
	dispatch_once(&once, ^{ defaults = [[NSUserDefaults alloc] initWithSuiteName:FCSensitiveDefaultsSuiteName]; });
	return defaults;
}

// The places of files. The functions do not create them.
static NSURL *inLibrary(NSString *path, BOOL isDirectory)
{
	return [NSURL fileURLWithPath:[[NSHomeDirectory() stringByAppendingPathComponent:@"Library"] stringByAppendingPathComponent:path] isDirectory:isDirectory];
}

#define CONTAINER @"com.apple.news.public-com.apple.news.private-production"

FC_EXPORT NSURL *FCBaseURLForSharedPrivateData(void)
{
	return inLibrary(@"Group Containers/group.com.apple.news/" CONTAINER, YES);
}

FC_EXPORT NSURL *FCURLForTodayDropbox(void)
{
	return inLibrary(@"Group Containers/group.com.apple.news/" CONTAINER @"/todayWidgetDropboxData", NO);
}

FC_EXPORT NSURL *FCURLForTodayPrivateDataTransactionQueue(void)
{
	return inLibrary(@"News/" CONTAINER @"/todayPrivateDataTransactionQueue", NO);
}

FC_EXPORT NSURL *FCURLForAccountActionQueue(void)
{
	return inLibrary(@"News/actionQueue", NO);
}

FC_EXPORT NSURL *FCURLForContainerizedUserAccountHomeDirectory(void)
{
	return inLibrary(@"", YES);
}

FC_EXPORT NSURL *FCURLForContainerizedUserAccountCachesDirectory(void)
{
	return inLibrary(@"Caches", YES);
}

FC_EXPORT NSURL *FCURLForAppleInternalLibraryBundlesDirectory(void)
{
	return [NSURL fileURLWithPath:@"/AppleInternal/Library/Bundles" isDirectory:YES];
}

// Stubs: what these do is not known. On macOS they crash without the objects or files of News.
#define FC_STUB(name) FC_EXPORT void *name(void) { NSLog(@"NewsCore: %s is a stub", #name); return NULL; }

FC_STUB(FCAggregateFetchResultWithFetchResults)
FC_STUB(FCThumbnailForHeadlineMinimumSize)
FC_STUB(FCUpdateSharedAudioPlaybackState)
FC_STUB(FCURLForContainerizedUserAccountDocumentDirectory)

// 1 changes nothing for a caller that multiplies with it.
FC_EXPORT double FCPersonalizationBaselineClicksMultiplerForTagID(void)
{
	NSLog(@"NewsCore: %s is a stub", __func__);
	return 1;
}
