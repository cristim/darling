# Known issues: FEX x86 harness (`emu/fex/macos/fex_host.cpp`)

- 4K-over-16K page protection enforcement (`gmem_set_strict(1)`, `fex_mem_emu.h`, `GuardedCodeViews`, `CanReadGuestCode`, `GuestMemAccess`) is now wired for Mach-O `x86_64` and `i386` guests (`tests/mldr/macos/x86guest/prot4k_run.sh`). Flat non-Mach-O test images still bypass `gmem`, the harness still runs one guest thread, and x86_64 `GuestBase` address masking / sandboxing remains open (`PROVENANCE.md`).
- No test can show these with one guest thread, so a defect in them passes the suites: the split-lock setting
  (`StrictInProcessSplitLocks`) and the change count of the second host page of an access that crosses into it. The memory
  order of the table lock has no test either.
- While one thread holds a mixed page raised, a forbidden access by another thread to a neighbouring 4K page succeeds. A
  `mprotect` that closes a page while a host call holds it pinned is not deferred. A change inside a short user-mode copy
  makes that copy fault (exit 70). A blocked `read` returns EFAULT if the whole host page closes, and succeeds into the
  closed 4K page if a neighbour keeps the host page open.
- `fldt` and `fstpt` on a mixed page exit 70 (insn 0x4d404002 is not emulated).
- A `vm_allocate` or `mach_port_allocate` result word that is not writable already at entry gives KERN_INVALID_ADDRESS; macOS
  gives 0xa (KERN_MEMORY_ERROR).
- Raise counts are 16 bits: 64 threads in `readv`/`writev` with 1024 iovecs on one host page would use them up and get a
  false EFAULT.
- x86_64 and i386: a block on a page the guest can write is verified against its bytes at every entry (`NeedsCodeValidation`), so
  a store or read() into it is seen (`stale G`, `stale H`). Translated code still goes stale when the page is not writable through
  its own mapping: `stale_known MODE FILE`, built like `stale.c` and run by no suite, gives 11 where macOS gives 12 for `S` (a
  store through a second MAP_SHARED mapping of the file), `F` (the same with clflush and cpuid) and `P` (pwrite to the mapped
  file). ppc runs G and H correctly because Dolphin verifies every block at entry; S, F and P were not run there.
- Cost of that check: it reads the code through gmem. When the guest has mapped all four 4K pages of the code's 16K host page, a
  one-block loop run 200000 times takes 0.01 s of CPU on RW code, as on RX. When only some are mapped, strict mode leaves the host
  page PROT_NONE and every load of the check is emulated: the same loop takes 2.6 to 4.3 s of CPU on x86_64 and on i386 (13 to 22 us
  per entry; 0.01 s before the check). Code on RW pages that shares its 16K host page with unmapped pages (a small JIT arena, packed
  code in a data segment) is slow here. i386 `__IMPORT` stubs would be too, but `macho_map.c` refuses every segment that is both
  writable and executable; when it learns to load them, bind eagerly and then make `__IMPORT` read-only.
- `stale_known X`: an RX page changed to PROT_READ and then called runs, where macOS faults (status 70 wanted, 11 seen). FEX runs
  non-executable pages and gmem never passes X to the host.
- ppc: an mprotect NONE of a 4K page inside a readable 16K host page does not fault on a call (gmem union mode). x86_64 and i386
  run gmem in strict mode, where the host page becomes PROT_NONE and the call faults.
- The descriptor and path rules prevent accidents; they are not a sandbox. A guest opens any host path the user may, /dev/tty included, and F_GETPATH on descriptors 0 to 2 returns host paths. The /dev/fd check runs before the open, so a rename in between can defeat it.
- With the working directory in /dev/fd every relative name gives EACCES, `..` too; macOS resolves them.
- A second devfs mount has its own fd directory, which the /dev/fd check does not know.
- A relative symlink opened by inode (/.vol/<dev>/<inode>) is followed from the wrong directory, so one that leads to /dev/fd is not refused.
- A symlink whose directory plus relative target reaches PATH_MAX, a chain of 8 or more links, and a link loop give EACCES; macOS opens the first two (up to its own limit) and gives ELOOP for the loop.
- mmap accepts a dup of descriptors 0 to 2 in any direction: a shared map of a dup of 0 can write a stdin file that the host opened read-write, also after a later mprotect, and a private map of a dup of 1 or 2 reads its file if the host opened it read-write.
- Writing to a dup of descriptor 0, or reading a dup of 1 or 2, gives EBADF even on a read-write terminal; macOS allows it.
- A buffer outside the guest window ends the process with status 70 in read, write, pread, pwrite, fstat and others, where macOS returns EFAULT.
- An exit status above 255, or 70, ends with status 70; macOS keeps the low 8 bits.
- i386 SYSCALL (0F 05) does nothing and raises no fault.
- readv and writev list every 16K page of every iovec: 1024 large overlapping ones can take gigabytes of host memory.

