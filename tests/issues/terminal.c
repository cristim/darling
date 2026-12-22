// CFLAGS:
// Issue reports that need a terminal. usage: terminal <issue>
// 539: interactive zsh with a zshrc hangs or cannot load zsh/zle (no answer to a typed command).
// 802: in bash, a partial name plus "*" and Tab crashes the shell (the shell process ends or stops answering).
// 993: "lssss", Tab, Ctrl+C, then "ls" never runs.
// 1042: the shell set with chsh is not saved (the account entry keeps the old shell).
// 1719: a UTF-8 shell shows "?" for a non-ASCII directory name, or cd into that name fails.
// Not covered: the launcher's own terminal forwarding on the Linux side; the pty here is made in the guest.
#include <errno.h>
#include <fcntl.h>
#include <poll.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/ioctl.h>
#include <sys/resource.h>
#include <sys/stat.h>
#include <sys/wait.h>
#include <time.h>
#include <unistd.h>

#define BUFFER_SIZE 65536

static int master = -1;
static pid_t child = -1;
static int child_status;
static int child_gone;
static char output[BUFFER_SIZE];
static size_t used;
static const char *issue = "?";

static void watchdog(int sig)
{
	static const char message[] = ": cannot tell: the test's own watchdog fired\n";
	(void)sig;
	write(1, "\nRESULT ", 8);
	write(1, issue, strlen(issue));
	write(1, message, sizeof(message) - 1);
	if (child > 0)
		kill(child, SIGKILL);
	_exit(0);
}

static int start(const char *directory, char *const argv[])
{
	struct winsize size = {40, 200, 0, 0};
	const char *name;

	used = 0;
	output[0] = '\0';
	child_gone = 0;
	master = posix_openpt(O_RDWR | O_NOCTTY);
	if (master < 0 || grantpt(master) != 0 || unlockpt(master) != 0 || (name = ptsname(master)) == NULL) {
		printf("RESULT %s: cannot tell: no pty: %s\n", issue, strerror(errno));
		return -1;
	}
	child = fork();
	if (child < 0) {
		printf("RESULT %s: cannot tell: fork: %s\n", issue, strerror(errno));
		return -1;
	}
	if (child == 0) {
		int slave;
		setsid();
		slave = open(name, O_RDWR);
		if (slave < 0)
			_exit(126);
		ioctl(slave, TIOCSCTTY, 0);
		ioctl(slave, TIOCSWINSZ, &size);
		dup2(slave, 0);
		dup2(slave, 1);
		dup2(slave, 2);
		if (slave > 2)
			close(slave);
		close(master);
		if (directory != NULL && chdir(directory) != 0)
			_exit(125);
		execv(argv[0], argv);
		_exit(127);
	}
	return 0;
}

static void reap(void)
{
	if (!child_gone && child > 0 && waitpid(child, &child_status, WNOHANG) == child)
		child_gone = 1;
}

// Reads for up to the given time and appends to output.
static void pump(int milliseconds)
{
	struct pollfd descriptor = {master, POLLIN, 0};
	char chunk[4096];
	ssize_t got, i;

	if (poll(&descriptor, 1, milliseconds) <= 0) {
		reap();
		return;
	}
	got = read(master, chunk, sizeof(chunk));
	if (got <= 0) {
		usleep(milliseconds * 1000);
		reap();
		return;
	}
	if (used + got >= BUFFER_SIZE - 1) {
		memmove(output, output + used / 2, used - used / 2);
		used -= used / 2;
	}
	for (i = 0; i < got; i++)
		output[used++] = chunk[i] ? chunk[i] : ' ';
	output[used] = '\0';
}

static void settle(int seconds)
{
	time_t end = time(NULL) + seconds;
	while (time(NULL) <= end)
		pump(100);
}

static int expect(const char *marker, int seconds)
{
	time_t end = time(NULL) + seconds;
	while (time(NULL) <= end) {
		if (strstr(output, marker) != NULL)
			return 1;
		pump(100);
		if (child_gone) {
			pump(100);
			return strstr(output, marker) != NULL;
		}
	}
	return 0;
}

static void type_text(const char *text)
{
	if (write(master, text, strlen(text)) < 0)
		printf("write to the pty failed: %s\n", strerror(errno));
}

