#ifndef _MLDR_FEX_DLSYM32_H_
#define _MLDR_FEX_DLSYM32_H_

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>
#include "fex_bridge.h"

#ifndef DARLING_FEX_DLSYM_SYSCALL_BASE
#define DARLING_FEX_DLSYM_SYSCALL_BASE 0x44420000U
#endif
#ifndef DARLING_FEX_DLSYM_MAX_SLOTS
#define DARLING_FEX_DLSYM_MAX_SLOTS    2048U
#endif

#ifdef __cplusplus
extern "C" {
#endif

#define FEX_DLSYM32_MAX_ARGS 32U

struct fex_aapcs64_ret { uint64_t x0; uint64_t d0_bits; };

struct fex_dlsym32_sig {
	const char* name;
	const char* sig;
};

// A host function that reads its own arguments off the guest stack (st->esp) and sets the guest-visible result in st
// (eax, edx and ret_flags, fpu_ret_bits); it returns 0 or a negative errno as fex_dlsym32_marshal_call does.
// `host_target` is the host function the guest resolved under the thunk's name; never NULL for a row that needs_host.
typedef int (*fex_dlsym32_thunk_fn)(struct fex_i386_state* st, void* host_target);

typedef uint32_t (*fex_dlsym32_wrap_fn_t)(void* host_sym, const char* sym_name, const char* sig);

struct fex_aapcs64_ret fex_aapcs64_invoke(const void* fn, const uint64_t gp_regs[8], const uint64_t fp_regs[8],
	const uint64_t* stack_args, size_t n_stack);
const char* fex_dlsym32_lookup_sig(const char* name);
const char* fex_dlsym32_gl_lookup_sig(const char* name);
const struct fex_dlsym32_sig* fex_dlsym32_base_sigs(size_t* count);
const struct fex_dlsym32_sig* fex_dlsym32_gl_sigs(size_t* count);
bool fex_dlsym32_sig_valid(const char* sig);
int fex_dlsym32_marshal_call(const void* fn, const char* sym_name, const char* sig, struct fex_i386_state* st,
	fex_dlsym32_wrap_fn_t wrap_proc);

// Wraps a resolved host symbol for an i386 guest: returns < 4 GiB data addresses directly (refusing >= 4 GiB
// STT_OBJECT/STT_COMMON/STT_TLS symbols with 0 and err_out), and wraps functions in < 4 GiB RX int $0x80 stubs.
// A thunk name wins by name alone and gets sym_addr as host_target; a needs_host thunk with none is refused (0, err_out).
uint32_t fex_dlsym32_wrap(void* sym_addr, const char* sym_name, char* err_out, size_t err_cap);

// Copies the NUL-terminated guest string at `addr` into dst; -EFAULT for an unreadable or NULL one, -ENAMETOOLONG if it
// does not fit in `cap`.
int fex_dlsym32_copy_cstr(uint32_t addr, char* dst, size_t cap);

long fex_dlsym32_dispatch(uint32_t slot, struct fex_i386_state* state);

void fex_dlsym32_fork_lock(void);
void fex_dlsym32_fork_unlock(bool is_child);
void fex_dlsym32_fork_reset(void);

#ifdef __cplusplus
}
#endif

#endif // _MLDR_FEX_DLSYM32_H_
