/*
 This file is part of Darling.

 Copyright (C) 2026 Darling Developers

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

#import <AVFAudio/AVAudioFile.h>
#import <AVFAudio/AVAudioChannelLayout.h>
#import <AVFAudio/AVAudioPCMBuffer.h>
#import <AVFAudio/AVAudioSettings.h>
#import <AudioToolbox/AudioToolbox.h>
#include <stdlib.h>
#include <string.h>

static BOOL fail(OSStatus status, NSError** outError)
{
	if (outError)
		*outError = [NSError errorWithDomain:NSOSStatusErrorDomain code:status userInfo:nil];
	return NO;
}

// The type of a new file: the settings can name it, else it follows from the extension.
static OSStatus typeForNewFile(NSURL* url, NSDictionary* settings, AudioFileTypeID* type)
{
	NSNumber* named = settings[AVAudioFileTypeKey];
	if (named)
	{
		*type = named.unsignedIntValue;
		return noErr;
	}

	NSString* extension = url.pathExtension.lowercaseString;
	UInt32 types[8];
	UInt32 size = sizeof(types);
	if (extension.length == 0 || AudioFileGetGlobalInfo(kAudioFileGlobalInfo_TypesForExtension, sizeof(extension), &extension,
		&size, types) != noErr || size < sizeof(types[0]))
		return kAudioFileUnsupportedFileTypeError;
	*type = types[0];
	return noErr;
}

// The format that the settings describe, as the file type stores it.
static OSStatus formatForNewFile(NSDictionary* settings, AudioFileTypeID type, AudioStreamBasicDescription* asbd)
{
	AVAudioFormat* format = [[[AVAudioFormat alloc] initWithSettings:settings] autorelease];
	if (!format)
		return kAudioFileUnsupportedDataFormatError;
	*asbd = *format.streamDescription;

	if (asbd->mFormatID != kAudioFormatLinearPCM)
	{
		UInt32 size = sizeof(*asbd);
		return AudioFormatGetProperty(kAudioFormatProperty_FormatInfo, 0, NULL, &size, asbd);
	}

	// A processing format's settings are often passed here, and files hold interleaved samples only.
	if (asbd->mFormatFlags & kAudioFormatFlagIsNonInterleaved)
	{
		asbd->mFormatFlags &= ~kAudioFormatFlagIsNonInterleaved;
		asbd->mBytesPerFrame = asbd->mBytesPerPacket = asbd->mBytesPerFrame * asbd->mChannelsPerFrame;
	}
	// GUESS: settings that leave the byte order open get the one that the file type uses.
	if (!settings[AVLinearPCMIsBigEndianKey] &&
		(type == kAudioFileAIFFType || type == kAudioFileAIFCType || type == kAudioFileNextType))
		asbd->mFormatFlags |= kAudioFormatFlagIsBigEndian;
	// WAVE has unsigned samples if they are 8 bits wide.
	if (type == kAudioFileWAVEType && asbd->mBitsPerChannel == 8)
		asbd->mFormatFlags &= ~kAudioFormatFlagIsSignedInteger;
	return noErr;
}

// The file's channel layout. One or two channels need none.
static AVAudioChannelLayout* layoutOfFile(ExtAudioFileRef file, UInt32 channels)
{
	UInt32 size = 0;
	if (channels <= 2 || ExtAudioFileGetPropertyInfo(file, kExtAudioFileProperty_FileChannelLayout, &size, NULL) != noErr || size == 0)
		return nil;

	AVAudioChannelLayout* result = nil;
	AudioChannelLayout* layout = calloc(1, MAX(size, sizeof(*layout)));
	if (layout && ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileChannelLayout, &size, layout) == noErr)
		result = [AVAudioChannelLayout layoutWithLayout:layout];
	free(layout);
	return result.channelCount == channels ? result : nil;
}

@implementation AVAudioFile

@synthesize url = _url;
@synthesize fileFormat = _fileFormat;
@synthesize processingFormat = _processingFormat;

// Takes over the open file.
- (instancetype)_initWithFile:(ExtAudioFileRef)file
	url:(NSURL*)url
	commonFormat:(AVAudioCommonFormat)common
	interleaved:(BOOL)interleaved
	error:(NSError**)outError
{
	if (!(self = [super init]))
	{
		ExtAudioFileDispose(file);
		return nil;
	}
	_file = file;
	_url = [url copy];

	AudioStreamBasicDescription asbd;
	UInt32 size = sizeof(asbd);
	OSStatus status = ExtAudioFileGetProperty(file, kExtAudioFileProperty_FileDataFormat, &size, &asbd);
	if (status == noErr)
	{
		AVAudioChannelLayout* layout = layoutOfFile(file, asbd.mChannelsPerFrame);
		_fileFormat = [[AVAudioFormat alloc] initWithStreamDescription:&asbd channelLayout:layout];
		_processingFormat = layout
			? [[AVAudioFormat alloc] initWithCommonFormat:common sampleRate:asbd.mSampleRate interleaved:interleaved channelLayout:layout]
			: [[AVAudioFormat alloc] initWithCommonFormat:common sampleRate:asbd.mSampleRate channels:asbd.mChannelsPerFrame interleaved:interleaved];
		status = _fileFormat && _processingFormat
			? ExtAudioFileSetProperty(file, kExtAudioFileProperty_ClientDataFormat, sizeof(asbd), _processingFormat.streamDescription)
			: kAudioFileUnsupportedDataFormatError;
	}
	if (status != noErr)
	{
		fail(status, outError);
		[self release];
		return nil;
	}
	return self;
}

- (instancetype)initForReading:(NSURL*)fileURL error:(NSError**)outError
{
	return [self initForReading:fileURL commonFormat:AVAudioPCMFormatFloat32 interleaved:NO error:outError];
}

- (instancetype)initForReading:(NSURL*)fileURL
	commonFormat:(AVAudioCommonFormat)format
	interleaved:(BOOL)interleaved
	error:(NSError**)outError
{
	ExtAudioFileRef file = NULL;
	OSStatus status = fileURL ? ExtAudioFileOpenURL((CFURLRef) fileURL, &file) : kAudio_ParamError;
	if (status != noErr)
	{
		fail(status, outError);
		[self release];
		return nil;
	}
	return [self _initWithFile:file url:fileURL commonFormat:format interleaved:interleaved error:outError];
}

- (instancetype)initForWriting:(NSURL*)fileURL settings:(NSDictionary<NSString*, id>*)settings error:(NSError**)outError
{
	return [self initForWriting:fileURL settings:settings commonFormat:AVAudioPCMFormatFloat32 interleaved:NO error:outError];
}

- (instancetype)initForWriting:(NSURL*)fileURL
	settings:(NSDictionary<NSString*, id>*)settings
	commonFormat:(AVAudioCommonFormat)format
	interleaved:(BOOL)interleaved
	error:(NSError**)outError
{
	ExtAudioFileRef file = NULL;
	AudioFileTypeID type;
	AudioStreamBasicDescription asbd;
	OSStatus status = fileURL ? typeForNewFile(fileURL, settings, &type) : kAudio_ParamError;
	if (status == noErr)
		status = formatForNewFile(settings, type, &asbd);
	if (status == noErr)
		status = ExtAudioFileCreateWithURL((CFURLRef) fileURL, type, &asbd, NULL, kAudioFileFlags_EraseFile, &file);
	if (status != noErr)
	{
		fail(status, outError);
		[self release];
		return nil;
	}
	return [self _initWithFile:file url:fileURL commonFormat:format interleaved:interleaved error:outError];
}

- (void)dealloc
{
	if (_file)
		ExtAudioFileDispose(_file);
	[_url release];
	[_fileFormat release];
	[_processingFormat release];
	[super dealloc];
}

- (void)close
{
	if (!_file)
		return;
	_closedLength = self.length;
	_closedPosition = self.framePosition;
	ExtAudioFileDispose(_file);
	_file = NULL;
}

- (BOOL)isOpen
{
	return _file != NULL;
}

- (AVAudioFramePosition)length
{
	if (!_file)
		return _closedLength;
	SInt64 frames = 0;
	UInt32 size = sizeof(frames);
	OSStatus status = ExtAudioFileGetProperty(_file, kExtAudioFileProperty_FileLengthFrames, &size, &frames);
	if (status != noErr)
		NSLog(@"AVAudioFile: cannot determine the length of %@ (%d)", _url.lastPathComponent, (int) status);
	return frames;
}

- (AVAudioFramePosition)framePosition
{
	SInt64 position = _closedPosition;
	if (_file)
		ExtAudioFileTell(_file, &position);
	return position;
}

- (void)setFramePosition:(AVAudioFramePosition)position
{
	OSStatus status = _file ? ExtAudioFileSeek(_file, position) : kAudio_FileNotFoundError;
	if (status != noErr)
		NSLog(@"AVAudioFile: cannot move to frame %lld of %@ (%d)", (long long) position, _url.lastPathComponent, (int) status);
}

// GUESS: the pages require a buffer in the processing format and do not say what happens with another one. It is an error here.
- (OSStatus)_checkBuffer:(const AVAudioPCMBuffer*)buffer
{
	if (!_file)
		return kAudio_FileNotFoundError;
	const AudioStreamBasicDescription* asbd = buffer.format.streamDescription;
	if (!asbd || memcmp(asbd, _processingFormat.streamDescription, sizeof(*asbd)) != 0)
		return kAudio_ParamError;
	return noErr;
}

- (BOOL)readIntoBuffer:(AVAudioPCMBuffer*)buffer error:(NSError**)outError
{
	return [self readIntoBuffer:buffer frameCount:buffer.frameCapacity error:outError];
}

// GUESS: the pages do not describe a read at the end of the file. It succeeds with a frame length of 0.
- (BOOL)readIntoBuffer:(AVAudioPCMBuffer*)buffer frameCount:(AVAudioFrameCount)frames error:(NSError**)outError
{
	OSStatus status = [self _checkBuffer:buffer];
	if (status == noErr && frames > buffer.frameCapacity)
		status = kAudio_ParamError;
	if (status != noErr)
		return fail(status, outError);

	// The frame length sets the byte sizes in the list, which limit what is read.
	buffer.frameLength = frames;
	UInt32 count = frames;
	status = ExtAudioFileRead(_file, &count, (AudioBufferList*) buffer.audioBufferList);
	buffer.frameLength = status == noErr ? count : 0;
	return status == noErr ? YES : fail(status, outError);
}

- (BOOL)writeFromBuffer:(const AVAudioPCMBuffer*)buffer error:(NSError**)outError
{
	OSStatus status = [self _checkBuffer:buffer];
	if (status == noErr)
		status = ExtAudioFileWrite(_file, buffer.frameLength, buffer.audioBufferList);
	return status == noErr ? YES : fail(status, outError);
}

@end
