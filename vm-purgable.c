/*
 * mach_vm_purgable_control for the calling task: the answers that macOS and Darling share.
 * Before trap 11 was implemented every call returned KERN_FAILURE.
 * macOS also remembers the state (a later VM_PURGABLE_GET_STATE returns VM_PURGABLE_VOLATILE) and refuses memory
 * that was not allocated with VM_FLAGS_PURGABLE. Darling never discards the memory and does neither.
 *
 * cc -o vm-purgable vm-purgable.c && ./vm-purgable
 */
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <stdio.h>
#include <string.h>

static int failures;

static void check(const char *what, mach_vm_address_t address, vm_purgable_t control, int state, kern_return_t want, int want_state)
{
	kern_return_t kr = mach_vm_purgable_control(mach_task_self(), address, control, &state);
	int ok = kr == want && (kr != KERN_SUCCESS || state == want_state);
	printf("%s: %s: kr %d state %d\n", ok ? "ok" : "FAIL", what, kr, state);
	failures += !ok;
}

int main(void)
{
	mach_vm_size_t size = 4 * vm_page_size;
	mach_vm_address_t a = 0;
	int i, kept = 1;

	if (mach_vm_allocate(mach_task_self(), &a, size, VM_FLAGS_ANYWHERE | VM_FLAGS_PURGABLE) != KERN_SUCCESS) {
		printf("FAIL: mach_vm_allocate\n");
		return 1;
	}
	memset((void *)a, 0xAB, size);

	check("new memory is nonvolatile", a, VM_PURGABLE_GET_STATE, 0x55, KERN_SUCCESS, VM_PURGABLE_NONVOLATILE);
	check("an address inside the region", a + 5, VM_PURGABLE_GET_STATE, 0x55, KERN_SUCCESS, VM_PURGABLE_NONVOLATILE);
	check("setting volatile returns the old state", a, VM_PURGABLE_SET_STATE, VM_PURGABLE_VOLATILE, KERN_SUCCESS, VM_PURGABLE_NONVOLATILE);

	/* macOS says volatile here, or empty if it discarded the memory; Darling says nonvolatile */
	i = VM_PURGABLE_NONVOLATILE;
	if (mach_vm_purgable_control(mach_task_self(), a, VM_PURGABLE_SET_STATE, &i) != KERN_SUCCESS) {
		printf("FAIL: back to nonvolatile\n");
		failures++;
	}
	for (mach_vm_size_t n = 0; n < size; n++)
		kept &= ((unsigned char *)a)[n] == 0xAB;
	if (i != VM_PURGABLE_EMPTY && !kept) {
		printf("FAIL: the data is gone but the state was %d\n", i);
		failures++;
	}

	check("deny is refused", a, VM_PURGABLE_SET_STATE, VM_PURGABLE_DENY, KERN_INVALID_ARGUMENT, 0);
	check("an unknown control is refused", a, 99, 0, KERN_INVALID_ARGUMENT, 0);
	check("purge all", 0, VM_PURGABLE_PURGE_ALL, 0, KERN_SUCCESS, 0);

	mach_vm_deallocate(mach_task_self(), a, size);
	printf(failures ? "FAIL: vm-purgable\n" : "PASS: vm-purgable\n");
	return failures != 0;
}
