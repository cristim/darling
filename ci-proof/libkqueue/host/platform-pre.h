/* platform.c only: stand in for F_GETPATH, which the guest resolves */
#include <fcntl.h>
#include <stdarg.h>
#define F_GETPATH 0x7f50
int shim_fcntl(int fd, int cmd, ...);
#define fcntl shim_fcntl
