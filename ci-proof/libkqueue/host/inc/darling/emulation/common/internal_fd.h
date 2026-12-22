#include <fcntl.h>
#include <unistd.h>
static inline int darling_internal_fd(int fd) { if (fd < 0) return fd; int h = fcntl(fd, F_DUPFD_CLOEXEC, 1000); if (h < 0) return fd; close(fd); return h; }
