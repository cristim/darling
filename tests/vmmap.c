// CFLAGS: -w
/*
 * Copyright (C) 2026 Lubos Dolezel
 *
 * vmmap lists the regions of another process: their protection, sharing, file and size.
 * On macOS it has to run as root. An argument names another vmmap than /usr/bin/vmmap.
 */
#include <fcntl.h>
#include <limits.h>
#include <signal.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/mman.h>
#include <sys/wait.h>
#include <unistd.h>

static int failures;
static pid_t child;
static char path[] = "/tmp/vmmap-test.XXXXXX";

static void check(int ok, const char *what)
{
    printf("%s: %s\n", ok ? "PASS" : "FAIL", what);
    failures += !ok;
}

static char *run(const char *command, int *status)
{
    static char output[4 << 20];
    FILE *pipe = popen(command, "r");
    size_t length = pipe ? fread(output, 1, sizeof(output) - 1, pipe) : 0;
    output[length] = '\0';
    // the rest, so that the command does not end with SIGPIPE
    char rest[4096];
    while (pipe && fread(rest, 1, sizeof(rest), pipe) > 0) {}
    int result = pipe ? pclose(pipe) : -1;
    *status = WIFEXITED(result) ? WEXITSTATUS(result) : -1;
    return output;
}

// the line of the region that contains this address
static const char *lineOf(const char *output, const void *address)
{
    static char line[2 * PATH_MAX];
    for (const char *at = output; *at; at += strcspn(at, "\n"), at += *at == '\n') {
        snprintf(line, sizeof(line), "%.*s", (int)strcspn(at, "\n"), at);
        // the type can hold spaces, so look for the first "start-end" after it
        for (char *word = line; (word = strchr(word, ' ')) != NULL; word++) {
            unsigned long long start, end;
            int used = 0;
            if (sscanf(word, " %llx-%llx%n", &start, &end, &used) == 2 && used > 0
                && start <= (unsigned long)address && (unsigned long)address < end)
                return line;
        }
    }
    return "";
}

static void onAlarm(int number)
{
    (void)number;
    static const char text[] = "FAIL: vmmap does not end\n";
    write(1, text, sizeof(text) - 1);
    kill(child, SIGKILL);
    unlink(path);
    _exit(1);
}

int main(int argc, char **argv)
{
    const char *tool = argc > 1 ? argv[1] : "/usr/bin/vmmap";
    char real[PATH_MAX];
    int fd = mkstemp(path);
    size_t page = getpagesize(), size = 16 * page;
    if (fd < 0 || ftruncate(fd, size) != 0 || realpath(path, real) == NULL) {
        perror(path);
        return 1;
    }
    char *plain = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_ANON | MAP_PRIVATE, -1, 0);
    char *shared = mmap(NULL, size, PROT_READ | PROT_WRITE, MAP_ANON | MAP_SHARED, -1, 0);
    char *file = mmap(NULL, size, PROT_READ, MAP_PRIVATE, fd, 0);
    if (plain == MAP_FAILED || shared == MAP_FAILED || file == MAP_FAILED) {
        perror("mmap");
        unlink(path);
        return 1;
    }
    // inaccessible on both sides, so that the region is not joined with another
    mprotect(plain, page, PROT_NONE);
    mprotect(plain + size - page, page, PROT_NONE);
    memset(plain + page, 1, 2 * page);

    int written[2];
    if (pipe(written) != 0) {
        perror("pipe");
        unlink(path);
        return 1;
    }
    fflush(stdout);
    child = fork();
    if (child == 0) {
        plain[page] = 2;
        write(written[1], "x", 1);
        for (;;)
            pause();
    }

    if (child < 0) {
        perror("fork");
        unlink(path);
        return 1;
    }

    signal(SIGALRM, onAlarm);
    alarm(90);
    close(written[1]);
    char byte;
    if (read(written[0], &byte, 1) != 1)
        printf("the child ended early\n");
    char command[PATH_MAX + 100];
    int status;
    snprintf(command, sizeof(command), "%s -interleaved %d -wide 2>&1", tool, child);
    const char *output = run(command, &status);
    check(status == 0, "exit code");
    if (status != 0)
        printf("%.500s\n", output);

    const char *line = lineOf(output, plain + page);
    check(strstr(line, "rw-/") != NULL, "a private region is readable and writable");
    check(*line != '\0' && strstr(line, "mapped file") == NULL && strchr(line, '/') == strrchr(line, '/'), "it has no file");
    char vsize[32];
    snprintf(vsize, sizeof(vsize), "%5zuK", 14 * page / 1024);
    check(strstr(line, vsize) != NULL, "its size");
    const char *sizes = strchr(line, '[');
    double resident = 0, dirty = 0;
    check(sizes && sscanf(sizes, "[ %*lf%*c %lf%*c %lf%*c", &resident, &dirty) == 2 && resident > 0 && dirty > 0, "its resident and dirty memory");
    printf("  %s\n", line);
    line = lineOf(output, plain);
    check(strstr(line, "---/") != NULL, "an inaccessible region");
    printf("  %s\n", line);
    line = lineOf(output, shared);
    check(strstr(line, "rw-/") != NULL && (strstr(line, "SM=SHM") != NULL || strstr(line, "SM=ALI") != NULL) && strstr(line, "mapped file") == NULL, "a shared region without a file");
    printf("  %s\n", line);
    line = lineOf(output, file);
    check(strstr(line, "mapped file") == line && strstr(line, "r--/") != NULL && strstr(line, real) != NULL, "a mapped file and its path");
    printf("  %s\n", line);
    line = lineOf(output, (const void *)main);
    check(strstr(line, "__TEXT") == line && strstr(line, "r-x/") != NULL, "the program's code");
    printf("  %s\n", line);
    line = lineOf(output, &status);
    check(strstr(line, "Stack") == line, "the stack");
    printf("  %s\n", line);

    snprintf(command, sizeof(command), "%s %d 2>&1", tool, child);
    output = run(command, &status);
    const char *readOnly = strstr(output, "==== Non-writable regions"), *writable = strstr(output, "==== Writable regions");
    check(readOnly && writable && readOnly < writable, "two lists without -interleaved");
    check(writable && *lineOf(writable, plain + page) != '\0' && *lineOf(writable, file) == '\0', "each region is in the right one");

    kill(child, SIGSTOP);
    waitpid(child, NULL, WUNTRACED);
    snprintf(command, sizeof(command), "%s -interleaved %d 2>&1", tool, child);
    output = run(command, &status);
    check(status == 0 && *lineOf(output, file) != '\0', "a stopped process");
    kill(child, SIGCONT);

    kill(child, SIGKILL);
    waitpid(child, NULL, 0);
    snprintf(command, sizeof(command), "%s 99999999 2>&1", tool);
    run(command, &status);
    check(status > 0 && status != 127, "a process that does not exist");
    unlink(path);
    return failures != 0;
}
