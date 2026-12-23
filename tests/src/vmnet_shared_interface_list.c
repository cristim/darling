// CFLAGS: -framework vmnet -DDARLING=1
//
// vmnet_copy_shared_interface_list: an array of interface names that the caller releases. Darling cannot
// bridge, so its array is empty (the DARLING part).
#include <stdio.h>
#include <unistd.h>
#include <vmnet/vmnet.h>

static int failures;
#define EXPECT(c) do { if (!(c)) { printf("FAIL: %s (line %d)\n", #c, __LINE__); failures++; } } while (0)

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	for (int round = 0; round < 2; round++) {
		xpc_object_t list = vmnet_copy_shared_interface_list();
		EXPECT(list != NULL);
		if (!list)
			break;
		EXPECT(xpc_get_type(list) == XPC_TYPE_ARRAY);
		size_t count = xpc_array_get_count(list);
		printf("interfaces: %zu\n", count);
		for (size_t i = 0; i < count; i++)
			EXPECT(xpc_array_get_string(list, i) != NULL);
#ifdef DARLING
		EXPECT(count == 0);
#endif
		xpc_release(list);
	}

	printf("%s\n", failures ? "FAILED" : "PASSED");
	return failures != 0;
}
