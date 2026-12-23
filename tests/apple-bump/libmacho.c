// CFLAGS: -O1 -Wno-deprecated-declarations
// libmacho: finds a section of this program, names architectures and swaps a Mach-O header.
#include <mach-o/arch.h>
#include <mach-o/getsect.h>
#include <mach-o/ldsyms.h>
#include <mach-o/loader.h>
#include <mach-o/swap.h>
#include <stdio.h>
#include <string.h>

__attribute__((used, section("__DATA,__bumptest"))) static char marker[16] = "darling section";
static int bad;

static void expect(int ok, const char* what)
{
	printf("%s: %s\n", ok ? "ok" : "FAIL", what);
	bad |= !ok;
}

int main(void)
{
	unsigned long size = 0, segmentSize = 0;
	uint8_t* data = getsectiondata(&_mh_execute_header, "__DATA", "__bumptest", &size);
	uint8_t* segment = getsegmentdata(&_mh_execute_header, "__DATA", &segmentSize);
	const struct section_64* section = getsectbyname("__DATA", "__bumptest");
	const NXArchInfo *x86 = NXGetArchInfoFromName("x86_64"), *arm = NXGetArchInfoFromCpuType(CPU_TYPE_ARM64, CPU_SUBTYPE_ARM64_ALL), *local = NXGetLocalArchInfo();
	struct mach_header_64 header = _mh_execute_header;

	expect(data == (uint8_t*)marker && size == sizeof(marker) && !strcmp((char*)data, "darling section"), "getsectiondata");
	expect(segment && segment <= data && data + size <= segment + segmentSize, "getsegmentdata covers the section");
	expect(section && section->size == sizeof(marker) && !strcmp(section->segname, "__DATA"), "getsectbyname");
	expect(!getsectiondata(&_mh_execute_header, "__DATA", "__missing", &size), "a missing section is not found");
	expect(x86 && x86->cputype == CPU_TYPE_X86_64 && x86->byteorder == NX_LittleEndian, "NXGetArchInfoFromName x86_64");
	expect(arm && !strcmp(arm->name, "arm64"), "NXGetArchInfoFromCpuType arm64");
	printf("local architecture %s\n", local ? local->name : "none");
	expect(local && local->cputype == _mh_execute_header.cputype, "NXGetLocalArchInfo");
	swap_mach_header_64(&header, NX_BigEndian);
	expect(header.magic == MH_CIGAM_64 && header.ncmds == __builtin_bswap32(_mh_execute_header.ncmds), "swap_mach_header_64");
	printf(bad ? "FAIL\n" : "PASS\n");
	return bad;
}
