#ifndef _MLDR_FEX_X11_THUNKS_H_
#define _MLDR_FEX_X11_THUNKS_H_

#include <stddef.h>
#include "fex_dlsym32.h"

#ifdef __cplusplus
extern "C" {
#endif

struct fex_dlsym32_thunk {
	const char* name;
	fex_dlsym32_thunk_fn fn;
};

// The host-side stand-ins for libX11 functions the i386 guest cannot reach through a signature. Sorted by name.
const struct fex_dlsym32_thunk* fex_x11_thunks(size_t* count);
fex_dlsym32_thunk_fn fex_x11_thunk_lookup(const char* name);

#ifdef __cplusplus
}
#endif

#endif // _MLDR_FEX_X11_THUNKS_H_
