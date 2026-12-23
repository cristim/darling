// CFLAGS: -framework CoreAudio
// What Stop, Destroy and Start answer for a plain IOProc's ID that is destroyed or not running.
// Public API only, default output device, silence only. Each question has an ID of its own; the
// riskiest is last.
#include <CoreAudio/CoreAudio.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static AudioDeviceID g_device;
static volatile int g_calls;

static void onAlarm(int sig)
{
	(void) sig;
	static const char message[] = "TIMEOUT: the case above hung\n";
	write(1, message, sizeof(message) - 1);
	_exit(2);
}

static OSStatus silence(AudioObjectID device, const AudioTimeStamp* now, const AudioBufferList* input,
	const AudioTimeStamp* inputTime, AudioBufferList* output, const AudioTimeStamp* outputTime, void* data)
{
	for (UInt32 i = 0; output != NULL && i < output->mNumberBuffers; i++)
	{
		if (output->mBuffers[i].mData != NULL)
			memset(output->mBuffers[i].mData, 0, output->mBuffers[i].mDataByteSize);
	}
	__sync_fetch_and_add(&g_calls, 1);
	return noErr;
}

static void show(const char* what, OSStatus status)
{
	printf("  %s: %d (0x%x), calls so far %d\n", what, (int) status, (unsigned) status, g_calls);
}

static AudioDeviceIOProcID begin(const char* question)
{
	AudioDeviceIOProcID id = NULL;
	printf("== %s\n", question);
	alarm(20);
	g_calls = 0;
	show("create", AudioDeviceCreateIOProcID(g_device, silence, NULL, &id));
	printf("  ID %p\n", (void*) id);
	if (id == NULL)
		_exit(1);
	return id;
}

static void startAndStop(AudioDeviceIOProcID id)
{
	show("start", AudioDeviceStart(g_device, id));
	usleep(300000);
	show("first stop", AudioDeviceStop(g_device, id));
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	signal(SIGALRM, onAlarm);
	alarm(20);

	UInt32 size = sizeof(g_device);
	AudioObjectPropertyAddress address = { kAudioHardwarePropertyDefaultOutputDevice,
		kAudioObjectPropertyScopeGlobal, kAudioObjectPropertyElementMain };
	OSStatus status = AudioObjectGetPropertyData(kAudioObjectSystemObject, &address, 0, NULL, &size, &g_device);
	printf("default output=%u (status %d)\n", (unsigned) g_device, (int) status);
	if (status != noErr || g_device == kAudioObjectUnknown)
		return 0;

	AudioDeviceIOProcID id = begin("Stop of an ID never started");
	show("stop", AudioDeviceStop(g_device, id));
	show("destroy", AudioDeviceDestroyIOProcID(g_device, id));

	id = begin("a second Stop after a first");
	startAndStop(id);
	show("second stop", AudioDeviceStop(g_device, id));
	show("destroy", AudioDeviceDestroyIOProcID(g_device, id));

	id = begin("Stop after Destroy");
	startAndStop(id);
	show("destroy", AudioDeviceDestroyIOProcID(g_device, id));
	show("stop after destroy", AudioDeviceStop(g_device, id));

	id = begin("Destroy after Destroy");
	startAndStop(id);
	show("destroy", AudioDeviceDestroyIOProcID(g_device, id));
	show("destroy again", AudioDeviceDestroyIOProcID(g_device, id));

	id = begin("Start after Destroy");
	show("destroy", AudioDeviceDestroyIOProcID(g_device, id));
	g_calls = 0;
	show("start after destroy", AudioDeviceStart(g_device, id));
	usleep(300000);
	printf("  calls 0.3 s later: %d\n", g_calls);
	show("stop", AudioDeviceStop(g_device, id));
	printf("end\n");
	return 0;
}
