// CFLAGS: -O1
// copyfile() copies the data, the resource fork and the mode of a file. Sizes the file system can't store are skipped.
#include <copyfile.h>
#include <fcntl.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/xattr.h>
#include <unistd.h>

#define FORK "com.apple.ResourceFork"

static int test(size_t size)
{
	char *fork_ = malloc(size), *copy = malloc(size), data[8] = "";
	struct stat st;
	for (size_t i = 0; i < size; ++i) fork_[i] = (char)(i * 31 + i / 251);
	unlink("a"), unlink("b");
	int fd = open("a", O_CREAT | O_RDWR, 0640);
	if (fd < 0 || write(fd, "data", 4) != 4 || close(fd) != 0) { puts("FAIL: setup"); return 1; }
	if (setxattr("a", FORK, fork_, size, 0, 0) != 0) { printf("SKIP: %zu bytes: ", size); fflush(stdout); perror("setxattr"); return 0; }
	int ret = copyfile("a", "b", NULL, COPYFILE_ALL);
	ssize_t got = getxattr("b", FORK, copy, size, 0, 0);
	fd = open("b", O_RDONLY);
	int ok = ret == 0 && got == (ssize_t)size && memcmp(fork_, copy, size) == 0 && read(fd, data, sizeof data) == 4 &&
		memcmp(data, "data", 4) == 0 && stat("b", &st) == 0 && (st.st_mode & 0777) == 0640;
	printf("%s: %zu bytes: copyfile %d, fork %zd\n", ok ? "PASS" : "FAIL", size, ret, got);
	close(fd), free(fork_), free(copy);
	return !ok;
}

int main(void)
{
	char directory[] = "/tmp/copyfile.XXXXXX";
	if (!mkdtemp(directory) || chdir(directory) != 0) { puts("FAIL: directory"); return 1; }
	int failed = test(100) | test(3000) | test(3 << 20);
	unlink("a"), unlink("b"), rmdir(directory);
	return failed;
}
