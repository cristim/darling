// CFLAGS:
// What does posix_spawnattr_setexceptionports_np() give the new process? Public API, black-box output only.
#include <errno.h>
#include <mach/mach.h>
#include <pthread.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/wait.h>
#include <unistd.h>

extern char **environ;
static const char *self;
static mach_port_t ports[2];
static volatile int messages[2];

typedef struct { exception_mask_t mask; mach_port_t port; exception_behavior_t behavior; thread_state_flavor_t flavor; } action;

#define WATCHED (EXC_MASK_BAD_ACCESS | EXC_MASK_BAD_INSTRUCTION | EXC_MASK_ARITHMETIC | EXC_MASK_BREAKPOINT)

static int show(void) {
	exception_mask_t masks[EXC_TYPES_COUNT];
	mach_msg_type_number_t count = EXC_TYPES_COUNT;
	exception_handler_t handlers[EXC_TYPES_COUNT];
	exception_behavior_t behaviors[EXC_TYPES_COUNT];
	thread_state_flavor_t flavors[EXC_TYPES_COUNT];
	kern_return_t kr = task_get_exception_ports(mach_task_self(), WATCHED, masks, &count, handlers, behaviors, flavors);
	if (kr != 0) printf(" get=%d", kr);
	for (mach_msg_type_number_t i = 0; kr == 0 && i < count; i++)
		if (handlers[i] != MACH_PORT_NULL)
			printf(" [mask %#x behavior %#x flavor %d %s]", masks[i], behaviors[i], flavors[i], handlers[i] == MACH_PORT_DEAD ? "dead" : "port");
	fflush(stdout);
	return 0;
}

static void *serve(void *index) {
	int i = (int)(long)index;
	for (;;) {
		struct { mach_msg_header_t head; char room[1024]; } in;
		struct { mach_msg_header_t head; NDR_record_t ndr; kern_return_t result; } out;
		memset(&in, 0, sizeof in);
		if (mach_msg(&in.head, MACH_RCV_MSG, 0, sizeof in, ports[i], MACH_MSG_TIMEOUT_NONE, MACH_PORT_NULL) != 0) continue;
		messages[i]++;
		memset(&out, 0, sizeof out);
		out.head.msgh_bits = MACH_MSGH_BITS(MACH_MSGH_BITS_REMOTE(in.head.msgh_bits), 0);
		out.head.msgh_size = sizeof out;
		out.head.msgh_remote_port = in.head.msgh_remote_port;
		out.head.msgh_id = in.head.msgh_id + 100;
		out.ndr = NDR_record;
		out.result = KERN_FAILURE;
		mach_msg(&out.head, MACH_SEND_MSG, sizeof out, 0, MACH_PORT_NULL, MACH_MSG_TIMEOUT_NONE, MACH_PORT_NULL);
	}
	return NULL;
}

static void run(const char *name, const char *mode, const action *actions, int count, short flags) {
	posix_spawnattr_t attr;
	char *args[] = { (char *)self, (char *)mode, NULL };
	pid_t pid = -1;
	int status = 0, set = 0;
	printf("%s:", name);
	fflush(stdout);
	messages[0] = messages[1] = 0;
	posix_spawnattr_init(&attr);
	for (int i = 0; i < count && set == 0; i++)
		set = posix_spawnattr_setexceptionports_np(&attr, actions[i].mask, actions[i].port, actions[i].behavior, actions[i].flavor);
	if (set != 0) printf(" setexceptionports=%d", set);
	int error;
	if (flags & POSIX_SPAWN_SETEXEC) {
		// The port names have to be this process's own ones, so replace the process that made them.
		posix_spawnattr_setflags(&attr, flags);
		error = posix_spawn(&pid, self, NULL, &attr, args, environ);
		printf(" replace failed: %d\n", error);
		exit(1);
	}
	error = posix_spawn(&pid, self, NULL, &attr, args, environ);
	posix_spawnattr_destroy(&attr);
	if (error != 0) { printf(" spawn=%d\n", error); return; }
	waitpid(pid, &status, 0);
	usleep(100000);
	printf(" status %#x messages %d %d\n", status & ~0x80, messages[0], messages[1]);
}

