// CFLAGS: -framework vmnet
//
// Prints only: what vmnet_copy_shared_interface_list answers to this process (say whether it ran as root).
#include <stdio.h>
#include <unistd.h>
#include <vmnet/vmnet.h>

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	alarm(30);

	printf("euid: %d\n", (int)geteuid());
	xpc_object_t list = vmnet_copy_shared_interface_list();
	printf("list: %s\n", list ? "object" : "NULL");
	if (!list)
		return 0;
	printf("is array: %d\n", xpc_get_type(list) == XPC_TYPE_ARRAY);
	printf("count: %zu\n", xpc_array_get_count(list));
	xpc_release(list);
	return 0;
}
