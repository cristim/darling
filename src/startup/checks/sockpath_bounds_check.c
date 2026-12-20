// Standalone check for the sun_path construction in connectToShellspawn() (darling.c).
// Build: gcc -O0 [-DOLD_STRCPY] -o t sockpath_bounds_check.c
// OLD_STRCPY builds the path with strcpy/strcat; the default is the bounded form.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/un.h>

#define SHELLSPAWN_SOCKPATH "/var/run/shellspawn.sock"

struct frame {
	struct sockaddr_un addr;
	char canary[64]; // stands in for adjacent stack data
};

// Returns 0 on success, -1 when the path does not fit.
static int build(struct frame* f, const char* prefix)
{
	f->addr.sun_path[0] = '\0';
#ifdef OLD_STRCPY
	strcpy(f->addr.sun_path, prefix);
	strcat(f->addr.sun_path, SHELLSPAWN_SOCKPATH);
	return 0;
#else
	int pathLen = snprintf(f->addr.sun_path, sizeof(f->addr.sun_path), "%s" SHELLSPAWN_SOCKPATH, prefix);
	if (pathLen < 0 || (size_t) pathLen >= sizeof(f->addr.sun_path))
		return -1;
	return 0;
#endif
}

static int canaryIntact(const struct frame* f)
{
	for (size_t i = 0; i < sizeof(f->canary); i++)
		if (f->canary[i] != 'C')
			return 0;
	return 1;
}

int main(void)
{
	int failures = 0;
	struct frame f;
	char prefix[256];

	// Longest prefix that fits: sun_path (108) - strlen(SOCKPATH) - NUL
	size_t maxFit = sizeof(f.addr.sun_path) - sizeof(SHELLSPAWN_SOCKPATH);
	memset(prefix, 'a', maxFit);
	prefix[maxFit] = '\0';
	memset(f.canary, 'C', sizeof(f.canary));
	if (build(&f, prefix) != 0 || !canaryIntact(&f)) { puts("FAIL: max-fitting prefix rejected or corrupted"); failures++; }
	else puts("ok: max-fitting prefix accepted");

#ifndef OLD_STRCPY
	// One byte longer leaves no room for the NUL
	memset(prefix, 'a', maxFit + 1);
	prefix[maxFit + 1] = '\0';
	memset(f.canary, 'C', sizeof(f.canary));
	if (build(&f, prefix) == 0 || !canaryIntact(&f)) { puts("FAIL: prefix one byte over the limit not rejected cleanly"); failures++; }
	else puts("ok: prefix one byte over the limit rejected");
#endif

	// 255-char DPREFIX (the cap enforced in main)
	memset(prefix, 'a', 255);
	prefix[255] = '\0';
	memset(f.canary, 'C', sizeof(f.canary));
	int rc = build(&f, prefix);
#ifdef OLD_STRCPY
	(void) rc;
	if (!canaryIntact(&f)) { puts("unbounded copy: 255-char prefix wrote past sun_path"); failures++; }
	else puts("no visible overflow (unexpected for old code)");
#else
	if (rc == 0 || !canaryIntact(&f)) { puts("FAIL: 255-char prefix not rejected cleanly"); failures++; }
	else puts("ok: 255-char prefix rejected, adjacent memory intact");
#endif
	return failures ? 1 : 0;
}
