#include <dlfcn.h>
#include <stdint.h>
#include <stdio.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>

static int prot_of(uint64_t address, vm_prot_t *prot)
{
	mach_vm_address_t start = address;
	mach_vm_size_t size = 0;
	vm_region_basic_info_data_64_t info;
	mach_msg_type_number_t count = VM_REGION_BASIC_INFO_COUNT_64;
	mach_port_t object = MACH_PORT_NULL;
	if (mach_vm_region(mach_task_self(), &start, &size, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&info, &count, &object) != KERN_SUCCESS || start > address)
		return 0;
	*prot = info.protection;
	return 1;
}

int main(void)
{
	void *handle = dlopen("/System/Library/Frameworks/ContactsUI.framework/ContactsUI", RTLD_NOW);
	if (!handle) { puts("framework: not loaded"); return 1; }
	void *symbol = dlsym(handle, "sCNUIConvertABPersonToCNContact");
	if (!symbol) { puts("found: no"); return 0; }
	puts("found: yes");
	uint64_t address = (uint64_t)symbol & 0x00007fffffffffffULL;
	vm_prot_t prot = 0;
	if (!prot_of(address, &prot)) { puts("region: unknown"); return 1; }
	printf("executable: %s\nwritable: %s\n", prot & VM_PROT_EXECUTE ? "yes" : "no", prot & VM_PROT_WRITE ? "yes" : "no");
	if (!(prot & VM_PROT_EXECUTE)) {
		uint64_t value = *(const uint64_t *)address;
		printf("zero: %s\n", value ? "no" : "yes");
		if (value) {
			vm_prot_t target = 0;
			int code = prot_of(value & 0x00007fffffffffffULL, &target) && (target & VM_PROT_EXECUTE);
			printf("points into code: %s\n", code ? "yes" : "no");
		}
	}
	return 0;
}
