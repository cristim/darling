/*
 This file is part of Darling.

 Copyright (C) 2026 Lubos Dolezel

 Darling is free software: you can redistribute it and/or modify
 it under the terms of the GNU General Public License as published by
 the Free Software Foundation, either version 3 of the License, or
 (at your option) any later version.

 Darling is distributed in the hope that it will be useful,
 but WITHOUT ANY WARRANTY; without even the implied warranty of
 MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
 GNU General Public License for more details.

 You should have received a copy of the GNU General Public License
 along with Darling.  If not, see <http://www.gnu.org/licenses/>.
*/

// vmmap: lists the memory regions of a process.

#include <errno.h>
#include <libproc.h>
#include <limits.h>
#include <mach-o/loader.h>
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/proc.h>
#include <sys/proc_info.h>
#include <unistd.h>

#ifndef PROC_PIDREGIONPATHINFO2
#define PROC_PIDREGIONPATHINFO2 22
#endif

typedef struct {
    mach_vm_address_t start, end;
    char name[17];
} Segment;

typedef struct {
    mach_vm_address_t start, end;
    uint64_t resident, dirty;
    vm_prot_t protection, maximum;
    unsigned char shareMode;
    const char *type;
    char path[PATH_MAX];
} Region;

static const int failure = 255; // as on macOS
static task_t task;
static Segment *segments;
static size_t segmentCount;
static mach_vm_address_t *stackPointers;
static size_t stackPointerCount;

static void *grow(void *array, size_t count, size_t size)
{
    // doubles at each power of two
    if (count & (count - 1))
        return array;
    array = realloc(array, (count ? count * 2 : 1) * size);
    if (array == NULL) {
        perror("vmmap");
        exit(failure);
    }
    return array;
}

static bool readMemory(mach_vm_address_t address, void *buffer, size_t size)
{
    mach_vm_size_t got = 0;
    return mach_vm_read_overwrite(task, address, size, (mach_vm_address_t)buffer, &got) == KERN_SUCCESS && got == size;
}

static void addSegment(mach_vm_address_t start, uint64_t size, const char *name)
{
    if (size == 0)
        return;
    segments = grow(segments, segmentCount, sizeof(*segments));
    Segment *segment = &segments[segmentCount++];
    segment->start = start;
    segment->end = start + size;
    snprintf(segment->name, sizeof(segment->name), "%.16s", name);
}

// Records where the segments of the Mach-O image that starts at this address are.
static void readImage(mach_vm_address_t address)
{
    struct mach_header header;
    if (!readMemory(address, &header, sizeof(header)))
        return;
    size_t headerSize;
    if (header.magic == MH_MAGIC_64)
        headerSize = sizeof(struct mach_header_64);
    else if (header.magic == MH_MAGIC)
        headerSize = sizeof(struct mach_header);
    else
        return;
    if (header.sizeofcmds > 1 << 20)
        return;
    char *commands = malloc(header.sizeofcmds);
    if (commands == NULL || !readMemory(address + headerSize, commands, header.sizeofcmds)) {
        free(commands);
        return;
    }

    // the first pass finds the slide, which is known from the segment that holds the header
    uint64_t slide = 0;
    for (int pass = 0; pass < 2; pass++) {
        size_t offset = 0;
        for (uint32_t i = 0; i < header.ncmds && offset + sizeof(struct load_command) <= header.sizeofcmds; i++) {
            const struct load_command *command = (const void *)(commands + offset);
            if (command->cmdsize < sizeof(*command) || command->cmdsize > header.sizeofcmds - offset)
                break;
            uint64_t start = 0, size = 0, fileOffset = 0, fileSize = 0;
            const char *name = NULL;
            if (command->cmd == LC_SEGMENT_64 && command->cmdsize >= sizeof(struct segment_command_64)) {
                const struct segment_command_64 *segment = (const void *)command;
                start = segment->vmaddr, size = segment->vmsize, name = segment->segname;
                fileOffset = segment->fileoff, fileSize = segment->filesize;
            } else if (command->cmd == LC_SEGMENT && command->cmdsize >= sizeof(struct segment_command)) {
                const struct segment_command *segment = (const void *)command;
                start = segment->vmaddr, size = segment->vmsize, name = segment->segname;
                fileOffset = segment->fileoff, fileSize = segment->filesize;
            }
            if (name != NULL && pass == 0 && fileOffset == 0 && fileSize != 0)
                slide = address - start;
            // nothing is mapped at __PAGEZERO, which does not slide
            if (name != NULL && pass == 1 && strncmp(name, SEG_PAGEZERO, 16) != 0)
                addSegment(start + slide, size, name);
            offset += command->cmdsize;
        }
    }
    free(commands);
}

