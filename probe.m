// Classes, strings and plain values of framework names that macOS apps import: superclass chain, string value, or
// whether the name is a function and what the first bytes of a variable are. Every name is looked up on its own.
#include "probe_common.h"
#include <mach-o/getsect.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>

static const struct { const char *framework; char kind; const char *name; } names[] = {
#include "names.h"
};

static void probe_symbol(void *library, const char *name)
{
	void *address = dlsym(library, name);
	if (!address) {
		printf("SYM %s=MISSING\n", name);
		return;
	}
	mach_vm_address_t start = (mach_vm_address_t)address;
	mach_vm_size_t size = 0;
	vm_region_basic_info_data_64_t info;
	mach_msg_type_number_t count = VM_REGION_BASIC_INFO_COUNT_64;
	mach_port_t object = MACH_PORT_NULL;
	if (mach_vm_region(mach_task_self(), &start, &size, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&info, &count, &object) != KERN_SUCCESS) {
		printf("SYM %s=NOREGION\n", name);
		return;
	}
	Dl_info image = { 0 };
	dladdr(address, &image);
	unsigned long sectionSize = 0;
	const char *text = (const char *)getsectiondata(image.dli_fbase, "__TEXT", "__text", &sectionSize);
	if (text && (const char *)address >= text && (const char *)address < text + sectionSize) {
		printf("SYM %s=FUNCTION\n", name);
		return;
	}
	uint64_t raw[4] = { 0 };
	memcpy(raw, address, sizeof(raw));
	double real;
	memcpy(&real, raw, sizeof(real));
	printf("SYM %s=DATA raw=%016llx %016llx %016llx %016llx double=%g\n", name, raw[0], raw[1], raw[2], raw[3], real);
	probe_cfstring(library, name);
}

int main(void)
{
	setvbuf(stdout, NULL, _IONBF, 0);
	g_probe_thread = pthread_self();
	@autoreleasepool {
		const char *current = "";
		void *library = NULL;
		for (size_t i = 0; i < sizeof(names) / sizeof(names[0]); i++) {
			if (strcmp(current, names[i].framework) != 0) {
				current = names[i].framework;
				char path[256];
				if (strstr(current, ".dylib"))
					snprintf(path, sizeof(path), "/usr/lib/%s", current);
				else
					snprintf(path, sizeof(path), "/System/Library/Frameworks/%s.framework/%s", current, current);
				library = dlopen(path, RTLD_LAZY);
				printf("LIBRARY %s %s\n", current, library ? "OK" : dlerror());
			}
			if (!library)
				continue;
			if (names[i].kind == 'C')
				inspect_class(names[i].name);
			else
				probe_symbol(library, names[i].name);
		}
	}
	return 0;
}
