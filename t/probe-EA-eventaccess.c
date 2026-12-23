// CFLAGS: -framework ApplicationServices -framework IOKit
// What do the event access functions answer, and does a posted event arrive without the right?
// Two runs, because a post or a tap may itself raise a permission prompt:
//   probe            preflight, post, listen only tap
//   probe request    preflight, the two Request functions, preflight again
#include <ApplicationServices/ApplicationServices.h>
#include <IOKit/hidsystem/IOHIDLib.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

#define KEY 80 /* F19: nothing is bound to it by default */

static int tapped;

static CGEventRef seen(CGEventTapProxy proxy, CGEventType type, CGEventRef event, void *info)
{
	if ((type == kCGEventKeyDown || type == kCGEventKeyUp) && CGEventGetIntegerValueField(event, kCGKeyboardEventKeycode) == KEY)
		tapped++;
	return event;
}

static void ask(const char *when)
{
	printf("Q: %s: preflight post = %d\n", when, CGPreflightPostEventAccess());
	printf("Q: %s: preflight listen = %d\n", when, CGPreflightListenEventAccess());
	printf("Q: %s: AXIsProcessTrusted = %d\n", when, (int)AXIsProcessTrusted());
	printf("Q: %s: IOHIDCheckAccess post = %d\n", when, (int)IOHIDCheckAccess(kIOHIDRequestTypePostEvent));
	printf("Q: %s: IOHIDCheckAccess listen = %d\n", when, (int)IOHIDCheckAccess(kIOHIDRequestTypeListenEvent));
}

static void post(void)
{
	CGEventSourceStateID state = kCGEventSourceStateCombinedSessionState;
	uint32_t before = CGEventSourceCounterForEventType(state, kCGEventKeyDown);
	CGEventRef down = CGEventCreateKeyboardEvent(NULL, KEY, true);
	CGEventRef up = CGEventCreateKeyboardEvent(NULL, KEY, false);

	printf("Q: events created = %d %d\n", down != NULL, up != NULL);
	if (!down || !up)
		return;
	CGEventPost(kCGSessionEventTap, down);
	usleep(200000);
	printf("Q: posted key is down = %d\n", (int)CGEventSourceKeyState(state, KEY));
	CGEventPost(kCGSessionEventTap, up);
	usleep(200000);
	printf("Q: key down counter grew by = %u\n", CGEventSourceCounterForEventType(state, kCGEventKeyDown) - before);
	CFRelease(down);
	CFRelease(up);
}

int main(int argc, char **argv)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	/* replaces the alarm of the caller (60 s): stay below it, also when a prompt blocks */
	alarm(50);

	ask("first");

	if (argc > 1 && strcmp(argv[1], "request") == 0) {
		/* these may show a dialog, and may not return */
		printf("Q: request post ...\n");
		printf("Q: request post = %d\n", CGRequestPostEventAccess());
		printf("Q: request listen ...\n");
		printf("Q: request listen = %d\n", CGRequestListenEventAccess());
		ask("after the requests");
		return 0;
	}

	post();

	printf("Q: creating a listen only tap ...\n");
	CFMachPortRef tap = CGEventTapCreate(kCGSessionEventTap, kCGTailAppendEventTap, kCGEventTapOptionListenOnly,
		CGEventMaskBit(kCGEventKeyDown) | CGEventMaskBit(kCGEventKeyUp), seen, NULL);
	printf("Q: listen only tap created = %d\n", tap != NULL);
	if (tap) {
		CFRunLoopSourceRef source = CFMachPortCreateRunLoopSource(NULL, tap, 0);
		CFRunLoopAddSource(CFRunLoopGetCurrent(), source, kCFRunLoopCommonModes);
		post();
		CFRunLoopRunInMode(kCFRunLoopDefaultMode, 1.0, false);
		printf("Q: the tap saw posted events = %d\n", tapped);
	}
	return 0;
}