// SRUN, SSTOP, SZOMB and so on; 0 if there is no such process
static uint32_t statusOf(pid_t pid)
{
    struct proc_bsdinfo info;
    return proc_pidinfo(pid, PROC_PIDTBSDINFO, 0, &info, sizeof(info)) == (int)sizeof(info) ? info.pbi_status : 0;
}

static void readStackPointers(void)
{
    thread_act_array_t threads;
    mach_msg_type_number_t count;
    if (task_threads(task, &threads, &count) != KERN_SUCCESS)
        return;
    for (mach_msg_type_number_t i = 0; i < count; i++) {
        mach_vm_address_t pointer = 0;
        // Darling knows the registers of a stopped thread only
        bool suspended = thread_suspend(threads[i]) == KERN_SUCCESS;
#if defined(__arm64__)
        arm_thread_state64_t state;
        mach_msg_type_number_t size = ARM_THREAD_STATE64_COUNT;
        if (thread_get_state(threads[i], ARM_THREAD_STATE64, (thread_state_t)&state, &size) == KERN_SUCCESS)
            pointer = arm_thread_state64_get_sp(state);
#else
        x86_thread_state_t state;
        mach_msg_type_number_t size = x86_THREAD_STATE_COUNT;
        if (thread_get_state(threads[i], x86_THREAD_STATE, (thread_state_t)&state, &size) == KERN_SUCCESS)
            pointer = state.tsh.flavor == x86_THREAD_STATE64 ? state.uts.ts64.__rsp : state.uts.ts32.__esp;
#endif
        if (suspended)
            thread_resume(threads[i]);
        if (pointer != 0) {
            stackPointers = grow(stackPointers, stackPointerCount, sizeof(*stackPointers));
            stackPointers[stackPointerCount++] = pointer;
        }
        mach_port_deallocate(mach_task_self(), threads[i]);
    }
    vm_deallocate(mach_task_self(), (vm_address_t)threads, count * sizeof(*threads));
}

static const char *typeOf(const Region *region)
{
    for (size_t i = 0; i < segmentCount; i++) {
        if (region->start < segments[i].end && region->end > segments[i].start)
            return segments[i].name;
    }
    for (size_t i = 0; i < stackPointerCount; i++) {
        if (stackPointers[i] >= region->start && stackPointers[i] < region->end)
            return "Stack";
    }
    return region->path[0] != '\0' ? "mapped file" : "VM_ALLOCATE";
}

// The path of the file that is mapped at this address, or "". The addresses of the calls have to ascend.
static const char *pathAt(pid_t pid, mach_vm_address_t address)
{
    // The kernel answers with the first file mapping that ends above the address, so one answer serves all the
    // regions up to it.
    static struct proc_regionwithpathinfo file;
    static bool asked, none;
    if (!none && (!asked || address >= file.prp_prinfo.pri_address + file.prp_prinfo.pri_size)) {
        asked = true;
        if (proc_pidinfo(pid, PROC_PIDREGIONPATHINFO2, address, &file, sizeof(file)) <= 0) {
            none = errno == EINVAL; // no file from here on; another error is about this file only
            memset(&file, 0, sizeof(file));
            return "";
        }
        // Linux's names for shared memory without a file
        if (strcmp(file.prp_vip.vip_path, "/dev/zero (deleted)") == 0 || strncmp(file.prp_vip.vip_path, "/memfd:", 7) == 0)
            file.prp_vip.vip_path[0] = '\0';
    }
    return none || address < file.prp_prinfo.pri_address ? "" : file.prp_vip.vip_path;
}