static void finish(void)
{
	reap();
	if (!child_gone && child > 0) {
		int i;
		kill(-child, SIGKILL);
		kill(child, SIGKILL);
		for (i = 0; i < 50 && !child_gone; i++) {
			pump(100);
			reap();
		}
	}
	close(master);
}

static void dump(void)
{
	const char *from = used > 2000 ? output + used - 2000 : output;
	printf("---- terminal output (end) ----\n%s\n---- end ----\n", from);
}

static void write_file(const char *path, const char *text, mode_t mode)
{
	FILE *file = fopen(path, "w");
	if (file == NULL) {
		printf("cannot write %s: %s\n", path, strerror(errno));
		return;
	}
	fputs(text, file);
	fclose(file);
	chmod(path, mode);
}

static int zsh_zle(const char *directory)
{
	char *const argv[] = {"/bin/zsh", "-i", NULL};
	char path[1024];
	int answered, load_failed, running;

	snprintf(path, sizeof(path), "%s/.zshrc", directory);
	write_file(path, "zmodload zsh/zle\nautoload -Uz compinit && compinit -u\nbindkey -e\nPS1='P> '\n", 0644);
	setenv("ZDOTDIR", directory, 1);
	if (start(directory, argv) != 0)
		return 0;
	settle(3);
	type_text("echo M$((6*7))\r");
	answered = expect("M42", 45);
	load_failed = strstr(output, "failed to load module") != NULL;
	reap();
	running = !child_gone;
	finish();
	dump();
	if (load_failed || (!answered && running)) {
		printf("RESULT 539: reproduced: answered=%d, still running=%d, 'failed to load module'=%d\n", answered, running, load_failed);
		return 1;
	}
	if (!answered) {
		printf("RESULT 539: cannot tell: zsh ended without answering\n");
		return 0;
	}
	printf("RESULT 539: not reproduced: interactive zsh with a zshrc that loads zsh/zle answers\n");
	return 0;
}

static int bash_glob_tab(const char *directory)
{
	char *const argv[] = {"/bin/bash", "--norc", "-i", NULL};
	static const char *const typed[] = {"./progr*\t", "ls progr*\t", "bas*\t\t", "ls /usr/bin/pyth*\t"};
	char path[1024], line[64], marker[32];
	int round;

	snprintf(path, sizeof(path), "%s/program_one", directory);
	write_file(path, "#!/bin/sh\n", 0755);
	snprintf(path, sizeof(path), "%s/program_two", directory);
	write_file(path, "#!/bin/sh\n", 0755);
	if (start(directory, argv) != 0)
		return 0;
	settle(2);
	type_text("echo UP$((1+2))\r");
	if (!expect("UP3", 30)) {
		finish();
		dump();
		printf("RESULT 802: cannot tell: bash gave no first prompt\n");
		return 0;
	}
	for (round = 0; round < 12; round++) {
		type_text(typed[round % 4]);
		settle(1);
		type_text("\005\025");
		snprintf(line, sizeof(line), "echo R%d_$((1+1))\r", round);
		snprintf(marker, sizeof(marker), "R%d_2", round);
		type_text(line);
		// "Display all N possibilities?" takes the first key as its answer
		if (!expect(marker, 10)) {
			type_text("n\005\025");
			type_text(line);
		}
		if (!expect(marker, 10)) {
			reap();
			dump();
			printf("RESULT 802: reproduced: round %d, bash %s after \"%s\"\n", round,
				child_gone ? "ended" : "stopped answering", round % 4 == 0 ? "./progr*<Tab>" : typed[round % 4]);
			finish();
			return 1;
		}
	}
	finish();
	printf("RESULT 802: not reproduced: 12 rounds of glob plus Tab, bash still answers\n");
	return 0;
}

static int tab_interrupt_one(const char *directory, char *const argv[])
{
	int answered;

	if (start(directory, argv) != 0)
		return -1;
	settle(3);
	type_text("echo UP$((1+2))\r");
	if (!expect("UP3", 20)) {
		finish();
		dump();
		return -1;
	}
	type_text("lssss");
	settle(1);
	type_text("\t");
	settle(3);
	type_text("\003");
	settle(1);
	type_text("ls /usr/bin/true && echo DONE$((40+2))\r");
	answered = expect("DONE42", 20);
	finish();
	if (!answered)
		dump();
	return answered;
}

