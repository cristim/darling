// CFLAGS:
// Runs a program which crashes and prints every Mach exception it causes: the code, the registers, the
// instruction bytes and the memory regions involved. Diagnostic only; it passes unless it cannot run.
#include <mach/mach.h>
#include <mach/mach_vm.h>
#include <dlfcn.h>
#include <mach-o/dyld.h>
#include <mach-o/dyld_images.h>
#include <pthread.h>
#include <signal.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

#pragma pack(push, 4)
typedef struct {
	mach_msg_header_t head;
	mach_msg_body_t body;
	mach_msg_port_descriptor_t thread, task;
	NDR_record_t ndr;
	exception_type_t exception;
	mach_msg_type_number_t count;
	int64_t code[2];
	char room[512];
} request_t;
typedef struct {
	mach_msg_header_t head;
	NDR_record_t ndr;
	kern_return_t result;
} reply_t;
#pragma pack(pop)

static mach_port_t port;
static int seen;

static void region(const char *what, task_t task, uint64_t address) {
	mach_vm_address_t start = address;
	mach_vm_size_t size = 0;
	vm_region_basic_info_data_64_t info;
	mach_msg_type_number_t count = VM_REGION_BASIC_INFO_COUNT_64;
	mach_port_t object;
	kern_return_t kr = mach_vm_region(task, &start, &size, VM_REGION_BASIC_INFO_64, (vm_region_info_t)&info, &count, &object);
	if (kr != 0)
		printf("  %s %#llx: no region (%d)\n", what, address, kr);
	else
		printf("  %s %#llx: region %#llx-%#llx prot %d max %d%s\n", what, address, start, start + size, info.protection,
			info.max_protection, start > address ? " (NOT MAPPED, next region)" : "");
}

static void bytes(task_t task, uint64_t address) {
	unsigned char buffer[24];
	mach_vm_size_t got = 0;
	if (mach_vm_read_overwrite(task, address, sizeof buffer, (mach_vm_address_t)buffer, &got) != 0)
		return;
	printf("  code:");
	for (unsigned i = 0; i < got; i++)
		printf(" %02x", buffer[i]);
	printf("\n");
}

static int peek(task_t task, uint64_t address, void *to, size_t size) {
	mach_vm_size_t got = 0;
	return mach_vm_read_overwrite(task, address, size, (mach_vm_address_t)to, &got) == 0 && got == size;
}

// Library, offset and nearest exported function of an address in the watched program. The function comes from this
// process's own copy of the same library.
static void name(const char *what, task_t task, uint64_t address) {
	struct task_dyld_info where;
	mach_msg_type_number_t count = TASK_DYLD_INFO_COUNT;
	struct dyld_all_image_infos all;
	uint64_t base = 0, path = 0;
	char file[1024] = "?";
	if (task_info(task, TASK_DYLD_INFO, (task_info_t)&where, &count) != 0 ||
			!peek(task, where.all_image_info_addr, &all, sizeof all))
		return;
	for (uint32_t i = 0; i < all.infoArrayCount; i++) {
		struct dyld_image_info image;
		if (!peek(task, (uint64_t)(all.infoArray + i), &image, sizeof image))
			break;
		if ((uint64_t)image.imageLoadAddress <= address && (uint64_t)image.imageLoadAddress > base)
			base = (uint64_t)image.imageLoadAddress, path = (uint64_t)image.imageFilePath;
	}
	if (base == 0)
		return;
	for (size_t i = 0; i < sizeof file - 1 && peek(task, path + i, file + i, 1) && file[i]; i++)
		file[i + 1] = 0;
	printf("  %s %#llx: %s + %#llx", what, address, file, address - base);
	if (dlopen(file, RTLD_LAZY | RTLD_LOCAL))
		for (uint32_t i = 0; i < _dyld_image_count(); i++) {
			Dl_info info;
			uint64_t here = (uint64_t)_dyld_get_image_header(i) + (address - base);
			if (strcmp(_dyld_get_image_name(i), file) == 0 && dladdr((void *)here, &info) && info.dli_sname)
				printf(" (%s + %#llx)", info.dli_sname, here - (uint64_t)info.dli_saddr);
		}
	printf("\n");
	fflush(stdout);
}

static void callers(task_t task, uint64_t frame) {
	uint64_t next[2];
	for (int i = 0; i < 24 && frame && peek(task, frame, next, sizeof next); i++) {
		if (next[1])
			name("from", task, next[1]);
		if (next[0] <= frame)
			break;
		frame = next[0];
	}
}

