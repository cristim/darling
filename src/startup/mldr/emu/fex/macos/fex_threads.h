// SPDX-License-Identifier: GPL-3.0-or-later
// Guest threads of fex_host: one host thread and one FEX thread state for each, the stop of all others around a code
// change (guest_stop.h), and the x86_64 calls that make and end them. Included by fex_host.cpp inside its namespace.

struct Retry {
  uint64_t pc, addr, changes;
};

// Per guest thread, indexed as the slots of guest_thr.h. Written by the creator before the thread starts, then only by
// the thread; `exiting` also read by a creator that waits for a slot (under g_threads_m).
struct FexThread {
  FEXCore::Core::InternalThreadState* th;
  Retry retry;
  void *callret_map, *gdt_map, *altstack;
  uint8_t* guard_copy; // one host page for GuardedCodeViews
  sigjmp_buf exit_jmp;
  uint32_t kport, sem; // of the terminate call
  uint64_t wq_pthread, wq_stack_lo;
  bool exiting, wq_exiting;
};

constexpr size_t kCallRet = FEXCore::Core::InternalThreadState::CALLRET_STACK_SIZE;
constexpr size_t kAltStack = 1 << 16;
constexpr size_t kThreadStack = 8u << 20; // host stack of a guest thread: FEX compiles on it
constexpr size_t kGdtEntries = 8192;      // LoadSegmentDescriptor indexes by (selector & 0xfff8): 64 KiB
static_assert(sizeof(FEXCore::Core::CPUState::gdt_segment) == 8, "gdt_segment must be 8 bytes");
constexpr size_t kGdtBytes = ((kGdtEntries * sizeof(FEXCore::Core::CPUState::gdt_segment) + kHostPage - 1) / kHostPage) * kHostPage;

FexThread g_fex[GUEST_THR_MAX];
guest_bsdthread g_pthread;
const guest_abi g_abi64 {false, false};
const guest_abi g_abi32 {true, false};
const guest_abi* fex_guest_abi() { return g_is32 ? &g_abi32 : &g_abi64; }
std::mutex g_threads_m; // g_live, exiting, and the end of a thread
std::condition_variable g_threads_cv;
unsigned g_live = 1;
bool g_workq_open = false;

// Safe in a signal handler.
FexThread* fex_self() {
  guest_thr* t = guest_thr_current();
  return t ? &g_fex[t - guest_thr_slot(0)] : nullptr;
}
FEXCore::Core::InternalThreadState* fex_self_state() {
  FexThread* f = fex_self();
  return f && f->th ? f->th : g_thread;
}

void* map_guarded(size_t len, const char* what) {
  void* m = mmap(nullptr, len + 2 * kHostPage, PROT_NONE, MAP_PRIVATE | MAP_ANON, -1, 0);
  if (m == MAP_FAILED || mprotect(static_cast<uint8_t*>(m) + kHostPage, len, PROT_READ | PROT_WRITE) != 0)
    die("%s: %s", what, strerror(errno));
  return m;
}

