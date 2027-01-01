// SPDX-License-Identifier: GPL-3.0-or-later
// Guest threads of fex_host: one host thread and one FEX thread state for each, the stop of all others around a code
// change (guest_stop.h). Included by fex_host.cpp inside its namespace.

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
  bool exiting;
};

constexpr size_t kCallRet = FEXCore::Core::InternalThreadState::CALLRET_STACK_SIZE;
constexpr size_t kAltStack = 1 << 16;
constexpr size_t kThreadStack = 8u << 20; // host stack of a guest thread: FEX compiles on it
constexpr size_t kGdtEntries = 8192;      // LoadSegmentDescriptor indexes by (selector & 0xfff8): 64 KiB
static_assert(sizeof(FEXCore::Core::CPUState::gdt_segment) == 8, "gdt_segment must be 8 bytes");
constexpr size_t kGdtBytes = ((kGdtEntries * sizeof(FEXCore::Core::CPUState::gdt_segment) + kHostPage - 1) / kHostPage) * kHostPage;

FexThread g_fex[GUEST_THR_MAX];
std::mutex g_threads_m; // g_live, exiting, and the end of a thread
std::condition_variable g_threads_cv;
unsigned g_live = 1;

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
