// statfs-owner <mount point>
//
// f_owner is the user who mounted the volume. Run it as the user who attached a disk image, in rootless mode too:
//   hdiutil attach -mountpoint /tmp/image image.dmg && statfs-owner /tmp/image && hdiutil detach /tmp/image
// Only the owner and root may detach a volume, so the last step fails when f_owner is wrong.
// Prints PASS/FAIL lines; exits 0 when everything passed.
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mount.h>
#include <unistd.h>

static int failures;

static void check(const char* call, uid_t owner)
{
	int ok = owner == getuid();

	printf("%s: %s f_owner %u, user %u\n", ok ? "PASS" : "FAIL", call, owner, getuid());
	if (!ok)
		failures++;
}

int main(int argc, char** argv)
{
	struct statfs volume;
	int found = 0;

	if (argc != 2 || statfs(argv[1], &volume) != 0)
	{
		perror(argc == 2 ? argv[1] : "usage: statfs-owner <mount point>");
		return 2;
	}
	check("statfs", volume.f_owner);

	int capacity = getfsstat(NULL, 0, MNT_NOWAIT) + 16;
	struct statfs* list = calloc(capacity, sizeof(*list));
	int count = getfsstat(list, capacity * (int) sizeof(*list), MNT_NOWAIT);
	for (int i = 0; i < count; i++)
	{
		if (strcmp(list[i].f_mntonname, volume.f_mntonname) != 0)
			continue;
		check("getfsstat", list[i].f_owner);
		found = 1;
	}
	if (!found)
	{
		printf("FAIL: getfsstat does not list %s\n", volume.f_mntonname);
		failures++;
	}
	free(list);
	return failures != 0;
}