static void report(request_t *r) {
	thread_t thread = r->thread.name;
	task_t task = r->task.name;
	printf("exception %d code %lld %#llx thread %u\n", r->exception, r->code[0], r->code[1], thread);
#if __x86_64__
	x86_thread_state64_t s;
	mach_msg_type_number_t n = x86_THREAD_STATE64_COUNT;
	if (thread_get_state(thread, x86_THREAD_STATE64, (thread_state_t)&s, &n) == 0) {
		printf("  rip %#llx rsp %#llx rbp %#llx rax %#llx rbx %#llx rcx %#llx rdx %#llx rsi %#llx rdi %#llx\n", s.__rip, s.__rsp,
			s.__rbp, s.__rax, s.__rbx, s.__rcx, s.__rdx, s.__rsi, s.__rdi);
		printf("  r8 %#llx r9 %#llx r10 %#llx r11 %#llx r12 %#llx r13 %#llx r14 %#llx r15 %#llx fs %#llx gs %#llx flags %#llx\n", s.__r8,
			s.__r9, s.__r10, s.__r11, s.__r12, s.__r13, s.__r14, s.__r15, s.__fs, s.__gs, s.__rflags);
		bytes(task, s.__rip);
		region("rip", task, s.__rip);
		region("rsp", task, s.__rsp);
		if (seen <= 3) {
			name("rip", task, s.__rip);
			callers(task, s.__rbp);
		}
	}
#elif __arm64__
	arm_thread_state64_t s;
	mach_msg_type_number_t n = ARM_THREAD_STATE64_COUNT;
	if (thread_get_state(thread, ARM_THREAD_STATE64, (thread_state_t)&s, &n) == 0) {
		printf("  pc %#llx lr %#llx sp %#llx fp %#llx x0 %#llx x1 %#llx x2 %#llx x8 %#llx x16 %#llx\n", (uint64_t)s.__pc, (uint64_t)s.__lr,
			(uint64_t)s.__sp, (uint64_t)s.__fp, s.__x[0], s.__x[1], s.__x[2], s.__x[8], s.__x[16]);
		bytes(task, s.__pc);
		region("pc", task, s.__pc);
		region("lr", task, s.__lr);
		region("sp", task, s.__sp);
		if (seen <= 3) {
			name("pc", task, s.__pc);
			name("lr", task, s.__lr);
			callers(task, s.__fp);
		}
	}
#endif
	if (r->exception == EXC_BAD_ACCESS)
		region("address", task, r->code[1]);
}

static void *serve(void *unused) {
	for (;;) {
		request_t r;
		memset(&r, 0, sizeof r);
		if (mach_msg(&r.head, MACH_RCV_MSG, 0, sizeof r, port, MACH_MSG_TIMEOUT_NONE, MACH_PORT_NULL) != 0)
			continue;
		if (r.head.msgh_id != 2405) {
			printf("message %d ignored\n", r.head.msgh_id);
			continue;
		}
		if (++seen <= 25)
			report(&r);
		mach_port_deallocate(mach_task_self(), r.thread.name);
		mach_port_deallocate(mach_task_self(), r.task.name);
		// Not handled here: the program gets its signal.
		reply_t answer = {{MACH_MSGH_BITS(MACH_MSGH_BITS_REMOTE(r.head.msgh_bits), 0), sizeof answer, r.head.msgh_remote_port, 0, 0, 2505}, NDR_record, KERN_FAILURE};
		mach_msg(&answer.head, MACH_SEND_MSG, sizeof answer, 0, MACH_PORT_NULL, MACH_MSG_TIMEOUT_NONE, MACH_PORT_NULL);
	}
	return unused;
}

#define MASK (EXC_MASK_BAD_ACCESS | EXC_MASK_BAD_INSTRUCTION | EXC_MASK_ARITHMETIC | EXC_MASK_BREAKPOINT)
static int inherit;

static int watch(const char *command) {
	extern char **environ;
	posix_spawnattr_t attributes;
	char *argv[] = {"/bin/bash", "-c", (char *)command, NULL};
	pid_t pid;
	int status = 0;
	seen = 0;
	printf("$ %s\n", command);
	posix_spawnattr_init(&attributes);
	int e = 0;
	if (inherit) { // the child gets the ports of this task
		kern_return_t kr = task_set_exception_ports(mach_task_self(), MASK, port, EXCEPTION_DEFAULT | MACH_EXCEPTION_CODES, THREAD_STATE_NONE);
		if (kr != 0) printf("task_set_exception_ports: %d\n", kr);
	} else
		e = posix_spawnattr_setexceptionports_np(&attributes, MASK, port, EXCEPTION_DEFAULT | MACH_EXCEPTION_CODES, THREAD_STATE_NONE);
	if (e == 0)
		e = posix_spawn(&pid, argv[0], NULL, &attributes, argv, environ);
	if (e != 0) {
		printf("cannot run it: %s\n", strerror(e));
		return -1;
	}
	waitpid(pid, &status, 0);
	usleep(200000);
	printf("status %#x, %d exceptions\n", status, seen);
	return status;
}