static int tab_interrupt(const char *directory)
{
	char *const bash[] = {"/bin/bash", "-i", NULL};
	char *const zsh[] = {"/bin/zsh", "-i", NULL};
	char path[1024];
	int with_bash, with_zsh;

	snprintf(path, sizeof(path), "%s/.zshrc", directory);
	write_file(path, "", 0644);
	setenv("ZDOTDIR", directory, 1);
	with_bash = tab_interrupt_one(directory, bash);
	with_zsh = tab_interrupt_one(directory, zsh);
	if (with_bash == 0 || with_zsh == 0) {
		printf("RESULT 993: reproduced: stuck after Tab, Ctrl+C (bash ok=%d, zsh ok=%d)\n", with_bash, with_zsh);
		return 1;
	}
	if (with_bash < 0 || with_zsh < 0) {
		printf("RESULT 993: cannot tell: no first prompt (bash=%d, zsh=%d; -1 means none)\n", with_bash, with_zsh);
		return 0;
	}
	printf("RESULT 993: not reproduced: bash and zsh run the next command\n");
	return 0;
}

// A new process each time, so that no cached account entry is read.
static void account_shell(char *shell, size_t size)
{
	FILE *pipe = popen("/usr/bin/id -P", "r");
	char line[2048], *field;

	shell[0] = '\0';
	if (pipe == NULL)
		return;
	if (fgets(line, sizeof(line), pipe) != NULL && (field = strrchr(line, ':')) != NULL) {
		field[strcspn(field, "\n")] = '\0';
		snprintf(shell, size, "%s", field + 1);
	}
	pclose(pipe);
}

// Runs chsh -s; returns its exit status, -1 if it did not finish. Sets *asked if it asked for a password.
static int run_chsh(const char *shell, int *asked)
{
	char *const argv[] = {"/usr/bin/chsh", "-s", (char *)shell, NULL};
	time_t end = time(NULL) + 15;
	int answered = 0, status = -1;

	if (start(NULL, argv) != 0)
		return -1;
	while (!child_gone && time(NULL) <= end) {
		pump(200);
		if (!answered && strstr(output, "assword") != NULL) {
			*asked = answered = 1;
			type_text("\r");
		}
	}
	if (child_gone && WIFEXITED(child_status))
		status = WEXITSTATUS(child_status);
	finish();
	dump();
	return status;
}

static int chsh_persists(void)
{
	char before[1024], after[1024];
	const char *wanted;
	int asked = 0, status;

	if (access("/usr/bin/chsh", X_OK) != 0) {
		printf("RESULT 1042: cannot tell: no /usr/bin/chsh\n");
		return 0;
	}
	account_shell(before, sizeof(before));
	if (before[0] == '\0') {
		printf("RESULT 1042: cannot tell: 'id -P' prints no account entry\n");
		return 0;
	}
	wanted = strcmp(before, "/bin/bash") == 0 ? "/bin/zsh" : "/bin/bash";
	status = run_chsh(wanted, &asked);
	account_shell(after, sizeof(after));
	printf("shell before=%s wanted=%s after=%s chsh status=%d asked for password=%d\n", before, wanted, after, status, asked);
	if (strcmp(after, wanted) == 0) {
		int again = 0;
		run_chsh(before, &again);
		printf("RESULT 1042: not reproduced: the account entry, which a new 'darling shell' reads, now has %s\n", wanted);
		return 0;
	}
	if (status == 0 && after[0] != '\0') {
		printf("RESULT 1042: reproduced: chsh reports success, account shell still %s\n", after);
		return 1;
	}
	printf("RESULT 1042: cannot tell: chsh status %d (asked for a password=%d), shell '%s'\n", status, asked, after);
	return 0;
}

