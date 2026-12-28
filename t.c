// A render callback that points mData at its own larger buffer, with mDataByteSize for all of it,
// gives no more than the frames asked for: the excess must not be played by later renders.
#include <AudioToolbox/AudioToolbox.h>
#include <stdio.h>
#include <string.h>

static int g_failures;
static const char* g_case;

#define CHECK_EQ(a, b) do { long _a = (long)(a), _b = (long)(b); if (_a != _b) { printf("FAIL %s, line %d: %s == %ld, expected %ld\n", g_case, __LINE__, #a, _a, _b); g_failures++; } } while (0)

enum { kBufferFrames = 4096, kFrames = 512, kRenders = 4 };

static float g_buffer[kBufferFrames];
static UInt32 g_give;
static int g_calls;

// The value of a sample identifies the call that wrote it
static float value_of(int call)
{
	return 0.1f * call;
}

static OSStatus source(void* refCon, AudioUnitRenderActionFlags* flags, const AudioTimeStamp* ts, UInt32 bus, UInt32 frames, AudioBufferList* io)
{
	(void) refCon; (void) flags; (void) ts; (void) bus; (void) frames;
	g_calls++;
	for (UInt32 i = 0; i < kBufferFrames; i++)
		g_buffer[i] = value_of(g_calls);
	io->mBuffers[0].mData = g_buffer;
	io->mBuffers[0].mDataByteSize = g_give * sizeof(float);
	return noErr;
}

static void render(AudioUnit u, Float64 sampleTime)
{
	static float out[2][kFrames];
	// AudioBufferList declares room for one buffer; the union adds the second
	static union { AudioBufferList list; char room[sizeof(AudioBufferList) + sizeof(AudioBuffer)]; } io;
	AudioUnitRenderActionFlags flags = 0;
	AudioTimeStamp ts;
	int calls = g_calls;

	memset(&ts, 0, sizeof(ts));
	ts.mFlags = kAudioTimeStampSampleTimeValid;
	ts.mSampleTime = sampleTime;
	io.list.mNumberBuffers = 2;
	for (UInt32 b = 0; b < 2; b++)
	{
		for (UInt32 i = 0; i < kFrames; i++)
			out[b][i] = -1.0f;
		io.list.mBuffers[b].mNumberChannels = 1;
		io.list.mBuffers[b].mDataByteSize = sizeof(out[b]);
		io.list.mBuffers[b].mData = out[b];
	}

	CHECK_EQ(AudioUnitRender(u, &flags, &ts, 0, kFrames, &io.list), noErr);
	CHECK_EQ(g_calls - calls, 1);

	const float expected = value_of(calls + 1);
	for (UInt32 b = 0; b < 2; b++)
	{
		CHECK_EQ(io.list.mBuffers[b].mDataByteSize, sizeof(out[b]));

		const float* p = (const float*) io.list.mBuffers[b].mData;
		for (UInt32 i = 0; i < kFrames && i < io.list.mBuffers[b].mDataByteSize / sizeof(float); i++)
		{
			if (p[i] < expected - 1e-4f || p[i] > expected + 1e-4f)
			{
				printf("FAIL %s, sample time %.0f: buffer %u, sample %u == %f, expected %f\n", g_case, sampleTime, (unsigned) b, (unsigned) i, p[i], expected);
				g_failures++;
				break;
			}
		}
	}
}

static void test(const char* name, OSType type, OSType subType, UInt32 give, int reset)
{
	AudioComponentDescription d = { type, subType, kAudioUnitManufacturer_Apple, 0, 0 };
	AudioComponent c = AudioComponentFindNext(NULL, &d);
	AudioUnit u = NULL;
	AudioStreamBasicDescription in, out;
	AURenderCallbackStruct cb = { source, NULL };

	g_case = name;
	g_give = give;
	g_calls = 0;
	CHECK_EQ(c != NULL, 1);
	if (!c)
		return;
	CHECK_EQ(AudioComponentInstanceNew(c, &u), noErr);
	if (!u)
		return;

	memset(&in, 0, sizeof(in));
	in.mSampleRate = 44100;
	in.mFormatID = kAudioFormatLinearPCM;
	in.mFormatFlags = kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked;
	in.mChannelsPerFrame = 1;
	in.mBitsPerChannel = 32;
	in.mFramesPerPacket = 1;
	in.mBytesPerFrame = in.mBytesPerPacket = 4;
	out = in;
	out.mFormatFlags |= kAudioFormatFlagIsNonInterleaved;
	out.mChannelsPerFrame = 2;

	CHECK_EQ(AudioUnitSetProperty(u, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Input, 0, &in, sizeof(in)), noErr);
	CHECK_EQ(AudioUnitSetProperty(u, kAudioUnitProperty_StreamFormat, kAudioUnitScope_Output, 0, &out, sizeof(out)), noErr);
	CHECK_EQ(AudioUnitSetProperty(u, kAudioUnitProperty_SetRenderCallback, kAudioUnitScope_Input, 0, &cb, sizeof(cb)), noErr);
	OSStatus status = AudioUnitInitialize(u);
	CHECK_EQ(status, noErr);
	if (status != noErr)
	{
		AudioComponentInstanceDispose(u);
		return;
	}

	for (int i = 0; i < kRenders; i++)
	{
		if (reset && i)
			CHECK_EQ(AudioUnitReset(u, kAudioUnitScope_Global, 0), noErr);
		render(u, (Float64) i * kFrames);
	}

	AudioUnitUninitialize(u);
	AudioComponentInstanceDispose(u);
}

int main(void)
{
	const OSType converterType = kAudioUnitType_FormatConverter, converter = kAudioUnitSubType_AUConverter;
	const OSType outputType = kAudioUnitType_Output, generic = kAudioUnitSubType_GenericOutput;

	test("converter, surplus", converterType, converter, kBufferFrames, 0);
	test("converter, exact", converterType, converter, kFrames, 0);
	test("converter, reset", converterType, converter, kBufferFrames, 1);
	test("generic output, surplus", outputType, generic, kBufferFrames, 0);
	test("generic output, exact", outputType, generic, kFrames, 0);
	test("generic output, reset", outputType, generic, kBufferFrames, 1);

	if (!g_failures)
		printf("PASS\n");
	return g_failures != 0;
}
