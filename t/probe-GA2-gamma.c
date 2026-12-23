// CFLAGS: -framework CoreGraphics -framework CoreFoundation
// What do the gamma getters answer and write for a display that does not exist, and for small tables
// of the main display? Exported API only. Only reads: nothing is set, nothing to restore.
#include <CoreGraphics/CoreGraphics.h>
#include <stdio.h>
#include <unistd.h>

#define SLOTS 1024

static CGGammaValue red[SLOTS], green[SLOTS], blue[SLOTS];

#define SAY(...) do { printf(__VA_ARGS__); fflush(stdout); } while (0)

/* how many entries lost the sentinel, and the index of the last one (-1: none) */
static void written(const char *name, const CGGammaValue *table)
{
	int changed = 0, last = -1;
	for (int i = 0; i < SLOTS; i++)
		if (table[i] != -1.0f) {
			changed++;
			last = i;
		}
	SAY("Q:   %s: written %d, last index %d, [0]=%f [1]=%f\n", name, changed, last, table[0], table[1]);
}

static void table(const char *what, CGDirectDisplayID id, uint32_t room)
{
	uint32_t count = 12345;
	for (int i = 0; i < SLOTS; i++)
		red[i] = green[i] = blue[i] = -1.0f;
	SAY("Q: table %s room %u ...\n", what, room);
	CGError error = CGGetDisplayTransferByTable(id, room, red, green, blue, &count);
	SAY("Q: table %s room %u: status %d, count %u (sentinel 12345)\n", what, room, (int)error, count);
	written("red", red);
	written("green", green);
	written("blue", blue);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	CGDirectDisplayID list[32], unknown = 0xdeadbeefu, mainDisplay = CGMainDisplayID();
	uint32_t n = 0;
	CGError error = CGGetActiveDisplayList(32, list, &n);
	int listed = 0;
	for (uint32_t i = 0; i < n && i < 32; i++) {
		SAY("Q: active display %u = 0x%x\n", i, list[i]);
		if (list[i] == unknown)
			listed = 1;
	}
	SAY("Q: active list status %d, count %u; 0x%x is in it = %d; main = 0x%x\n", (int)error, n, unknown, listed, mainDisplay);
	if (error != kCGErrorSuccess || listed)
		return 1;

	table("unknown", unknown, 256);

	float v[9];
	for (int i = 0; i < 9; i++)
		v[i] = -1.0f;
	SAY("Q: formula unknown ...\n");
	error = CGGetDisplayTransferByFormula(unknown, &v[0], &v[1], &v[2], &v[3], &v[4], &v[5], &v[6], &v[7], &v[8]);
	SAY("Q: formula unknown: status %d, values (sentinel -1) %f %f %f / %f %f %f / %f %f %f\n", (int)error,
		v[0], v[1], v[2], v[3], v[4], v[5], v[6], v[7], v[8]);

	SAY("Q: capacity unknown ...\n");
	SAY("Q: capacity unknown = %u\n", CGDisplayGammaTableCapacity(unknown));

	table("main", mainDisplay, 2);
	table("main", mainDisplay, 0);
	/* last: a run before this one died in this call or right before it */
	table("main", mainDisplay, 1);
	SAY("Q: done\n");
	return 0;
}