int main(int argc, char **argv) {
	pthread_t thread;
	char self[1024], control[1200];
	uint32_t room = sizeof self;
	if (argc > 1 && strcmp(argv[1], "crash") == 0)
		return *(volatile int *)16;
	_NSGetExecutablePath(self, &room);
	setvbuf(stdout, NULL, _IONBF, 0);
	mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &port);
	mach_port_insert_right(mach_task_self(), port, port, MACH_MSG_TYPE_MAKE_SEND);
	pthread_create(&thread, NULL, serve, NULL);
	// shows that the watcher works at all
	snprintf(control, sizeof control, "exec '%s' crash", self);
	watch(control);
	snprintf(control, sizeof control, "'%s' crash; echo child $?", self);
	watch(control);
	inherit = 1;
	printf("exception ports inherited from here on\n");
	snprintf(control, sizeof control, "exec '%s' crash", self);
	watch(control);
	snprintf(control, sizeof control, "'%s' crash; echo child $?", self);
	watch(control);
	if (argc < 2)
		return 0;
	if (strcmp(argv[1], "930") == 0) {
#if __x86_64__
		system("mkdir -p $HOME/exc930; cd $HOME/exc930; curl -fsSL -m 40 -o s.tar.bz2 http://downloads.sourceforge.net/project/sbcl/sbcl/2.2.9/sbcl-2.2.9-x86-64-darwin-binary.tar.bz2 && tar xjf s.tar.bz2");
		// The arguments of the run that crashed, watched and unwatched
		const char *sbcl = "cd $HOME/exc930/sbcl-*; exec src/runtime/sbcl --core output/sbcl.core --no-sysinit --no-userinit --non-interactive --eval '(format t \"answer=~a~%\" (+ 40 2))' </dev/null";
		for (int i = 0; i < 4; i++) {
			watch(sbcl);
			printf("unwatched: status %#x\n", system(sbcl));
		}
		// How the test that crashed starts it: one difference at a time, then all of them
		const char *run = "src/runtime/sbcl --core output/sbcl.core --no-sysinit --no-userinit --non-interactive --eval '(format t \"answer=~a~%\" (+ 40 2))'";
		const char *starts[] = {"exec %s </dev/null >out.txt 2>&1", "ulimit -f 8192; exec %s </dev/null", "exec perl -MPOSIX -e 'setsid; exec @ARGV' %s </dev/null",
			"ulimit -f 8192; exec perl -MPOSIX -e 'setsid; exec @ARGV' %s </dev/null >out.txt 2>&1"};
		for (int i = 0; i < 4; i++) {
			char start[600], command[700];
			snprintf(start, sizeof start, starts[i], run);
			snprintf(command, sizeof command, "cd $HOME/exc930/sbcl-*; %s", start);
			printf("== start %d\n", i);
			watch(command);
			for (int j = 0; j < 3; j++)
				printf("unwatched: status %#x\n", system(command));
		}
#endif
	} else if (strcmp(argv[1], "1691") == 0) {
#if __arm64__
		system("mkdir -p $HOME/exc1691; cd $HOME/exc1691; curl -fsSL -m 90 -o go.pkg https://dl.google.com/go/go1.20.14.darwin-arm64.pkg");
		for (int i = 0; i < 3; i++)
			watch("cd $HOME/exc1691; exec installer -pkg go.pkg -target / >out.txt 2>&1");
#endif
	} else if (strcmp(argv[1], "1492") == 0) {
#if __x86_64__
		system("mkdir -p $HOME/exc1492; cd $HOME/exc1492; curl -fsSL -m 90 -o a.zip https://github.com/MacDownApp/macdown/releases/download/v0.7.3/MacDown.app.zip && unzip -qq -o a.zip");
		watch("cd $HOME/exc1492/MacDown.app/Contents/MacOS; exec perl -e 'alarm 60; exec @ARGV' ./MacDown </dev/null");
#endif
	} else if (strcmp(argv[1], "1596") == 0) {
#if __arm64__
		system("mkdir -p $HOME/exc1596; cd $HOME/exc1596; curl -fsSL -m 90 -o a.zip https://github.com/subethaedit/SubEthaEdit/releases/download/SubEthaEdit-MacFull-5.2.4/SubEthaEdit-5.2.4.zip && unzip -qq -o a.zip");
		watch("cd $HOME/exc1596/SubEthaEdit.app/Contents/MacOS; exec perl -e 'alarm 60; exec @ARGV' ./SubEthaEdit </dev/null");
#endif
	} else if (strcmp(argv[1], "759") == 0) {
		watch("mkdir -p $HOME/exc759; cd $HOME/exc759; curl -fsSL -m 90 -o a.dmg https://github.com/audacity/audacity/releases/download/Audacity-4.0.2/audacity-macOS-4.0.2-arm64.dmg; ls -l a.dmg; "
			"hdiutil attach a.dmg; echo status $?; ps ax | grep '[d]arling-dmg-mount'; ls -la /Volumes/Audacity-4.0.2; echo ls $?; sleep 1; ps ax | grep '[d]arling-dmg-mount'; "
			"hdiutil detach /Volumes/Audacity-4.0.2; echo detach $?");
	}
	return 0;
}