// The report shows the name as "c??": a c followed by a combining cedilla (two bytes), the form macOS
// disk images use, while a keyboard types the precomposed letter. macOS finds the file either way.
static int unicode_names(const char *directory)
{
	// precomposed (U+00E7) and decomposed (c, U+0327) cedilla
	static const char composed[] = "Install Fa\303\247ade.app";
	static const char decomposed[] = "Second Fac\314\247ade.app";
	static const char decomposed_typed_composed[] = "Second Fa\303\247ade.app";
	char path[1024], script[1024];
	char *argv[] = {"/bin/zsh", "-f", "-c", script, NULL};
	int listed, question_marks, same_bytes, typed_composed, not_found;

	snprintf(path, sizeof(path), "%s/%s", directory, composed);
	if (mkdir(path, 0755) != 0 && errno != EEXIST) {
		printf("RESULT 1719: cannot tell: mkdir of a precomposed name failed: %s\n", strerror(errno));
		return 0;
	}
	snprintf(path, sizeof(path), "%s/%s", directory, decomposed);
	if (mkdir(path, 0755) != 0 && errno != EEXIST) {
		printf("RESULT 1719: cannot tell: mkdir of a decomposed name failed: %s\n", strerror(errno));
		return 0;
	}
	snprintf(script, sizeof(script),
		"ls; (cd '%s') && echo C1=$((40+2)); (cd '%s') && echo C2=$((40+2)); (cd '%s') && echo C3=$((40+2)); echo END$((1+1))",
		composed, decomposed, decomposed_typed_composed);

	printf("LANG inherited from the shell: %s\n", getenv("LANG") != NULL ? getenv("LANG") : "(unset)");
	if (start(directory, argv) == 0) {
		expect("END2", 10);
		finish();
		printf("with the inherited environment (for information):\n");
		dump();
	}
	setenv("LANG", "en_US.UTF-8", 1);
	setenv("LC_CTYPE", "en_US.UTF-8", 1);
	unsetenv("LC_ALL");
	if (start(directory, argv) != 0)
		return 0;
	if (!expect("END2", 20)) {
		finish();
		dump();
		printf("RESULT 1719: cannot tell: the shell did not finish\n");
		return 0;
	}
	finish();
	dump();
	listed = strstr(output, composed) != NULL && strstr(output, decomposed) != NULL;
	question_marks = strstr(output, "Fa??ade") != NULL || strstr(output, "Fac??ade") != NULL;
	same_bytes = strstr(output, "C1=42") != NULL && strstr(output, "C2=42") != NULL;
	typed_composed = strstr(output, "C3=42") != NULL;
	not_found = strstr(output, "no such file or directory") != NULL;
	if (question_marks || not_found) {
		printf("RESULT 1719: reproduced: UTF-8 locale, ls shows question marks=%d; cd says no such directory=%d (same bytes work=%d, precomposed for a decomposed name works=%d)\n",
			question_marks, not_found, same_bytes, typed_composed);
		return 1;
	}
	if (listed && same_bytes && typed_composed) {
		printf("RESULT 1719: not reproduced: ls shows both names and cd finds them in either form\n");
		return 0;
	}
	printf("RESULT 1719: cannot tell: listed=%d same bytes=%d other form=%d without a known message\n",
		listed, same_bytes, typed_composed);
	return 0;
}

int main(int argc, char **argv)
{
	struct rlimit no_core = {0, 0};
	char cwd[1024], directory[1024];
	const char *home = getenv("HOME");

	setvbuf(stdout, NULL, _IONBF, 0);
	setrlimit(RLIMIT_CORE, &no_core);
	if (argc < 2) {
		printf("usage: terminal <issue>\n");
		return 2;
	}
	issue = argv[1];
	// the two arms run the same Darling, so one of them is enough
	if (getcwd(cwd, sizeof(cwd)) != NULL && strlen(cwd) > 7 && strcmp(cwd + strlen(cwd) - 7, "/before") == 0) {
		printf("SKIP: runs in the after arm only\n");
		return 0;
	}
	signal(SIGALRM, watchdog);
	alarm(110);
	setenv("TERM", "xterm", 1);
	snprintf(directory, sizeof(directory), "%s/issue-%s", home != NULL ? home : "/tmp", issue);
	mkdir(directory, 0755);

	if (strcmp(issue, "539") == 0)
		return zsh_zle(directory);
	if (strcmp(issue, "802") == 0)
		return bash_glob_tab(directory);
	if (strcmp(issue, "993") == 0)
		return tab_interrupt(directory);
	if (strcmp(issue, "1042") == 0)
		return chsh_persists();
	if (strcmp(issue, "1719") == 0)
		return unicode_names(directory);
	printf("unknown issue %s\n", issue);
	return 2;
}
