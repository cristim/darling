// A render callback of a unit that converts is given a buffer of the size asked for and may write
// into it. It is never asked for more than MaximumFramesPerSlice, and each call has its own time.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <string.h>

static int g_failures;
static const char* g_case;

#define CHECK_EQ(a, b) do { long _a = (long)(a), _b = (long)(b); if (_a != _b) { printf("FAIL %s, line %d: %s == %ld, expected %ld\n", g_case, __LINE__, #a, _a, _b); g_failures++; } } while (0)

enum { kMaxRender = 2048, kRenders = 4 };

static UInt32 g_limit, g_total;
static int g_calls;	// in the current render
static Float64 g_next;	// the sample time that would follow the previous call

static OSStatus source(void* refCon, AudioUnitRenderActionFlags* flags, const AudioTimeStamp* ts, UInt32 bus, UInt32 frames, AudioBufferList* io)
{
	(void) refCon; (void) flags; (void) bus;
	float* p = (float*) io->mBuffers[0].mData;

	if (!p || io->mBuffers[0].mDataByteSize != frames * sizeof(float))
	{
		printf("FAIL %s: callback given mData %p, %u bytes for %u frames\n", g_case, (void*) p, (unsigned) io->mBuffers[0].mDataByteSize, (unsigned) frames);
		g_failures++;
		return -50;
	}
	if (g_limit && frames > g_limit)
	{
		printf("FAIL %s: asked for %u frames, limit %u\n", g_case, (unsigned) frames, (unsigned) g_limit);
		g_failures++;
	}
	if (g_calls && ts->mSampleTime != g_next)
	{
		printf("FAIL %s: sample time %.0f in the same render, expected %.0f\n", g_case, ts->mSampleTime, g_next);
		g_failures++;
	}
	// Between renders of a rate conversion it is only reported
	else if (!g_calls && g_limit && g_total && ts->mSampleTime != g_next)
		printf("INFO %s: a render starts at sample time %.0f, the previous one ended at %.0f\n", g_case, ts->mSampleTime, g_next);

	for (UInt32 i = 0; i < frames; i++)
		p[i] = (float) ((ts->mSampleTime + i) / 10000.0);
	g_calls++;
	g_total += frames;
	g_next = ts->mSampleTime + frames;
	return noErr;
}

// Renders and, without a rate conversion, checks that the output continues the ramp
static void render(AudioUnit u, UInt32 frames, Float64 sampleTime, int ramp)
{
	static float out[2][kMaxRender];
	// AudioBufferList declares room for one buffer; the union adds the second
	static union { AudioBufferList list; char room[sizeof(AudioBufferList) + sizeof(AudioBuffer)]; } io;
	AudioUnitRenderActionFlags flags = 0;
	AudioTimeStamp ts;

	memset(&ts, 0, sizeof(ts));
	ts.mFlags = kAudioTimeStampSampleTimeValid;
	ts.mSampleTime = sampleTime;
	io.list.mNumberBuffers = 2;
	for (UInt32 b = 0; b < 2; b++)
	{
		memset(out[b], 0, sizeof(out[b]));
		io.list.mBuffers[b].mNumberChannels = 1;
		io.list.mBuffers[b].mDataByteSize = frames * sizeof(float);
		io.list.mBuffers[b].mData = out[b];
	}

	g_calls = 0;
	CHECK_EQ(AudioUnitRender(u, &flags, &ts, 0, frames, &io.list), noErr);
	CHECK_EQ(g_calls > 0, 1);
	for (UInt32 b = 0; ramp && b < 2; b++)
	{
		const float* p = (const float*) io.list.mBuffers[b].mData;
		for (UInt32 i = 0; i < frames; i++)
		{
			const float expected = (float) ((sampleTime + i) / 10000.0);
			if (p[i] < expected - 1e-6f || p[i] > expected + 1e-6f)
			{
				// What the unit puts into the second channel of a mono source is only reported
				printf("%s %s, sample time %.0f: buffer %u, sample %u == %f, expected %f\n", b ? "INFO" : "FAIL", g_case, sampleTime, (unsigned) b, (unsigned) i, p[i], expected);
				g_failures += !b;
				break;
			}
		}
	}
}

// maxFrames 0 leaves the default; it is set after the callback and before the unit is initialized
static void test(const char* name, OSType type, OSType subType, Float64 inputRate, UInt32 maxFrames, UInt32 frames)
{
	AudioComponentDescription d = { type, subType, kAudioUnitManufacturer_Apple, 0, 0 };
	AudioComponent c = AudioComponentFindNext(NULL, &d);
	AudioUnit u = NULL;
	AudioStreamBasicDescription in, out;
	AURenderCallbackStruct cb = { source, NULL };
	const int resampled = inputRate != 44100;

	g_case = name;
	g_limit = resampled ? maxFrames : 0;
	g_total = 0;
	CHECK_EQ(c != NULL, 1);
	if (!c)
		return;
	CHECK_EQ(AudioComponentInstanceNew(c, &u), noErr);
	if (!u)
		return;

	memset(&in, 0, sizeof(in));
	in.mSampleRate = inputRate;
	in.mFormatID = kAudioFormatLinearPCM;
	in.mFormatFlags = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked;
	in.mChannelsPerFrame = 1;
	in.mBitsPerChannel = 32;
	in.mFramesPerPacket = 1;
	in.mBytesPerFrame = in.mBytesPerPacket = 4;
	out = in;
	out.mSampleRate = 44100;
	out.mFormatFlags |= kAudioFormatFlagIsNonInterleaved;
	out.mChannelsPerFrame = 2;

	CHECK_EQ(AudioUnitSetProperty(u, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &in, sizeof(in)), noErr);
	CHECK_EQ(AudioUnitSetProperty(u, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Output, 0, &out, sizeof(out)), noErr);
	CHECK_EQ(AudioUnitSetProperty(u, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &cb, sizeof(cb)), noErr);
	if (maxFrames)
		CHECK_EQ(AudioUnitSetProperty(u, kAudioUnitProperty_MaximumFramesPerSlice, kAudioUnitScope_Global, 0, &maxFrames, sizeof(maxFrames)), noErr);
	OSStatus status = AudioUnitInitialize(u);
	CHECK_EQ(status, noErr);
	if (status != noErr)
	{
		AudioComponentInstanceDispose(u);
		return;
	}

	for (int i = 0; i < kRenders; i++)
		render(u, frames, (Float64) i * frames, !resampled);
	if (resampled)
		CHECK_EQ(g_total > kRenders * frames, 1);

	AudioUnitUninitialize(u);
	AudioComponentInstanceDispose(u);
}

int main(void)
{
	const OSType converterType = kAudioUnitType_FormatConverter, converter = kAudioUnitSubType_AUConverter;
	const OSType outputType = kAudioUnitType_Output, generic = kAudioUnitSubType_GenericOutput;

	test("converter, same rate", converterType, converter, 44100, 0, 512);
	test("converter, resampled", converterType, converter, 96000, 512, 512);
	test("converter, raised slice", converterType, converter, 44100, 4096, kMaxRender);
	test("generic output, same rate", outputType, generic, 44100, 0, 512);
	test("generic output, resampled", outputType, generic, 96000, 512, 512);
	test("generic output, raised slice", outputType, generic, 44100, 4096, kMaxRender);

	if (!g_failures)
		printf("PASS\n");
	return g_failures != 0;
}