# Known issues: Mach layer M0 (`machsrv`, `libsystem_mach.c`)

- machsrv's allowlist is accident prevention, not a security boundary: guest and launcher share one IPC space. The scan in
  `tests/mldr/macos/machlaunch_run.sh` found no send right to the real launchd behind `machsrv --run` (the only send right to a
  message queue is machsrv's), but host libSystem in that process could acquire one later.
- A host client using the public `bootstrap_look_up` against our server got kr 22 (`probes/mach/run.sh`, `e2_hostclient`); the cause
  is unexplained and nothing in M0 depends on it. Our own request and reply bytes work.
- Services launchd hands out SIGKILL a sender whose reply port is a plain receive port (see PROVENANCE, reply-port kind). Our
  `mach_reply_port` gives such a port, so a guest cannot yet message a proxied service; M1 needs `MPO_REPLY_PORT` reply ports.
- `bootstrap_port` and `mach_task_self_` were not exported in M0 (fixed in M2: exported in `libSystem.tbd` and initialized in `libsystem_dyld.c:libsystem_init()` when running under dyld; M0 launcher unit guests built with `-DLS_UNIT_TEST` still use `task_get_special_port` and `mach_task_self()`).
- `mach_msg` to a kernel object needs a reply port and a receive size (a send-only call returns KERN_INVALID_ARGUMENT), and every
  send costs one extra `mach_port_kobject` round trip to classify the destination.
- `dyld-port/run.sh` does not start its guest through machsrv yet (needs the full dyld build, not run here).
- Deliberate-kill probes (`MACH_KILLS=1`) leave crash reports in `~/Library/Logs/DiagnosticReports`.

# Known issues: Mach layer M1 (`machsrv` register, check_in, `--lock`)

- No cross-invocation rendezvous: one `machsrv` serves one guest tree, and `--lock FILE` only stops a second helper from starting
  on the same lock file (exit 5). A second `dmac run` cannot find a running helper's table; that needs a name in the real launchd
  or a port hand-over (M4), both of which touch the host namespace.
- The register ok-reply, the error codes (1101, 1102, 1103, 1105) and the check_in reply are ours and were never compared with a real
  launchd (answering a real register changes launchd state). Host public-API clients get kr 22 behind our server, so no real client
  has validated them.
- The register request's service port is read from descriptor 0: descriptor 1 is observed to be the domain port, so 0 is the port by elimination.
- Dead names are purged only when a request arrives (no notification port); an idle table can hold a dead entry until then.

# Known issues: Mach layer M2 (`libsystem/`, `dyld-port/rt/rt_mach.c`)

- `mach_msg_overwrite` in `dyld-port/rt/rt_mach.c` supports only in-place receive (`!rm || rm == m`) in raw trap `-47` mode; calls supplying a separate receive buffer (`rm && rm != m`) return `KR_NOT_SUPPORTED` (`46`). In `fallback` mode (`darling_mach_ops`), `mach_msg_overwrite` forwards directly to the host `-lSystem` implementation.
- `dyld-port/run.sh` itself still does not launch its test sequence through `machsrv`; real guest `dyld` + `machsrv` integration (`mach_task_self_`, `bootstrap_port`, `bootstrap_register`, `bootstrap_look_up`, allowlist rejection) is covered by `tests/mldr/macos/libsystem_m2.sh` and `tests/mldr/macos/mach_m3.sh`.

# Known issues: Mach layer M3 (`libsystem/mach_host_ops.h`, trap `-47` per-OS self-test)

- `dyld-port/rt/rt_mach.c` honors `darling_mach_mode=fallback` when passed via `apple[]`, whereas automatic failover on trap `-47` drift runs in `libsystem/libsystem_mach.c:libsystem_mach_init()` (guest `dyld` only uses `mach_msg` for optional observer notifications and runs before `libsystem_init()`). On a kernel where `-47` breaks in `dyld` itself, invoke the launcher with `GUEST_DARLING_MACH_MSG_MODE=fallback`.
- Host `-lSystem` 7-arg `mach_msg()` handles queue IPC in `fallback` mode, whereas kobject MIG sends (e.g. `3409`) via 7-arg `mach_msg()` still trigger `SIGKILL` (`EXC_GUARD`) on macOS 26.1. `task_get_special_port`, `task_set_special_port`, `semaphore_create`, `semaphore_destroy`, `host_get_special_port`, `host_request_notification`, `mach_port_request_notification`, `mach_make_memory_entry_64`, `thread_policy`, `mach_vm_map`, and `mach_vm_remap` therefore route via dedicated public host function pointers in `darling_mach_ops`; other future kobject MIG routines would similarly need host wrappers if fallback mode is active.
- The fallback table assumes the launcher links host `-lSystem` (which `dyld-port/launch.c` already does) and keeps `g_mach_ops` readable in the shared address space across the `br dyld.entry` handoff.
- guest_sys.c, threads: `dup2(x, n)` gets EBADF while another thread is between the `open` that got `n` and its entry in the fd table; macOS would replace the descriptor. A descriptor a look-up returned can be closed by another thread before its caller uses it.
- guest_sys.c: a dup of a stdio descriptor does not know which one it came from (`stdio_dup` is a bool), so the one-direction rule is not applied to dups: a private map, read, pread or readv of a dup of stdout or stderr, and a write, pwrite or writev on a dup of stdin, pass when the file is open in that direction. Shared maps of such dups are refused with EACCES.
- guest_sys.c, record locks: `fcntl` refuses `F_SETLK`. Closing any descriptor of a file drops the process's record locks on it, so whoever allows a record lock must first replace the copies `private_copy` makes: `guest_sys_dup2` copies its source, `guest_sys_openat` its dirfd (a directory takes a read lock on macOS).
- guest_sys.c, threads: `openat` with a dirfd holds a second descriptor while it opens, so with one descriptor free it fails with EMFILE where macOS succeeds. With a descriptor limit of 256 or less the copies take a number of the guest's range for that time, and another thread's `dup2` onto it gets EBADF, until the host raises the limit.
- guest_sys.c, threads: a call that holds a number has no place in a queue, so a thread repeating `ftruncate` or `mmap` on one descriptor can delay another thread's `close` of it.
- guest_sys.c, threads: guest and host descriptors share one number space. Before guest threads are enabled, host descriptors must live in a range of their own at the top of the host's raised RLIMIT_NOFILE, with the guest's limit below it; a fixed floor of 256 is not enough. The numbers `private_copy` takes are host descriptors too and move into that range.
- guest_sys.c, threads: while a `dup2` onto a number waits for a call in progress on it, every call that holds a number (`mmap`, `ftruncate`, `futimes`, `getdirentries64`, `FIONBIO`) waits as well, where macOS answers EBADF at once. If nothing ends the call in progress (a read of a FIFO), the guest's threads can hang for good. Cure due before guest threads are enabled.
- fex_host.cpp, ppcg_host.c, threads: `FIOCLEX` and `FIONCLEX` check the number and call `ioctl` later without holding it, so a close in between lets the call change a descriptor the host opened on that number (from reading the code, not reproduced).
- guest_sys.c, threads: `open`, and `openat` with AT_FDCWD, test a relative path and then open it against the current directory. A `chdir` in another guest thread in between, or a link in the path changing, opens another file than the one tested: switching between /dev and a directory of its own, a guest got stdin without the stdio mark (2033 of 40000 opens of "fd/0").

# Known issues: guest commpage (`guest_commpage.h`, `guest_sys` slot)

- `munmap` and `vm_deallocate` of a range that overlaps the commpage slot are refused as a whole. XNU source clamps the
  range, removes the part below the commpage and succeeds (not measured on macOS).
- x86_64: host calls follow `0x7fffffe00000` only for a range inside the 4 KiB page (`write` from it works); a guest
  path or Mach message there is refused, and region walks do not show the page.
- x86_64: the commpage redirect tests the base register, and FEX adds some displacements after it: -256 to 255 for an
  ordered integer load; -16383 to 16383, and multiples of the access size up to 4095 times it (65520 for 16 bytes), for
  a vector or unordered load. With such a displacement a base outside the page does not reach it, unlike on a Mac: base
  `0x7fffffe01000` with -16 faults. A base inside the page with a displacement past it reads what lies there in the
  guest window: the slot's zero pages up to `0xfffe04000`, then the guest's own memory or a fault. It never reads host
  memory. Other displacements are added first and behave as on a Mac. Each checked x86_64 access carries 7 more
  instructions; the growth of the translated code is not measured.
- The time zone an emulated guest gets from `gettimeofday` is the host's at start: a change while the guest runs is not
  seen.
- The clock has no test yet for two guest threads, for a change of the host's timebase offset while a guest is blocked
  in a call (so a refresh at syscall entry only goes unnoticed), or for a missing `isb`: they wait for guest threads.
- x86_64 and i386 `gettimeofday` writes `tv`, the zone and the third value in this order and stops at the first bad
  pointer, as arm64 macOS does. A value that is only partly writable is not written at all; macOS 26 leaves a part of the
  zone or of the third value behind.
- PPC guests have no commpage slot and no guest clock yet: `gettimeofday` with a third argument ends a PPC guest.
- i386 libplatform always takes the commpage code path for `OSAtomicFifoEnqueue`, and this commpage has no code.
- The clock: a guest thread that computes without any syscall sees a continuous time and boot time from before a host
  sleep until it next calls. The guest reads the host commpage offset at `0xfffffc088` through the FEX patch `0004`.