// The FEX state of one guest thread with its call-return stack and GDT. Registers other than the code segment are the
// caller's.
void fex_thread_make(FexThread& f) {
  {
    std::unique_lock lk(g_ctx->GetCodeInvalidationMutex());
    f.th = g_ctx->CreateThread(nullptr);
    if (f.th) ++g_engines_made;
  }
  if (!f.th) die("FEXCore CreateThread failed");
  f.retry = {};
  f.exiting = false;
  f.wq_pthread = 0;
  f.wq_stack_lo = 0;
  f.wq_exiting = false;
  // Call-return stack with guard pages, as Darling's adapter and FEX's ThreadManager allocate it.
  f.callret_map = map_guarded(kCallRet, "call-return stack");
  f.th->CallRetStackBase = static_cast<uint8_t*>(f.callret_map) + kHostPage;
  // the JIT's call/return predictor pops below this pointer; FEX's ThreadManager starts it a quarter into the stack
  f.th->CurrentFrame->State.callret_sp = reinterpret_cast<uint64_t>(f.th->CallRetStackBase) + kCallRet / 4;

  f.gdt_map = map_guarded(kGdtBytes, "gdt");
  auto* gdt = reinterpret_cast<FEXCore::Core::CPUState::gdt_segment*>(static_cast<uint8_t*>(f.gdt_map) + kHostPage);
  auto* frame = f.th->CurrentFrame;
  frame->State.segment_arrays[FEXCore::Core::CPUState::SEGMENT_ARRAY_INDEX_GDT] = gdt;
  frame->State.segment_arrays[FEXCore::Core::CPUState::SEGMENT_ARRAY_INDEX_LDT] = gdt;
  frame->State.cs_idx = FEXCore::Core::CPUState::DEFAULT_USER_CS << 3;
  auto* cs = FEXCore::Core::CPUState::GetSegmentFromIndex(frame->State, frame->State.cs_idx);
  FEXCore::Core::CPUState::SetGDTBase(cs, 0);
  FEXCore::Core::CPUState::SetGDTLimit(cs, 0xFFFFFu);
  frame->State.cs_cached = FEXCore::Core::CPUState::CalculateGDTBase(*cs);
  cs->L = g_is32 ? 0 : 1; // L=1 D=0 is a 64-bit code segment, L=0 D=1 a 32-bit one
  cs->D = g_is32 ? 1 : 0;
  if (mprotect(gdt, kGdtBytes, PROT_READ) != 0) die("gdt protect: %s", strerror(errno));
  frame->Pointers.SynchronousExceptionHandler = reinterpret_cast<uint64_t>(&sync_fault);
  g_ctx->SetFlagsFromCompactedEFLAGS(f.th, 0x202);

  void* views = mmap(nullptr, kHostPage, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
  if (views == MAP_FAILED) die("code view buffer: %s", strerror(errno));
  f.guard_copy = static_cast<uint8_t*>(views);
}

// Table lock held by the caller, or no other thread can be stopping.
void fex_thread_unmake(FexThread& f) {
  {
    std::unique_lock lk(g_ctx->GetCodeInvalidationMutex());
    g_ctx->DestroyThread(f.th);
    ++g_engines_gone;
  }
  f.th = nullptr;
  munmap(f.callret_map, kCallRet + 2 * kHostPage);
  munmap(f.gdt_map, kGdtBytes + 2 * kHostPage);
  munmap(f.guard_copy, kHostPage);
}

// ---- stopping the other threads ----

class Delegator;
const FEXCore::SignalDelegatorConfig& delegator_config();

int stop_translated(void* engine, uint64_t pc) {
  auto* th = static_cast<FEXCore::Core::InternalThreadState*>(engine);
  // first: a non-zero count means FEX C++ that may be swapping the code buffer the next test reads
  if (th->CurrentFrame->State.DeferredSignalRefCount.Load() != 0) return 0;
  const auto& c = delegator_config();
  return (pc >= c.DispatcherBegin && pc < c.DispatcherEnd) || g_ctx->IsAddressInCodeBuffer(th, pc);
}

void stop_flush(void* const* engines, unsigned n, uint64_t addr, uint64_t len) {
  if (!g_ctx) return;
  std::unique_lock lk(g_ctx->GetCodeInvalidationMutex());
  g_ctx->InvalidateCodeBuffersCodeRange(addr, len);
  for (unsigned i = 0; i < n; ++i)
    g_ctx->InvalidateThreadCachedCodeRange(static_cast<FEXCore::Core::InternalThreadState*>(engines[i]), addr, len);
}

// Before any code change and any second thread: the calling thread is guest thread 1.
void fex_threads_init() {
  static const guest_stop_engine engine {stop_translated, stop_flush};
  if (const int e = guest_stop_init(&engine)) die("no guest thread table: %s", strerror(e));
  guest_thr_lock();
  guest_thr* t = guest_thr_claim();
  if (!t) die("no slot for the main thread");
  t->pthread = pthread_self();
  guest_thr_unlock();
  guest_thr_set_current(t);
}

// The main thread's FEX state, once g_ctx runs; registers are main()'s to set.
void fex_threads_main(FexThread*& out) {
  guest_thr* t = guest_thr_current();
  FexThread& f = g_fex[t - guest_thr_slot(0)];
  fex_thread_make(f);
  f.altstack = nullptr;
  guest_thr_lock();
  t->engine = f.th;
  guest_thr_unlock();
  out = &f;
}

// ---- create and terminate ----

struct Start {
  guest_thr* t;
  guest_thread_entry e;
  std::mutex m;
  std::condition_variable cv;
  bool done = false;
  int err = 0;
};

void fex_thread_set_entry(FexThread& f, const guest_thread_entry& e) {
  auto& s = f.th->CurrentFrame->State;
  s.rip = e.pc;
  s.gregs[FEXCore::X86State::REG_RSP] = e.sp;
  if (g_is32) { // i386 _thread_start/_start_wqthread (libpthread/src/pthread_asm.S): eax, ebx, ecx, edx, edi, esi
    s.gregs[FEXCore::X86State::REG_RAX] = static_cast<uint32_t>(e.arg[0]);
    s.gregs[FEXCore::X86State::REG_RBX] = static_cast<uint32_t>(e.arg[1]);
    s.gregs[FEXCore::X86State::REG_RCX] = static_cast<uint32_t>(e.arg[2]);
    s.gregs[FEXCore::X86State::REG_RDX] = static_cast<uint32_t>(e.arg[3]);
    s.gregs[FEXCore::X86State::REG_RDI] = static_cast<uint32_t>(e.arg[4]);
    s.gregs[FEXCore::X86State::REG_RSI] = static_cast<uint32_t>(e.arg[5]);
  } else {
    s.gregs[FEXCore::X86State::REG_RDI] = e.arg[0];
    s.gregs[FEXCore::X86State::REG_RSI] = e.arg[1];
    s.gregs[FEXCore::X86State::REG_RDX] = e.arg[2];
    s.gregs[FEXCore::X86State::REG_RCX] = e.arg[3];
    s.gregs[FEXCore::X86State::REG_R8] = e.arg[4];
    s.gregs[FEXCore::X86State::REG_R9] = e.arg[5];
  }
  if (e.tsd_base) s.gs_cached = e.tsd_base;
}

// The end of a thread that left its guest code: out of the table, then the kernel's last two steps.
void fex_thread_gone(guest_thr* t, FexThread& f) {
  const uint32_t kport = f.kport, sem = f.sem;
  const mach_port_name_t port = t->port;
  void* const alt = f.altstack;
  guest_thr_lock();
  fex_thread_unmake(f);
  guest_thr_release(t);
  guest_thr_set_current(nullptr);
  {
    std::lock_guard lk(g_threads_m);
    f.exiting = false;
  }
  guest_thr_unlock();
  if (auto* m = __atomic_load_n(&g_mach, __ATOMIC_ACQUIRE)) guest_mach_forget_thread(m, port);
  stack_t off {nullptr, 0, SS_DISABLE};
  sigaltstack(&off, nullptr);
  munmap(alt, kAltStack);
  {
    std::lock_guard lk(g_threads_m);
    --g_live;
  }
  g_threads_cv.notify_all();
  if (sem) semaphore_signal(sem);
  if (kport) mach_port_deallocate(mach_task_self(), kport);
}

void* fex_thread_main(void* arg) {
  Start& start = *static_cast<Start*>(arg);
  guest_thr* t = start.t;
  FexThread& f = g_fex[t - guest_thr_slot(0)];
  const guest_thread_entry e = start.e;
  guest_thr_set_current(t);
  stack_t ss {f.altstack, kAltStack, 0};
  sigaltstack(&ss, nullptr);
  const mach_port_t port = mach_thread_self(); // the send right the guest owns; terminate gives it back
  guest_thr_lock();
  t->pthread = pthread_self();
  t->port = port;
  guest_thr_unlock();
  const int err = guest_bsdthread_store_port(&g_pthread, &g_sys, fex_guest_abi(), e.arg[0], port);
  if (err) { // the creator tears the thread down
    mach_port_deallocate(mach_task_self(), port);
    stack_t off {nullptr, 0, SS_DISABLE};
    sigaltstack(&off, nullptr);
    guest_thr_set_current(nullptr);
  } else {
    if (g_macho) (void)mach_trap_gmc(27, std::array<uint64_t, 6>{}.data(), 0);
    f.th->CurrentFrame->State.gregs[g_is32 ? FEXCore::X86State::REG_RBX : FEXCore::X86State::REG_RSI] = port;
  }
  {
    std::lock_guard lk(start.m);
    start.err = err;
    start.done = true;
    start.cv.notify_one(); // under the lock: the creator's frame holds `start`
  }
  if (err) return nullptr;
  guest_stop_start(t);
  if (!sigsetjmp(f.exit_jmp, 0)) {
    g_ctx->ExecuteThread(f.th);
    die("guest thread %u stopped without exit", t->id);
  }
  fex_thread_gone(t, f);
  return nullptr;
}

// Spawns a guest thread starting at e; returns once the new thread has its port in guest memory.
int fex_thread_spawn(const guest_thread_entry& e, uint64_t wq_pthread, uint64_t wq_stack_lo) {
  Start start;
  start.e = e;
  guest_thr* t = nullptr;
  for (;;) {
    guest_thr_lock();
    if ((t = guest_thr_claim())) break;
    guest_thr_unlock();
    // a thread that has said it ends frees its slot soon: a joined thread must not count
    std::unique_lock lk(g_threads_m);
    bool leaving = false;
    for (const FexThread& f : g_fex) leaving |= f.exiting;
    if (!leaving) return ENOMEM;
    g_threads_cv.wait_for(lk, std::chrono::milliseconds(1));
  }
  FexThread& f = g_fex[t - guest_thr_slot(0)];
  fex_thread_make(f);
  f.wq_pthread = wq_pthread;
  f.wq_stack_lo = wq_stack_lo;
  f.wq_exiting = false;
  fex_thread_set_entry(f, start.e);
  f.altstack = mmap(nullptr, kAltStack, PROT_READ | PROT_WRITE, MAP_PRIVATE | MAP_ANON, -1, 0);
  if (f.altstack == MAP_FAILED) die("signal stack: %s", strerror(errno));
  t->engine = f.th;
  guest_thr_unlock();
  start.t = t;
  {
    std::lock_guard lk(g_threads_m);
    ++g_live;
  }
  pthread_attr_t attr;
  pthread_t host;
  int err = pthread_attr_init(&attr);
  if (!err) err = pthread_attr_setdetachstate(&attr, PTHREAD_CREATE_DETACHED);
  if (!err) err = pthread_attr_setstacksize(&attr, kThreadStack);
  if (!err) err = pthread_create(&host, &attr, fex_thread_main, &start);
  pthread_attr_destroy(&attr);
  if (!err) {
    std::unique_lock lk(start.m);
    start.cv.wait(lk, [&] { return start.done; });
    err = start.err;
  }
  if (err) {
    void* const alt = f.altstack;
    guest_thr_lock();
    fex_thread_unmake(f);
    guest_thr_release(t);
    guest_thr_unlock();
    munmap(alt, kAltStack);
    std::lock_guard lk(g_threads_m);
    --g_live;
    return err;
  }
  return 0;
}

// bsdthread_create: returns once the new thread has its port in guest memory, as the kernel does.
int fex_thread_create(uint64_t func, uint64_t funcarg, uint64_t stack, uint64_t pthread, uint32_t flags, uint64_t* ret) {
  guest_thread_entry e;
  if (const int err = guest_bsdthread_entry(&g_pthread, func, funcarg, stack, pthread, flags, &e)) {
    if (err == ENOTSUP) die("unsupported guest thread: PTHREAD_START_SUSPENDED");
    return err;
  }
  const int err = fex_thread_spawn(e, 0, 0);
  if (err) return err;
  *ret = pthread;
  return 0;
}

int fex_workq_spawn_one(uint32_t prio, bool cooperative) {
  if (!g_pthread.registered || !g_pthread.wqthread || !g_pthread.pthsize || !g_pthread.tsd_offset) return EINVAL;
  constexpr uint64_t kWqStack = 512u << 10;
  const uint64_t pth_aligned = (static_cast<uint64_t>(g_pthread.pthsize) + GMEM_PAGE - 1) & ~(GMEM_PAGE - 1);
  const uint64_t total = GMEM_PAGE + kWqStack + pth_aligned;
  uint64_t base = 0;
  int err = guest_sys_vm_alloc(&g_sys, true, 0, total, GMEM_HOST_PAGE, &base);
  if (err) return err;
  err = guest_sys_mprotect(&g_sys, base, GMEM_PAGE, 0);
  if (err) {
    (void)guest_sys_vm_free(&g_sys, base, total);
    return err;
  }
  const uint64_t stack_lo = base + GMEM_PAGE;
  const uint64_t pthread = stack_lo + kWqStack;
  guest_thread_entry e;
  err = guest_bsdthread_wq_entry(&g_pthread, stack_lo, pthread, guest_bsdthread_wq_flags(prio, cooperative), 0, &e);
  if (!err) err = fex_thread_spawn(e, pthread, stack_lo);
  if (err) (void)guest_sys_vm_free(&g_sys, base, total);
  return err;
}

int fex_workq_kernreturn(uint64_t op, uint64_t item, uint64_t affinity, uint64_t prio, uint64_t pc, uint64_t* ret, bool* keep_rip) {
  if (!g_pthread.registered) return EINVAL;
  switch (op) {
  case GUEST_WQOPS_QUEUE_NEWSPISUPP:
    *ret = 0;
    return 0;
  case GUEST_WQOPS_SET_EVENT_MANAGER_PRIORITY:
  case GUEST_WQOPS_SHOULD_NARROW:
    if (!__atomic_load_n(&g_workq_open, __ATOMIC_ACQUIRE)) return EINVAL;
    *ret = 0;
    return 0;
  case GUEST_WQOPS_SETUP_DISPATCH: {
    if (!item || affinity < 4) return EINVAL;
    uint32_t cfg[2] = {};
    const size_t n = affinity >= 8 ? 8 : 4;
    if (guest_read(&g_sys, item, cfg, n)) return EFAULT;
    if (cfg[0] < 1 || cfg[0] > 2) return ENOTSUP;
    if (n >= 8 && cfg[1] != 0) return ENOTSUP;
    *ret = 0;
    return 0;
  }
  case GUEST_WQOPS_QUEUE_REQTHREADS:
  case GUEST_WQOPS_QUEUE_REQTHREADS2: {
    if (!__atomic_load_n(&g_workq_open, __ATOMIC_ACQUIRE)) return EINVAL;
    const int req = static_cast<int>(affinity);
    if (req <= 0 || req > GUEST_THR_MAX) return EINVAL;
    const bool coop = op == GUEST_WQOPS_QUEUE_REQTHREADS2;
    int made = 0, last_err = 0;
    for (int i = 0; i < req; ++i) {
      const int e = fex_workq_spawn_one(static_cast<uint32_t>(prio), coop);
      if (!e) ++made;
      else { last_err = e; break; }
    }
    *ret = 0;
    return made > 0 ? 0 : last_err;
  }
  case GUEST_WQOPS_THREAD_RETURN: {
    if (item && affinity) return EINVAL;
    guest_thr* t = guest_thr_current();
    if (!t) return EINVAL;
    FexThread& f = g_fex[t - guest_thr_slot(0)];
    if (!f.wq_pthread || f.wq_exiting) return EINVAL;
    guest_thread_entry e;
    const uint32_t flags = GUEST_WQ_FLAG_THREAD_REUSE | GUEST_WQ_FLAG_THREAD_TSD_BASE_SET |
                           GUEST_WQ_FLAG_THREAD_PRIO_QOS | 4u;
    const int err = guest_bsdthread_wq_entry(&g_pthread, f.wq_stack_lo, f.wq_pthread, flags, -1, &e);
    if (err) return err;
    e.arg[1] = t->port;
    f.wq_exiting = true;
    fex_thread_set_entry(f, e);
    *keep_rip = true;
    return 0;
  }
  default:
    die("unsupported guest workq_kernreturn op 0x%llx at rip 0x%llx", (unsigned long long)op, (unsigned long long)pc);
  }
}

// bsdthread_terminate up to the point where the calling thread can leave its guest code, which is the caller's jump to
// exit_jmp. The main thread does not return: it waits for the others and ends the process.
void fex_thread_terminate(uint64_t addr, uint64_t size, uint32_t kport, uint32_t sem) {
  guest_thr* t = guest_thr_current();
  FexThread& f = g_fex[t - guest_thr_slot(0)];
  const bool main_thread = t->id == 1;
  if (kport && kport != t->port && !main_thread) die("bsdthread_terminate of guest thread %u with another thread's port", t->id);
  {
    std::lock_guard lk(g_threads_m);
    f.exiting = !main_thread;
  }
  if (addr && size) {
    // XNU keeps the main thread's stack mapped and closes it; an error is only traced there
    if (main_thread) (void)guest_sys_mprotect(&g_sys, addr, (size - 1) & ~(GMEM_PAGE - 1), 0);
    else (void)guest_sys_munmap(&g_sys, addr, size);
  }
  f.kport = kport;
  f.sem = sem;
  if (main_thread) {
    if (sem) semaphore_signal(sem);
    std::unique_lock lk(g_threads_m);
    g_threads_cv.wait(lk, [] { return g_live == 1; });
    report_and_exit(0);
  }
}

// Shared pthread/workq/sync BSD call dispatch for x86_64 and i386 dyld starts.
bool fex_thread_bsd_call(uint32_t bsd_nr, const uint64_t* a, const uint64_t* sync_a, uint64_t pc,
                         uint64_t* ret, int* err, bool* leave, bool* keep_rip) {
  constexpr uint64_t kSetSelf = 0x100; // BSDTHREAD_CTL_SET_SELF
  constexpr uint64_t kAllowKill = 0x1000; // BSDTHREAD_CTL_WORKQ_ALLOW_KILL (XNU bsd/pthread/bsdthread_private.h:60)
  *ret = 0;
  *err = 0;
  switch (bsd_nr) {
  case 331: // __disable_threadsignal: the guest gets no signals from outside
    return true;
  case 360:
    *err = fex_thread_create(a[0], a[1], a[2], a[3], static_cast<uint32_t>(a[4]), ret);
    return true;
  case 361:
    fex_thread_terminate(a[0], a[1], static_cast<uint32_t>(a[2]), static_cast<uint32_t>(a[3]));
    *leave = true;
    return true;
  case 366:
    *err = guest_bsdthread_register(&g_pthread, &g_sys, fex_guest_abi(), a, ret);
    return true;
  case 367: // workq_open
    if (!g_pthread.registered || !g_pthread.wqthread || !g_pthread.pthsize || !g_pthread.tsd_offset) *err = EINVAL;
    else __atomic_store_n(&g_workq_open, true, __ATOMIC_RELEASE);
    return true;
  case 368: // workq_kernreturn
    *err = fex_workq_kernreturn(a[0], a[1], a[2], a[3], pc, ret, keep_rip);
    return true;
  case 372: {
    uint64_t id = 0;
    pthread_threadid_np(nullptr, &id);
    *ret = id;
    return true;
  }
  case 478: { // bsdthread_ctl: scheduling hints only
    // Darling's libsystem_kernel asks for its ring to the Linux server (0x44525250, 0x44525251): there is none
    if (a[0] == 0x44525250 || a[0] == 0x44525251) *err = EINVAL;
    else if (a[0] == kAllowKill) *err = (a[2] || a[3]) ? EINVAL : 0;
    else if (a[0] != kSetSelf) die("unsupported guest bsdthread_ctl command 0x%llx at %s 0x%llx", (unsigned long long)a[0], g_is32 ? "eip" : "rip", (unsigned long long)pc);
    return true;
  }
  default:
    if (!guest_sync_args(bsd_nr)) return false;
    *err = guest_sync_call(&g_sys, bsd_nr, sync_a, ret);
    return true;
  }
}

// Guest pthread calls of an x86_64 guest. False: not one of them. *leave: the thread has ended its guest life and the
// caller jumps to exit_jmp once nothing of its frame needs a destructor.
bool fex_thread_call(FEXCore::Core::CpuStateFrame* Frame, uint64_t nr, const uint64_t* a, uint64_t pc, bool* leave, bool* keep_rip) {
  constexpr uint64_t kTsdBase = (3ull << 24) | 3, kThreadSelfTrap = (1ull << 24) | 27;
  auto& s = Frame->State;
  uint64_t ret = 0;
  int err = 0;
  if (nr == kTsdBase) { // machdep: no carry, the value is not read
    s.gs_cached = a[0];
    s.gregs[FEXCore::X86State::REG_RAX] = 0;
    return true;
  }
  if (nr == kThreadSelfTrap) {
    const mach_port_t port = mach_thread_self();
    guest_thr_lock();
    const int full = guest_thr_port_add(port);
    guest_thr_unlock();
    if (full) die("too many thread ports handed to the guest");
    s.gregs[FEXCore::X86State::REG_RAX] = port;
    return true;
  }
  if ((nr >> 24) != 2) return false;
  const uint32_t bsd_nr = static_cast<uint32_t>(nr & 0xffffff);
  const unsigned sn = guest_sync_args(bsd_nr);
  uint64_t sync_a[GUEST_SYNC_ARGS] = {a[0], a[1], a[2], a[3], a[4], a[5]};
  if (sn > 6 && guest_read(&g_sys, s.gregs[FEXCore::X86State::REG_RSP] + 8, sync_a + 6, (sn - 6) * 8)) {
    err = EFAULT;
  } else if (!fex_thread_bsd_call(bsd_nr, a, sync_a, pc, &ret, &err, leave, keep_rip)) {
    return false;
  } else if (*leave || *keep_rip) {
    return true;
  }
  uint32_t fl = g_ctx->ReconstructCompactedEFLAGS(Frame->Thread, false, nullptr, 0);
  g_ctx->SetFlagsFromCompactedEFLAGS(Frame->Thread, err ? fl | 1u : fl & ~1u);
  s.gregs[FEXCore::X86State::REG_RAX] = err ? static_cast<uint64_t>(err) : ret;
  return true;
}
