// What mach_vm_purgable_control answers, printed as one line per call: kern_return_t and the state after the call.
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <stdio.h>
#include <string.h>
static void call(const char *what, mach_vm_address_t a, vm_purgable_t c, int s)
{
	int in = s;
	kern_return_t kr = mach_vm_purgable_control(mach_task_self(), a, c, &s);
	printf("%-44s kr %d state 0x%x (in 0x%x)\n", what, kr, s, in);
}
#define GET(w, a) call(w, a, VM_PURGABLE_GET_STATE, 0x55)
#define SET(w, a, s) call(w, a, VM_PURGABLE_SET_STATE, s)
int main(void)
{
	mach_vm_size_t len = 4 * vm_page_size;
	mach_vm_address_t p = 0, n = 0, u = 0;
	setvbuf(stdout, NULL, _IONBF, 0);
	printf("alloc %d", mach_vm_allocate(mach_task_self(), &p, len, VM_FLAGS_ANYWHERE | VM_FLAGS_PURGABLE));
	printf(" %d", mach_vm_allocate(mach_task_self(), &n, len, VM_FLAGS_ANYWHERE));
	printf(" %d", mach_vm_allocate(mach_task_self(), &u, len, VM_FLAGS_ANYWHERE));
	printf(" %d\n", mach_vm_deallocate(mach_task_self(), u, len));
	memset((void *)p, 0xAB, len);
	memset((void *)n, 0xAB, len);
	GET("purgeable: get", p);
	SET("purgeable: set volatile", p, VM_PURGABLE_VOLATILE);
	GET("purgeable: get after volatile", p);
	SET("purgeable: set nonvolatile", p, VM_PURGABLE_NONVOLATILE);
	GET("purgeable: get after nonvolatile", p);
	printf("data after volatile and back: 0x%x\n", *(unsigned char *)p);
	SET("purgeable: set empty", p, VM_PURGABLE_EMPTY);
	GET("purgeable: get after empty", p);
	SET("purgeable: set nonvolatile after empty", p, VM_PURGABLE_NONVOLATILE);
	printf("data after empty and back: 0x%x\n", *(unsigned char *)p);
	SET("purgeable: set deny", p, VM_PURGABLE_DENY);
	SET("purgeable: set 0x7", p, 0x7);
	call("purgeable: control 99", p, 99, 0);
	GET("purgeable: get, inside the region", p + vm_page_size);
	GET("purgeable: get, unaligned", p + 5);
	GET("plain: get", n);
	SET("plain: set volatile", n, VM_PURGABLE_VOLATILE);
	SET("plain: set nonvolatile", n, VM_PURGABLE_NONVOLATILE);
	SET("plain: set empty", n, VM_PURGABLE_EMPTY);
	printf("plain data: 0x%x\n", *(unsigned char *)n);
	GET("unmapped: get", u);
	SET("unmapped: set volatile", u, VM_PURGABLE_VOLATILE);
	printf("%-44s kr %d\n", "null state pointer", mach_vm_purgable_control(mach_task_self(), p, VM_PURGABLE_GET_STATE, NULL));
	call("purge all", 0, VM_PURGABLE_PURGE_ALL, 0);
	GET("purgeable: get after purge all", p);
	printf("done\n");
	return 0;
}
