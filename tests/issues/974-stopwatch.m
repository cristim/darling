// CFLAGS: -framework Cocoa
// darlinghq/darling#974: the Start button of a stopwatch does not always start it. The program is the reporter's, in
// [NSApp run]; a second thread clicks through the X server (XTEST), so the clicks arrive as a user's do.
// Exit code: 0 not reproduced, 1 reproduced, 3 cannot tell.
#import <Cocoa/Cocoa.h>
#include <pthread.h>
#include <stdint.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/socket.h>
#include <sys/un.h>
#include <unistd.h>

static volatile int counter, running;
static int labelX, labelY, buttonX, buttonY; // on the screen, from its top left corner

@interface Window : NSWindow {
	NSTextField *label;
	NSButton *button;
	NSTimer *timer;
}
@end

@implementation Window
- (instancetype)init {
	label = [[[NSTextField alloc] initWithFrame:NSMakeRect(10, 50, 210, 70)] autorelease];
	[label setStringValue:[NSString stringWithFormat:@"%.1f", (float) counter / 10]];
	[label setBezeled:NO];
	[label setDrawsBackground:NO];
	[label setEditable:NO];
	[label setSelectable:NO];
	[label setTextColor:[NSColor colorWithDeviceRed:0.117 green:0.565 blue:1.0 alpha:1.0]];
	[label setFont:[NSFont systemFontOfSize:48]];

	button = [[[NSButton alloc] initWithFrame:NSMakeRect(10, 10, 90, 32)] autorelease];
	[button setAction:@selector(onButtonClick:)];
	[button setBezelStyle:NSBezelStyleRounded];
	[button setTitle:@"Start"];

	[super initWithContentRect:NSMakeRect(100, 100, 230, 130)
	                 styleMask:NSWindowStyleMaskTitled | NSWindowStyleMaskClosable | NSWindowStyleMaskMiniaturizable | NSWindowStyleMaskResizable
	                   backing:NSBackingStoreBuffered defer:NO];
	[self setTitle:@"Label Example"];
	[[self contentView] addSubview:label];
	[[self contentView] addSubview:button];
	[self setIsVisible:YES];
	return self;
}

- (void)onButtonClick:(id)sender {
	if ([[button title] isEqual:@"Start"]) {
		timer = [NSTimer timerWithTimeInterval:0.1f target:self selector:@selector(onTimerTick:) userInfo:self repeats:YES];
		[[NSRunLoop mainRunLoop] addTimer:timer forMode:NSDefaultRunLoopMode];
		[button setTitle:@"Stop"];
		running = 1;
	} else {
		[timer invalidate];
		[button setTitle:@"Start"];
		running = 0;
	}
}

- (void)onTimerTick:(NSTimer *)sender {
	[label setStringValue:[NSString stringWithFormat:@"%.1f", (float) ++counter / 10]];
}

- (void)findPlaces {
	CGFloat top = NSMaxY([[[NSScreen screens] objectAtIndex:0] frame]);
	NSRect place = [self convertRectToScreen:[label convertRect:[label bounds] toView:nil]];
	labelX = NSMinX(place);
	labelY = top - NSMaxY(place);
	place = [self convertRectToScreen:[button convertRect:[button bounds] toView:nil]];
	buttonX = NSMidX(place);
	buttonY = top - NSMidY(place);
}
@end

static int x = -1;
static uint32_t root;
static uint8_t xtest;

static int receive(void *data, size_t size) {
	for (size_t got = 0; got < size;) {
		ssize_t n = read(x, (char *) data + got, size - got);
		if (n <= 0)
			return 0;
		got += n;
	}
	return 1;
}

// Reads one reply; extra gets at most size bytes of what follows its first 32.
static int reply(uint8_t head[32], void *extra, size_t size) {
	do {
		if (!receive(head, 32))
			return 0;
	} while (head[0] > 1);
	if (head[0] == 0)
		return 0;
	uint32_t words;
	memcpy(&words, head + 4, 4);
	size_t length = (size_t) words * 4;
	char *data = malloc(length + 1);
	int ok = receive(data, length);
	memcpy(extra, data, length < size ? length : size);
	free(data);
	return ok && length >= size;
}

