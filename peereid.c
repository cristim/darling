#include <errno.h>
#include <stdio.h>
#include <string.h>
#include <sys/socket.h>
#include <unistd.h>
__attribute__((noinline)) static void dirty(int v) { volatile char b[4096]; for (int i = 0; i < 4096; i++) b[i] = v; }
static void ask(const char *n, int s) { uid_t u = 12345; gid_t g = 12345; errno = 0; int r = getpeereid(s, &u, &g); printf("%s: %d errno %d uid %s\n", n, r, errno, u == 12345 ? "untouched" : u == geteuid() ? "own" : "other"); }
int main(void) {
  int udp = socket(AF_INET, SOCK_DGRAM, 0), l[2]; socketpair(AF_UNIX, SOCK_STREAM, 0, l);
  dirty(0x55); ask("udp, stack of 0x55", udp);
  dirty(0); ask("udp, stack of 0", udp);
  ask("local", l[0]); ask("udp right after local", udp);
}
