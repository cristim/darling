/* clang -O2 probe-dispatch-base64-padding.c -o probe && ./probe
 * Calls dispatch_data_create_with_transform. Each case runs in a child
 * so that a crash is reported and the rest still run. */
#include <dispatch/dispatch.h>
/* Not in the public SDK headers; declared here as in darling-libdispatch's private/data_private.h. libSystem exports them. */
typedef const struct dispatch_data_format_type_s *dispatch_data_format_type_t;
extern const struct dispatch_data_format_type_s _dispatch_data_format_type_none, _dispatch_data_format_type_base32,
	_dispatch_data_format_type_base32hex, _dispatch_data_format_type_base64;
#define DISPATCH_DATA_FORMAT_TYPE_NONE (&_dispatch_data_format_type_none)
#define DISPATCH_DATA_FORMAT_TYPE_BASE32 (&_dispatch_data_format_type_base32)
#define DISPATCH_DATA_FORMAT_TYPE_BASE32HEX (&_dispatch_data_format_type_base32hex)
#define DISPATCH_DATA_FORMAT_TYPE_BASE64 (&_dispatch_data_format_type_base64)
extern dispatch_data_t dispatch_data_create_with_transform(dispatch_data_t data,
	dispatch_data_format_type_t input_type, dispatch_data_format_type_t output_type);
#include <stdio.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

static void run(dispatch_data_format_type_t type, const char *name, const char *in, size_t split)
{
	pid_t pid = fork();
	if (pid == 0) {
		size_t len = strlen(in), n = 0;
		dispatch_data_t data = dispatch_data_create(in, len, NULL, DISPATCH_DATA_DESTRUCTOR_DEFAULT);
		if (split) {
			data = dispatch_data_create_concat(
					dispatch_data_create(in, split, NULL, DISPATCH_DATA_DESTRUCTOR_DEFAULT),
					dispatch_data_create(in + split, len - split, NULL, DISPATCH_DATA_DESTRUCTOR_DEFAULT));
		}
		dispatch_data_t out = dispatch_data_create_with_transform(data, type, DISPATCH_DATA_FORMAT_TYPE_NONE);
		printf("%s \"%s\" split %zu:", name, in[len - 1] == '\n' ? "(ends in newline)" : in, split);
		if (!out) {
			printf(" NULL\n");
		} else {
			const void *p;
			dispatch_data_t map = dispatch_data_create_map(out, &p, &n);
			(void)map;
			printf(" %zu bytes", n);
			for (size_t i = 0; i < n && i < 16; i++) printf(" %02x", ((const unsigned char *)p)[i]);
			printf("\n");
		}
		fflush(stdout);
		_exit(0);
	}
	int status = 0;
	waitpid(pid, &status, 0);
	if (!WIFEXITED(status) || WEXITSTATUS(status)) {
		printf("%s \"%s\" split %zu: child failed, status 0x%x\n", name, in, split, status);
		fflush(stdout);
	}
}

int main(void)
{
	/* The first five of each list correspond to each other. */
	static const char *const b64[] = { "Zg==Zm9v", "Zm9vYg=", "Zg===", "====", "=",
		"A===", "=AAA", "A=", "A=A=", "AAA", "Zg", "Zg=", "AA==AAAA", "Zg==\n" };
	static const char *const b32[] = { "MY======MZXQ====", "MZXW6YTB=", "MY=======", "====", "=",
		"========", "MY" };
	static const char *const hex[] = { "CO======CPNG====", "CPNMUOJ1=", "CO=======", "====", "=",
		"========", "CO" };
	setvbuf(stdout, NULL, _IONBF, 0);
#define ALL(type, name, list) \
	for (size_t i = 0; i < sizeof(list) / sizeof(*list); i++) \
		for (size_t split = 0; split < strlen(list[i]); split++) /* 0 is one region */ \
			run(type, name, list[i], split)
	ALL(DISPATCH_DATA_FORMAT_TYPE_BASE64, "base64", b64);
	ALL(DISPATCH_DATA_FORMAT_TYPE_BASE32, "base32", b32);
	ALL(DISPATCH_DATA_FORMAT_TYPE_BASE32HEX, "base32hex", hex);
	printf("DONE\n");
	return 0;
}
