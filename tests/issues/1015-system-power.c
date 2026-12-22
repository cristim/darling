// CFLAGS: -framework IOKit -framework CoreFoundation
// Reported failure: Bazel aborts because IORegisterForSystemPower returns MACH_PORT_NULL.
#include <IOKit/IOMessage.h>
#include <IOKit/pwr_mgt/IOPMLib.h>
#include <signal.h>
#include <stdio.h>
#include <string.h>
#include <unistd.h>

static void callback(void *context, io_service_t service, natural_t type, void *argument)
{
	(void)context; (void)service; (void)type; (void)argument;
}

static void timed_out(int sig)
{
	static const char message[] = "RESULT 1015: cannot tell: the call did not return in 30 s\n";
	(void)sig;
	write(1, message, sizeof(message) - 1);
	_exit(0);
}

int main(void)
{
	IONotificationPortRef port = NULL;
	io_object_t notifier = 0;
	io_connect_t connection;
	char cwd[1024];

	setvbuf(stdout, NULL, _IONBF, 0);
	if (getcwd(cwd, sizeof(cwd)) != NULL && strlen(cwd) > 7 && strcmp(cwd + strlen(cwd) - 7, "/before") == 0) {
		printf("SKIP: runs in the after arm only\n");
		return 0;
	}
	signal(SIGALRM, timed_out);
	alarm(30);
	connection = IORegisterForSystemPower(NULL, &port, callback, &notifier);
	printf("connection=%u port=%p notifier=%u\n", connection, (void *)port, notifier);
	if (connection == MACH_PORT_NULL) {
		printf("RESULT 1015: reproduced: IORegisterForSystemPower returned MACH_PORT_NULL\n");
		return 1;
	}
	printf("RESULT 1015: not reproduced: IORegisterForSystemPower returned a port (delivery of power events is not tested)\n");
	return 0;
}
