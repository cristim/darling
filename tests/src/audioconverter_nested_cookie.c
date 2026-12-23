// CFLAGS: -framework AudioToolbox -framework CoreFoundation
// Copyright (C) 2026 Lubos Dolezel
//
// An AAC magic cookie of 200000 ES_Descriptors (ISO/IEC 14496-1), each inside the one before, set on an AudioConverter.
// The cookie describes nothing, so any status will do: what is checked is that the call returns. The thread that makes
// it has a stack of 512 KB, too little for one stack frame per descriptor. Exits with 77 where Darling has no host
// FFmpeg libraries.
#include <AudioToolbox/AudioToolbox.h>
#include <pthread.h>
#include <stdio.h>
#include <stdlib.h>
#include <unistd.h>

#define DEPTH 200000
#define LEVEL 8 // the tag, four bytes of length, ES_ID and flags

struct job {
	AudioConverterRef converter;
	const unsigned char* cookie;
	OSStatus status;
};

static void* set_cookie(void* argument)
{
	struct job* job = argument;
	job->status = AudioConverterSetProperty(job->converter, kAudioConverterDecompressionMagicCookie, DEPTH * LEVEL,
		job->cookie);
	return NULL;
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(60);

	AudioStreamBasicDescription aac = { 44100, kAudioFormatMPEG4AAC, 0, 0, 1024, 0, 2, 0, 0 };
	AudioStreamBasicDescription pcm = { 44100, kAudioFormatLinearPCM,
		kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked, 8, 1, 8, 2, 32, 0 };
	struct job job = { NULL, NULL, noErr };

	OSStatus status = AudioConverterNew(&aac, &pcm, &job.converter);
	if (status == kAudioConverterErr_FormatNotSupported)
	{
		printf("SKIP: no host FFmpeg\n");
		return 77;
	}
	if (status != noErr)
	{
		printf("FAIL: AudioConverterNew: %d\n", (int) status);
		return 1;
	}

	unsigned char* cookie = calloc(DEPTH, LEVEL);
	pthread_attr_t attributes;
	pthread_t thread;
	if (!cookie || pthread_attr_init(&attributes) || pthread_attr_setstacksize(&attributes, 512 * 1024))
		return 1;
	for (unsigned i = 0; i < DEPTH; i++)
	{
		unsigned char* p = cookie + i * LEVEL;
		const unsigned length = (DEPTH - i) * LEVEL - 5;
		p[0] = 0x03;
		p[1] = 0x80 | (length >> 21);
		p[2] = 0x80 | (length >> 14);
		p[3] = 0x80 | (length >> 7);
		p[4] = length & 0x7f;
	}
	job.cookie = cookie;
	if (pthread_create(&thread, &attributes, set_cookie, &job) || pthread_join(thread, NULL))
		return 1;

	printf("PASS: AudioConverterSetProperty returned %d\n", (int) job.status);
	AudioConverterDispose(job.converter);
	pthread_attr_destroy(&attributes);
	free(cookie);
	return 0;
}