static int connectX(void) {
	const char *display = getenv("DISPLAY");
	const char *number = display ? strchr(display, ':') : NULL;
	if (!number)
		return 0;
	const char *places[] = { "/Volumes/SystemRoot/tmp/.X11-unix/X", "/tmp/.X11-unix/X" };
	for (int i = 0; i < 2; i++) {
		struct sockaddr_un address = { .sun_family = AF_UNIX };
		snprintf(address.sun_path, sizeof(address.sun_path), "%s%d", places[i], atoi(number + 1));
		x = socket(AF_UNIX, SOCK_STREAM, 0);
		if (connect(x, (struct sockaddr *) &address, sizeof(address)) == 0)
			break;
		close(x);
		x = -1;
	}
	if (x < 0)
		return 0;
	const uint16_t hello[6] = { 0x6c, 11 };
	uint16_t head[4];
	uint8_t body[65536];
	if (write(x, hello, 12) != 12 || !receive(head, 8) || (head[0] & 0xff) != 1 || head[3] * 4 > (int) sizeof(body) || !receive(body, head[3] * 4))
		return 0;
	uint16_t vendor;
	memcpy(&vendor, body + 16, 2);
	memcpy(&root, body + 32 + (vendor + 3) / 4 * 4 + 8 * body[21], 4);
	const uint8_t query[16] = { 98, 0, 4, 0, 5, 0, 0, 0, 'X', 'T', 'E', 'S', 'T' };
	uint8_t answer[32];
	if (write(x, query, 16) != 16 || !reply(answer, NULL, 0) || !answer[8])
		return 0;
	xtest = answer[9];
	return 1;
}

static void input(uint8_t type, uint8_t detail, int16_t px, int16_t py) {
	uint8_t request[36] = { xtest, 2, 9, 0, type, detail };
	memcpy(request + 12, &root, 4);
	memcpy(request + 24, &px, 2);
	memcpy(request + 26, &py, 2);
	write(x, request, 36);
	usleep(20000);
}

static void click(void) {
	input(6, 0, buttonX, buttonY); // motion
	input(4, 1, 0, 0);             // press
	input(5, 1, 0, 0);             // release
}

enum { kWidth = 210, kHeight = 70 };

static int picture(uint32_t *pixels) {
	struct { uint8_t op, format; uint16_t length; uint32_t window; int16_t x, y; uint16_t w, h; uint32_t planes; }
		request = { 73, 2, 5, root, labelX, labelY, kWidth, kHeight, 0xffffffff };
	uint8_t head[32];
	return write(x, &request, 20) == 20 && reply(head, pixels, kWidth * kHeight * 4);
}

static int varied(const uint32_t *pixels) {
	for (int i = 1; i < kWidth * kHeight; i++)
		if (pixels[i] != pixels[0])
			return 1;
	return 0;
}

static void finish(int code, const char *verdict) {
	printf("RESULT 974: %s\n", verdict);
	fflush(stdout);
	_exit(code);
}

static int waitFor(int state) {
	for (int i = 0; i < 40 && running != state; i++)
		usleep(50000);
	return running == state;
}

static void *user(void *unused) {
	static uint32_t before[kWidth * kHeight], after[kWidth * kHeight];
	sleep(3);
	if (!connectX())
		finish(3, "cannot tell: no X server with XTEST");
	int noTicks = 0, notDrawn = 0, notStopped = 0, round = 0;
	// Ends at the first click that does not arrive in time: from there on the clicks and the button may be out of step.
	for (; round < 40 && noTicks + notDrawn < 5; round++) {
		int start = counter;
		if (!picture(before))
			finish(3, "cannot tell: the screen cannot be read");
		if (!varied(before))
			finish(3, "cannot tell: the label is not visible");
		click();
		if (!waitFor(1))
			break;
		for (int j = 0; j < 30 && counter < start + 3; j++)
			usleep(100000);
		int ticks = counter - start, changed = 0;
		for (int j = 0; j < 30 && ticks >= 3 && !changed; j++) {
			usleep(100000);
			if (!picture(after))
				finish(3, "cannot tell: the screen cannot be read");
			changed = memcmp(before, after, sizeof(before)) != 0;
		}
		// A round counts only if its second click arrives too.
		click();
		if (!waitFor(0))
			break;
		usleep(200000);
		int stopped = counter;
		usleep(300000);
		notStopped += counter != stopped;
		if (ticks < 3)
			noTicks++;
		else if (!changed)
			notDrawn++;
	}
	printf("%d complete rounds: %d without three ticks in 3 s, %d not drawn, %d not stopped (not in the report)\n", round, noTicks, notDrawn, notStopped);
	if (noTicks || notDrawn)
		finish(1, "reproduced: a started stopwatch stands still");
	if (round < 40)
		finish(3, "cannot tell: a click did not arrive in 2 s, by the test or by Darling");
	finish(0, "not reproduced");
	return NULL;
}

int main(int argc, char *argv[]) {
	NSAutoreleasePool *pool = [NSAutoreleasePool new];
	[NSApplication sharedApplication];
	Window *window = [[[Window alloc] init] autorelease];
	[window makeMainWindow];
	[window findPlaces];
	printf("button at %d,%d label at %d,%d\n", buttonX, buttonY, labelX, labelY);
	fflush(stdout);
	pthread_t thread;
	pthread_create(&thread, NULL, user, NULL);
	[NSApp run];
	[pool drain];
	return 3;
}