static kern_return_t nextRegion(pid_t pid, mach_vm_address_t address, Region *region)
{
    vm_region_basic_info_data_64_t basic;
    mach_msg_type_number_t count = VM_REGION_BASIC_INFO_COUNT_64;
    mach_port_t object = MACH_PORT_NULL;
    mach_vm_size_t size = 0;
    kern_return_t result = mach_vm_region(task, &address, &size, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&basic, &count, &object);
    if (result != KERN_SUCCESS)
        return result;

    memset(region, 0, sizeof(*region));
    region->start = address;
    region->end = address + size;
    region->protection = basic.protection;
    region->maximum = basic.max_protection;
    region->shareMode = basic.shared ? SM_SHARED : SM_PRIVATE;
    snprintf(region->path, sizeof(region->path), "%s", pathAt(pid, address));

    vm_region_top_info_data_t top;
    count = VM_REGION_TOP_INFO_COUNT;
    mach_vm_address_t topAddress = address;
    // the process can change its memory between the two calls
    if (mach_vm_region(task, &topAddress, &size, VM_REGION_TOP_INFO, (vm_region_info_t)&top, &count, &object) == KERN_SUCCESS
        && topAddress == address) {
        region->resident = (uint64_t)(top.private_pages_resident + top.shared_pages_resident) * vm_page_size;
        // pages of a file that only this process has mapped count as private, although they are clean
        if (region->path[0] == '\0' || (region->protection & VM_PROT_WRITE))
            region->dirty = (uint64_t)top.private_pages_resident * vm_page_size;
        region->shareMode = top.share_mode;
    }
    return KERN_SUCCESS;
}

static const char *shareModeName(unsigned char mode)
{
    switch (mode) {
    case SM_COW: return "COW";
    case SM_PRIVATE: return "PRV";
    case SM_EMPTY: return "NUL";
    case SM_SHARED: return "SHM";
    case SM_TRUESHARED: return "TRU";
    case SM_PRIVATE_ALIASED: return "P/A";
    case SM_SHARED_ALIASED: return "S/A";
    default: return "???";
    }
}

// such as 4K, 9984K or 12.5M
static const char *sizeText(uint64_t bytes, char text[16])
{
    double value = bytes / 1024.0;
    const char *unit = "KMGT";
    while (value >= 10000 && unit[1] != '\0') {
        value /= 1024;
        unit++;
    }
    snprintf(text, 16, *unit == 'K' ? "%.0f%c" : "%.1f%c", value, *unit);
    return text;
}

static void protectionText(vm_prot_t protection, char text[4])
{
    text[0] = protection & VM_PROT_READ ? 'r' : '-';
    text[1] = protection & VM_PROT_WRITE ? 'w' : '-';
    text[2] = protection & VM_PROT_EXECUTE ? 'x' : '-';
    text[3] = '\0';
}

static void printRegion(const Region *region, bool wide)
{
    char size[16], resident[16], dirty[16], protection[4], maximum[4];
    protectionText(region->protection, protection);
    protectionText(region->maximum, maximum);
    const char *path = region->path;
    size_t length = strlen(path);
    bool cut = !wide && length > 60;
    printf("%-23s %13llx-%-12llx [%6s %6s %6s %6s] %s/%s SM=%s          %s%s\n", region->type, region->start, region->end,
           sizeText(region->end - region->start, size), sizeText(region->resident, resident), sizeText(region->dirty, dirty), "0K",
           protection, maximum, shareModeName(region->shareMode), cut ? "..." : "", cut ? path + length - 57 : path);
}

static void printRegions(const Region *regions, size_t count, bool wide, int writable)
{
    printf("REGION TYPE                    START - END         [ VSIZE  RSDNT  DIRTY   SWAP] PRT/MAX SHRMOD PURGE    REGION DETAIL\n");
    for (size_t i = 0; i < count; i++) {
        if (writable < 0 || writable == !!(regions[i].protection & VM_PROT_WRITE))
            printRegion(&regions[i], wide);
    }
    putchar('\n');
}

