// CFLAGS: -O1
/* SPDX-License-Identifier: GPL-3.0-only */

/* Process start cost: spawns a program N times and prints the median and the minimum of the wall time and of the
 * child's CPU time (user + system, from wait4), in milliseconds.
 *
 *   proc-start-bench [-a] N program [argument...]
 *                                              one line: <median wall> <min wall> <median cpu> <min cpu>;
 *                                              -a accepts any exit status (the cost is the start, not the result)
 *   proc-start-bench --noop                    does nothing, exits 0: the tiny program to time
 *   proc-start-bench                           smoke test: 3 runs of /usr/bin/true, then of itself with --noop
 *
 * The child inherits the environment, so DYLD_* and DARLING_* knobs set by the caller apply to it. */
#include <errno.h>
#include <spawn.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/wait.h>
#include <time.h>

extern char **environ;

#define MAX_RUNS 200

static int any_status;

static double ms(struct timeval tv)
{
	return tv.tv_sec * 1000.0 + tv.tv_usec / 1000.0;
}

static double now_ms(void)
{
	struct timespec ts;
	clock_gettime(CLOCK_MONOTONIC, &ts);
	return ts.tv_sec * 1000.0 + ts.tv_nsec / 1e6;
}

static int cmp(const void *a, const void *b)
{
	double x = *(const double *)a, y = *(const double *)b;
	return (x > y) - (x < y);
}

static double median(double *v, int n)
{
	qsort(v, n, sizeof(*v), cmp);
	return n % 2 ? v[n / 2] : (v[n / 2 - 1] + v[n / 2]) / 2;
}

/* 0 when every run exited 0 */
static int measure(int runs, char **argv, double out[4])
{
	double wall[MAX_RUNS], cpu[MAX_RUNS];
	for (int i = 0; i < runs; ++i) {
		pid_t pid;
		int status;
		struct rusage ru;
		double start = now_ms();
		int err = posix_spawn(&pid, argv[0], NULL, NULL, argv, environ);
		if (err != 0) {
			fprintf(stderr, "cannot spawn %s: %s\n", argv[0], strerror(err));
			return 1;
		}
		if (wait4(pid, &status, 0, &ru) != pid) {
			fprintf(stderr, "wait4 %s: %s\n", argv[0], strerror(errno));
			return 1;
		}
		wall[i] = now_ms() - start;
		cpu[i] = ms(ru.ru_utime) + ms(ru.ru_stime);
		if (!WIFEXITED(status) || (!any_status && WEXITSTATUS(status) != 0)) {
			fprintf(stderr, "%s did not exit 0 (status %d)\n", argv[0], status);
			return 1;
		}
	}
	out[0] = median(wall, runs);
	out[1] = wall[0];
	out[2] = median(cpu, runs);
	out[3] = cpu[0];
	return 0;
}

int main(int argc, char **argv)
{
	double r[4];
	if (argc == 2 && strcmp(argv[1], "--noop") == 0)
		return 0;
	if (argc >= 4 && strcmp(argv[1], "-a") == 0) {
		any_status = 1;
		++argv;
		--argc;
	}
	if (argc >= 3) {
		int runs = atoi(argv[1]);
		if (runs < 1 || runs > MAX_RUNS) {
			fprintf(stderr, "N must be 1..%d\n", MAX_RUNS);
			return 2;
		}
		if (measure(runs, argv + 2, r) != 0)
			return 1;
		printf("%.1f %.1f %.1f %.1f\n", r[0], r[1], r[2], r[3]);
		return 0;
	}
	char *truth[] = { "/usr/bin/true", NULL };
	char *self[] = { argv[0], "--noop", NULL };
	if (measure(3, truth, r) != 0 || measure(3, self, r) != 0)
		return 1;
	printf("PASS smoke: wall %.1f ms, cpu %.1f ms\n", r[0], r[2]);
	return 0;
}