int main(int argc, char **argv) {
	setvbuf(stdout, NULL, _IONBF, 0);
	self = argv[0];
	if (argc > 1 && strcmp(argv[1], "show") == 0) return show();
	if (argc > 1 && strcmp(argv[1], "crash") == 0) return *(volatile int *)16;
	mach_port_t receive_only;
	mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &receive_only);
	for (long i = 0; i < 2; i++) {
		pthread_t t;
		mach_port_allocate(mach_task_self(), MACH_PORT_RIGHT_RECEIVE, &ports[i]);
		mach_port_insert_right(mach_task_self(), ports[i], ports[i], MACH_MSG_TYPE_MAKE_SEND);
		pthread_create(&t, NULL, serve, (void *)i);
	}
	const exception_behavior_t def = EXCEPTION_DEFAULT | MACH_EXCEPTION_CODES;
	const action one = { EXC_MASK_BAD_ACCESS, ports[0], def, THREAD_STATE_NONE };
	if (argc > 1 && strcmp(argv[1], "replace") == 0) run("", "show", &one, 1, POSIX_SPAWN_SETEXEC);
	run("no action", "show", NULL, 0, 0);
	run("one action", "show", &one, 1, 0);
	run("one action, crash", "crash", &one, 1, 0);
	run("same mask twice", "crash", (action[]){ one, { EXC_MASK_BAD_ACCESS, ports[1], def, THREAD_STATE_NONE } }, 2, 0);
	run("two masks", "show", (action[]){ one, { EXC_MASK_BREAKPOINT | EXC_MASK_ARITHMETIC, ports[1], EXCEPTION_DEFAULT, THREAD_STATE_NONE } }, 2, 0);
	run("overlapping masks", "crash", (action[]){ { WATCHED, ports[1], def, THREAD_STATE_NONE }, one }, 2, 0);
	run("dead name", "show", (action[]){ { EXC_MASK_BAD_ACCESS, MACH_PORT_DEAD, def, THREAD_STATE_NONE } }, 1, 0);
	run("receive right only", "show", (action[]){ { EXC_MASK_BAD_ACCESS, receive_only, def, THREAD_STATE_NONE } }, 1, 0);
	run("no such name", "show", (action[]){ { EXC_MASK_BAD_ACCESS, 0xdeadb0, def, THREAD_STATE_NONE } }, 1, 0);
	run("mask 0", "show", (action[]){ { 0, ports[0], def, THREAD_STATE_NONE } }, 1, 0);
	run("mask 1", "show", (action[]){ { 1, ports[0], def, THREAD_STATE_NONE } }, 1, 0);
	run("mask bit 31", "show", (action[]){ { 0x80000000u, ports[0], def, THREAD_STATE_NONE } }, 1, 0);
	run("behavior 0", "show", (action[]){ { EXC_MASK_BAD_ACCESS, ports[0], 0, THREAD_STATE_NONE } }, 1, 0);
	run("behavior 99", "show", (action[]){ { EXC_MASK_BAD_ACCESS, ports[0], 99, THREAD_STATE_NONE } }, 1, 0);
	run("flavor 9999", "show", (action[]){ { EXC_MASK_BAD_ACCESS, ports[0], def, 9999 } }, 1, 0);
	kern_return_t kr = task_set_exception_ports(mach_task_self(), EXC_MASK_BREAKPOINT | EXC_MASK_BAD_ACCESS, ports[1], def, THREAD_STATE_NONE);
	printf("own ports set: %d\n", kr);
	run("inherited", "show", NULL, 0, 0);
	run("inherited, one replaced", "crash", &one, 1, 0);
	run("inherited, one cleared", "show", (action[]){ { EXC_MASK_BAD_ACCESS, MACH_PORT_NULL, def, THREAD_STATE_NONE } }, 1, 0);
	task_set_exception_ports(mach_task_self(), EXC_MASK_BREAKPOINT | EXC_MASK_BAD_ACCESS, MACH_PORT_NULL, def, THREAD_STATE_NONE);
	run("replaced process", "replace", NULL, 0, 0);
	printf("END\n");
	return 0;
}