static pid_t findProcess(const char *text)
{
    char *end;
    errno = 0;
    long number = strtol(text, &end, 10);
    if (errno == 0 && end != text && *end == '\0' && number > 0 && number <= INT_MAX)
        return (pid_t)number;

    int count = proc_listallpids(NULL, 0);
    if (count <= 0)
        return 0;
    count += 64;
    pid_t *pids = calloc(count, sizeof(*pids));
    if (pids == NULL)
        return 0;
    count = proc_listallpids(pids, count * sizeof(*pids));
    pid_t found = 0;
    for (int i = 0; i < count && found == 0; i++) {
        char name[2 * MAXCOMLEN + 1];
        if (pids[i] != getpid() && proc_name(pids[i], name, sizeof(name)) > 0 && strcmp(name, text) == 0)
            found = pids[i];
    }
    free(pids);
    return found;
}

int main(int argc, char **argv)
{
    bool interleaved = false, wide = false;
    const char *process = NULL;
    for (int i = 1; i < argc; i++) {
        if (strcmp(argv[i], "-interleaved") == 0)
            interleaved = true;
        else if (strcmp(argv[i], "-wide") == 0 || strcmp(argv[i], "-w") == 0)
            wide = true;
        else if (argv[i][0] != '-' && process == NULL)
            process = argv[i];
        else {
            process = NULL;
            break;
        }
    }
    if (process == NULL) {
        fprintf(stderr, "usage: vmmap [-interleaved] [-w | -wide] <pid | process name>\n");
        return failure;
    }

    pid_t pid = findProcess(process);
    char name[2 * MAXCOMLEN + 1] = "", path[PROC_PIDPATHINFO_MAXSIZE] = "";
    if (pid == 0 || proc_name(pid, name, sizeof(name)) <= 0) {
        fprintf(stderr, "vmmap: cannot find a process with the ID or name '%s'\n", process);
        return failure;
    }
    if (pid == getpid()) {
        fprintf(stderr, "vmmap: cannot examine itself\n");
        return failure;
    }
    kern_return_t result = task_for_pid(mach_task_self(), pid, &task);
    if (result != KERN_SUCCESS) {
        fprintf(stderr, "vmmap: cannot examine process %d (%s): %s\n", pid, name, mach_error_string(result));
        return failure;
    }
    proc_pidpath(pid, path, sizeof(path));

    Region *regions = NULL;
    size_t count = 0;
    mach_vm_address_t address = 0;
    for (;;) {
        regions = grow(regions, count, sizeof(*regions));
        result = nextRegion(pid, address, &regions[count]);
        if (result != KERN_SUCCESS)
            break;
        // a loaded image, not one that is mapped to be read
        if (regions[count].path[0] != '\0' && (regions[count].protection & VM_PROT_EXECUTE))
            readImage(regions[count].start);
        address = regions[count++].end;
    }
    // KERN_INVALID_ADDRESS is the end of the address space, or of the process
    uint32_t status = statusOf(pid);
    if (result != KERN_INVALID_ADDRESS || status == 0 || status == SZOMB) {
        fprintf(stderr, "vmmap: cannot read the regions of process %d (%s): %s\n", pid, name,
                result != KERN_INVALID_ADDRESS ? mach_error_string(result) : "it ended");
        return failure;
    }
    // a stopped process does not take the suspension that reading the registers needs
    if (status != SSTOP)
        readStackPointers();
    for (size_t i = 0; i < count; i++)
        regions[i].type = typeOf(&regions[i]);

    printf("Process:         %s [%d]\nPath:            %s\n\n", name, pid, path);
    if (interleaved) {
        printf("==== regions for process %d  (non-writable and writable regions are interleaved)\n", pid);
        printRegions(regions, count, wide, -1);
    } else {
        printf("==== Non-writable regions for process %d\n", pid);
        printRegions(regions, count, wide, 0);
        printf("==== Writable regions for process %d\n", pid);
        printRegions(regions, count, wide, 1);
    }
    return 0;
}
