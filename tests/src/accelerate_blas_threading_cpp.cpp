// CFLAGS: -framework Accelerate
// A C++ caller of the threading functions: the declarations must have C linkage.
#include <Accelerate/Accelerate.h>
#include <cstdio>

int main()
{
    const bool ok = BLASSetThreading(BLAS_THREADING_SINGLE_THREADED) == 0
        && BLASGetThreading() == BLAS_THREADING_SINGLE_THREADED;
    std::printf("accelerate_blas_threading_cpp: %s\n", ok ? "PASS" : "FAIL");
    return !ok;
}
