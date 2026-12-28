// Prints what a render callback of a converting unit is given: frames, sample time, flags, buffer.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <string.h>
static UInt32 g_bpf;
static OSStatus source(void* r, AudioUnitRenderActionFlags* fl, const AudioTimeStamp* ts, UInt32 bus, UInt32 n, AudioBufferList* io)
{
	(void) r; (void) fl;
	printf("  call bus %u frames %u time %.3f flags 0x%x host %llu rate %.3f buffers %u size %u/%u data %d\n", (unsigned) bus, (unsigned) n, ts->mSampleTime,
		(unsigned) ts->mFlags, (unsigned long long) ts->mHostTime, ts->mRateScalar, (unsigned) io->mNumberBuffers, (unsigned) io->mBuffers[0].mDataByteSize, (unsigned) (n * g_bpf), io->mBuffers[0].mData != NULL);
	for (UInt32 b = 0; b < io->mNumberBuffers; b++) if (io->mBuffers[b].mData) memset(io->mBuffers[b].mData, 0, io->mBuffers[b].mDataByteSize);
	return noErr;
}
static void run(const char* name, OSType type, OSType sub, Float64 rate, UInt32 inCh, UInt32 frames)
{
	static const Float64 times[] = { 1000, 1512, 2024, 9000, 9512, 100, 612, 612 };
	AudioComponentDescription d = { type, sub, kAudioUnitManufacturer_Apple, 0, 0 };
	AudioUnit u = NULL; AudioStreamBasicDescription in = { rate, kAudioFormatLinearPCM, kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked | kAudioFormatFlagIsNonInterleaved, 4, 1, 4, inCh, 32, 0 }, out = in;
	AURenderCallbackStruct cb = { source, NULL };
	out.mSampleRate = 44100; out.mChannelsPerFrame = 2; g_bpf = 4;
	printf("%s, %.0f Hz, %u channels in, %u frames\n", name, rate, (unsigned) inCh, (unsigned) frames);
	AudioComponentInstanceNew(AudioComponentFindNext(NULL, &d), &u);
	AudioUnitSetProperty(u, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &in, sizeof(in));
	AudioUnitSetProperty(u, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Output, 0, &out, sizeof(out));
	AudioUnitSetProperty(u, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &cb, sizeof(cb));
	printf(" init %d\n", (int) AudioUnitInitialize(u));
	for (int i = 0; i < 8; i++)
	{
		static float o[2][1156]; static union { AudioBufferList l; char room[sizeof(AudioBufferList) + sizeof(AudioBuffer)]; } io;
		AudioTimeStamp ts; AudioUnitRenderActionFlags fl = 0;
		memset(&ts, 0, sizeof(ts)); ts.mSampleTime = times[i]; ts.mHostTime = 5000 + i; ts.mFlags = kAudioTimeStampSampleTimeValid | kAudioTimeStampHostTimeValid;
		io.l.mNumberBuffers = 2;
		for (int b = 0; b < 2; b++) { io.l.mBuffers[b].mNumberChannels = 1; io.l.mBuffers[b].mDataByteSize = frames * 4; io.l.mBuffers[b].mData = o[b]; }
		if (i == 7) printf(" reset %d\n", (int) AudioUnitReset(u, kAudioUnitScope_Global, 0));
		printf(" render at %.0f\n", times[i]);
		OSStatus s = AudioUnitRender(u, &fl, &ts, 0, frames, &io.l);
		if (s) printf(" status %d\n", (int) s);
	}
	AudioComponentInstanceDispose(u);
}
int main(void)
{
	const OSType types[2][2] = { { kAudioUnitType_FormatConverter, kAudioUnitSubType_AUConverter }, { kAudioUnitType_Output, kAudioUnitSubType_GenericOutput } };
	for (int k = 0; k < 2; k++)
	{
		const char* n = k ? "generic output" : "converter";
		run(n, types[k][0], types[k][1], 44100, 1, 512);
		run(n, types[k][0], types[k][1], 96000, 2, 512);
		run(n, types[k][0], types[k][1], 22050, 1, 512);
		run(n, types[k][0], types[k][1], 192000, 1, 1156);
	}
	return 0;
}
