// What FSCopyObjectSync does with "._" files of the user
#include <CoreServices/CoreServices.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/stat.h>
#include <sys/xattr.h>
#include <unistd.h>
#include <dirent.h>
static void put(const char* p, const void* d, size_t n) { FILE* f = fopen(p, "w"); fwrite(d, 1, n, f); fclose(f); }
static void show(const char* p)
{
	unsigned char b[64]; char names[512]; struct stat st;
	if (lstat(p, &st)) { printf("  %s missing\n", p); return; }
	printf("  %s %s size=%lld", p, S_ISDIR(st.st_mode) ? "dir" : "file", (long long) st.st_size);
	if (S_ISREG(st.st_mode)) { FILE* f = fopen(p, "r"); size_t n = fread(b, 1, 24, f); fclose(f); printf(" data="); for (size_t i = 0; i < n; i++) printf(b[i] > 32 && b[i] < 127 ? "%c" : "\\x%02x", b[i]); }
	ssize_t n = listxattr(p, names, sizeof(names), XATTR_NOFOLLOW);
	printf(" xattrs="); for (ssize_t i = 0; i < n; i += strlen(names + i) + 1) printf("%s,", names + i);
	puts("");
}
static OSStatus copy(const char* s, const char* d)
{
	FSRef from, to; OSStatus e = FSPathMakeRef((const UInt8*) s, &from, NULL);
	if (!e) e = FSPathMakeRef((const UInt8*) d, &to, NULL);
	return e ? e : FSCopyObjectSync(&from, &to, NULL, NULL, 0);
}
int main(void)
{
	char top[] = "/tmp/dot_files.XXXXXX"; alarm(120);
	if (!mkdtemp(top) || chdir(top)) return 1;
	const char* kinds[] = { "plain x + ordinary ._x", "x with xattr + ordinary ._x", "ordinary ._x without x", "x + folder ._x", "x + AppleDouble-like ._x", "AppleDouble-like ._x without x" };
	static const unsigned char dbl[82] = { 0, 5, 0x16, 7, 0, 2, 0, 0, 'M','a','c',' ','O','S',' ','X',' ',' ',' ',' ',' ',' ',' ',' ', 0, 1, 0, 0, 0, 9, 0, 0, 0, 38, 0, 0, 0, 32, 0,0,0,0,0,0,0,0,0,12 };
	for (int k = 0; k < 6; k++)
	{
		char d[8]; snprintf(d, sizeof(d), "%d", k); mkdir(d, 0755); chdir(d); mkdir("S", 0755); mkdir("D", 0755); mkdir("D1", 0755);
		if (k != 2 && k != 5) put("S/x", "data", 4);
		if (k == 1) setxattr("S/x", "user.test", "v", 1, 0, 0);
		if (k == 3) { mkdir("S/._x", 0755); put("S/._x/in", "in", 2); }
		else if (k >= 4) put("S/._x", dbl, sizeof(dbl));
		else put("S/._x", "mine", 4);
		printf("%s | source before\n", kinds[k]); show("S/x"); show("S/._x");
		printf(" folder copy st=%d\n", (int) copy("S", "D")); show("D/S/x"); show("D/S/._x"); show("D/S/._x/in");
		printf(" ._x alone st=%d\n", (int) copy("S/._x", "D1")); show("D1/._x");
		printf(" then x st=%d\n", (int) copy("S/x", "D1")); show("D1/x"); show("D1/._x");
		chdir("..");
	}
	return 0;
}
