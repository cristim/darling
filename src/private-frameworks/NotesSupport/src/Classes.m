/* SPDX-License-Identifier: GPL-3.0-only */
/* Copyright (C) 2026 Darling Developers */

#import <NotesSupport/NotesSupport.h>

@implementation ICAccountUtilities
@end

@implementation ICAppGroupDefaults
@end

@implementation ICArchive
@end

@implementation ICAssert
@end

@implementation ICBaseSearchIndexerDataSource
@end

@implementation ICDateHeadersUtilities
@end

@implementation ICDeviceSupport
@end

@implementation ICFolderCustomNoteSortType
@end

@implementation ICIndexerStateHandler
@end

@implementation ICLaunchConfiguration
@end

@implementation ICModelAvailabilityManager
@end

@implementation ICNoteListSortUtilities
@end

@implementation ICNoteSnippetUtilities
@end

@implementation ICPaths
@end

@implementation ICPersistenceConfiguration
@end

@implementation ICReachability
@end

@implementation ICSearchIndexer
@end

@implementation ICSettingsUtilities
@end

@implementation ICStateHandler
@end

@implementation ICUtilities
@end

@implementation ICWidget
@end

@implementation ICMutableBool
@end

@implementation ICSelectorDelayer {
	id _target;
	SEL _selector;
	NSTimeInterval _delay;
	BOOL _pending;
}

- (instancetype)initWithTarget:(id)target selector:(SEL)selector delay:(NSTimeInterval)delay
{
	if ((self = [super init])) {
		/* Retained only while pending: a delayer is usually owned by its target. */
		_target = target;
		_selector = selector;
		_delay = delay;
	}
	return self;
}

- (void)requestFire
{
	if (!_pending) {
		[_target retain];
		_pending = YES;
	}
	[NSObject cancelPreviousPerformRequestsWithTarget:self selector:@selector(fire) object:nil];
	[self performSelector:@selector(fire) withObject:nil afterDelay:_delay];
}

- (void)fire
{
	id target = _target;
	_pending = NO;
	[target performSelector:_selector withObject:self];
	[target release];
}

@end

@implementation ICNoCopyDictionary {
	CFMutableDictionaryRef _storage;
}

- (instancetype)initWithCapacity:(NSUInteger)capacity
{
	if ((self = [super init])) {
		_storage = CFDictionaryCreateMutable(NULL, 0, &kCFTypeDictionaryKeyCallBacks, &kCFTypeDictionaryValueCallBacks);
	}
	return self;
}

- (instancetype)init
{
	return [self initWithCapacity:0];
}

- (instancetype)initWithObjects:(const id [])objects forKeys:(const id<NSCopying> [])keys count:(NSUInteger)count
{
	if ((self = [self initWithCapacity:count])) {
		for (NSUInteger i = 0; i < count; i++)
			[self setObject:objects[i] forKey:keys[i]];
	}
	return self;
}

- (void)dealloc
{
	CFRelease(_storage);
	[super dealloc];
}

- (NSUInteger)count
{
	return CFDictionaryGetCount(_storage);
}

- (id)objectForKey:(id)key
{
	return key ? (id)CFDictionaryGetValue(_storage, key) : nil;
}

- (NSEnumerator *)keyEnumerator
{
	return [[(NSDictionary *)_storage allKeys] objectEnumerator];
}

- (void)setObject:(id)object forKey:(id<NSCopying>)key
{
	if (object == nil || key == nil)
		[NSException raise:NSInvalidArgumentException format:@"ICNoCopyDictionary: nil key or object"];
	CFDictionarySetValue(_storage, key, object);
}

- (void)removeObjectForKey:(id)key
{
	if (key)
		CFDictionaryRemoveValue(_storage, key);
}

@end
