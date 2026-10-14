# Agent and contributor rules

Read this before changing anything in this repository. Two things here are not negotiable and are
checked in review:

1. the clean-room boundary: **no disassembly, no decompilation, no reading machine code**
2. the commit standard in [Commit standard](#2-commit-standard)

Sections 1 and 2 are identical across every Darling repository, because the boundary and the
standard do not change per project. Section 3 is specific to this checkout.

## 1. Clean room: no disassembly

### The rule

Never disassemble or decompile a binary to work out what it does, and never transcribe
decompiled output into source, a comment, an issue, or a pull request. This applies to Apple's
binaries without exception, and to every other binary whose source you are not the author of.

The line is drawn at **expression**, not at information:

- Names and interfaces are fair game. Symbol names, class names, selector names, argument labels,
  type encodings, load commands, and the dependency list are facts about the *interface*. You can
  learn them without reading a single instruction, and the superproject's `tools/stub-gen-c-func`
  and `tools/stub-gen-objc` do exactly that.
- Implementation is off limits. The order of statements, the algorithm, the chosen data layout, the
  constant values, the error-handling strategy, the shape of a function: that is Apple's
  copyrighted expression, and copying it is both a licence violation and the thing that makes a
  clean-room reimplementation indefensible.

If you cannot state the behaviour without looking at how the original does it, you do not know the
behaviour yet. Go one rung down the ladder.

### Never, under any circumstances

Applied to any binary that is not your own build output or a public open-source artefact:

- `otool -tV`, `otool -t`, `otool -f`, `otool -s`, `otool -l` on a Mach-O from a macOS install
- `objdump -d`, `llvm-objdump --disassemble`, `radare2`, `r2`, `cutter`, `Ghidra`, `Hopper`, `IDA`,
  `Binary Ninja`, `jtool2` / `jtool`, `lief`, `MachOView`, `otool-classic`
- `lldb` or `gdb` attached to a macOS process, a system daemon, or a system framework, for the
  purpose of stepping through or dumping code
- `DYLD_INSERT_LIBRARIES`, `DYLD_PRINT_*` or `frida` injected into an Apple binary to hook its
  internals
- `dtrace` / `perf` / `kprobe` tracing of Apple code paths
- `class-dump`, or any other tool that reconstructs a class hierarchy from a running Apple process
- decompilers of any kind, including LLM-based ones
- reading a disassembly listing produced by anyone else, including in a blog post, a conference
  talk, a chat message, or a reversed-engineering wiki

That last one is the one people break by accident. A public write-up is *readable as
specification*, and section "Escalation ladder" covers how, but it must never become the source of
an implementation.

### Escalation ladder

Work down this list in order. Stop at the first rung that answers the question, and record which
rung you used in the commit body.

1. **Apple's published open-source releases** ([apple-oss-distributions][oss]). `xnu`, `Libc`,
   `Libsystem`, `libobjc`, `libdispatch`, `Libxpc`, `Libclosure`, `Security`, `AvailabilityVersions`,
   `corecrypto`, `swift-corelibs-foundation`, and the Swift compiler runtime are all published
   source under licences that permit reuse. This is where most of the low-level code in this tree
   came from, and it is the correct first stop.
2. **Headers already vendored in this tree**, in particular the superproject's `framework-include/`,
   `framework-private-include/` and `basic-headers/`, plus this repository's own header
   directories. If a prototype is declared there, the answer is already written down; read it
   instead of guessing.
3. **Apple's public documentation.** developer.apple.com, the archived documentation sets, the
   `man` pages, and the header comments shipped with the sources from rung 1. Public API behaviour
   is specified, and implementing a specification is the whole point.
4. **Dynamic observation at the API boundary.** Call the function, class or syscall with known
   inputs and record what comes out. A guest program under Darling, a small harness in the tests
   directory, or the target platform itself are all legitimate instruments here, because observing
   a documented interface from outside is what a compatibility layer is for. Observe inputs and
   outputs; do not step into the callee.
5. **Demand analysis.** `nm` and `otool -L` tell you which symbols and libraries binaries actually
   bind, so you can tell a missing symbol from a missing feature. See "Binaries you may point
   tools at" below.
6. **Nothing above answers it.** Leave the symbol out and let the link error say so, or implement
   the conservative behaviour the documentation implies and say in the commit body that it is a
   guess and why.

Jumping from rung 4 to reading code is the failure this section exists to prevent.

### Binaries you may point tools at

- **Your own build output.** Anything produced by this repository's build is fair game, including
  for disassembling Darling's own code when debugging it.
- **Binaries you wrote or that you are the author of.**
- **Guest applications running inside a Darling prefix**, for **demand analysis only**: which
  symbols they import, which frameworks they load, which classes they reference. That tells you
  what to implement. It does not tell you how Apple implemented it, and you must not read their
  code to find out.
- **Apple's open-source releases from rung 1.** They are source. Read them; that is the point.

Never point any of these tools at a binary from a macOS install, and never run
`tools/stub-gen-c-func` or `tools/stub-gen-objc` against one. If a script in this repository appears
to do that, that is a bug in the script: fix it or report it.

### Provenance

Every non-obvious change records where its specification came from. The commit body names the rung
from the ladder, and names the specific file, header, documentation page, or observation. "Fixed
the behaviour" is not provenance.

For a change whose behaviour is not derivable from rungs 1 to 4, the commit body says so explicitly
and states which rung supplied the guess. A reviewer can then judge the risk, which is the only
reason the information is worth collecting.

### Never commit

- Mach-O binaries, `.dSYM` bundles, `.class` files, PDBs, or any compiled output of Apple's
- disassembly listings, decompiler output, or class dumps
- header trees scraped from a local Xcode or macOS install that are not present in the upstream
  open-source release
- symbol dumps of Apple binaries
- anything under `framework-include/` or `framework-private-include/` whose origin you cannot name

### If you break the rule

Stop. Do not paste the listing into a source file, a comment, an issue, a PR, or a chat message,
and do not "clean it up" by rewriting it in your own words, which is still derived from it. Delete
the artefact, then say plainly in the PR body what happened and which files were touched, so a
reviewer can assess the damage. An honest disclosure costs one paragraph; a hidden derivative
implementation invalidates the whole change.

## 2. Commit standard

### Format

`<scope>: <summary>` in the imperative mood, lowercase, no trailing period.

The scope is the subsystem or framework, matching the vocabulary the surrounding commits already
use. Check the last 20 commits before writing one; do not invent a scope scheme for a repository
that already has one. This directory has no repository of its own: it is tracked directly by the
superproject, which has one commit touching it (`Restructured source tree to prepare for merge with
the "darling" repo`), so use the superproject's `<subsystem>: <summary>` and commit from the
superproject. Follow the
branch you are on, not the branch you wish existed.

Keep the subject under 72 characters. If it does not fit, the change is too big or the scope is
wrong, both of which are fixable.

### Body

Required for anything non-obvious, and expected in this project: a reviewer here reads the body to
find out *why*, because the diff cannot tell them.

- **Why** the change is needed, in terms of the observable failure it removes. Not a restatement of
  the diff.
- **Where the behaviour came from**, naming the ladder rung from section 1, for anything whose
  specification was not already in the tree.
- **What was verified, and how it was run.** A command, a prefix, a test name. "Tests pass" is not
  verification; the command and its result are.
- **What is deliberately left out**, when that is a judgement worth recording, and why.

A table beats prose when there are several items:

```
  APFSCancelContainerResize         one pointer, result masked to a byte, so int
  APFSVolumeRole                    imported but never called, so unconstrained
  CacheDeletePurgeSpaceWithInfo     two arguments, result discarded, so void
```

Prose is right when there is one idea and a reason behind it. Match the density of the recent
history; the existing bodies in this project run a few paragraphs, not a paragraph.

### Atomicity

One commit, one thing. A commit that both fixes a bug and reformats the surrounding file, or that
adds a feature and its logging, is two commits. The test is whether the commit can be reverted on
its own without leaving the tree broken, and whether its subject could be read as a single entry in
a changelog.

Split before you push, not after review asks.

### Never in a commit

- `wip`, `fix`, `tmp`, `asdf`, or a subject that only you can decode
- a `--no-verify` run, an amended commit that was already pushed, a force-push to a shared branch
- unrelated reformatting, reordering, or whitespace churn: that is its own commit, or nothing
- commented-out code, `TODO` without an owner and a reason, debug prints, or a debugger left in
- build output, logs, coredumps, or a prefix directory
- a submodule pointer bump you did not mean to make, and especially a bump that mixes unrelated
  submodule work into a source change: those are separate commits
- anything from the "Never commit" list in section 1

### Before you commit

- `git status` shows only the files you meant to change, and no submodule you did not touch
- the change builds, and you have run the thing, not just the compiler
- a bug fix carries a regression test that fails without the fix
- the body says how it was verified, with the command
- the commit was reviewed before staging, not only after

Never commit with a broken tree because a hook complained: fix the hook's complaint or the code.
Skipping hooks is not a workflow.

### Branch and PR

- Branch: `<type>/<short-description>`, matching the repository's existing branches.
- A PR is one concern, under 400 changed lines where the project allows it, with a subject in the
  same format as a commit.
- The PR body states what problem this solves, how it was verified, and the ladder rung for
  anything non-obvious. Reviewers read the PR body before the diff.

[oss]: https://github.com/apple-oss-distributions

## 3. This repository

**What this is.** Mark Heily's and Marius Zwicker's `pthread_workqueue` 0.8.2, the blocking work
queue library, vendored. `../libpthread_workqueue` is a symlink to this directory, so the two names
are one set of files. Nothing in the build uses it.

**Layout.** `src/api.c` is the public entry point, with the POSIX and Windows implementations side
by side in `src/posix/` and `src/windows/`. `include/pthread_workqueue.h` is the only header, and
`testing/` holds three test programs and a `CMakeLists.txt` that nothing includes.

**Build.** No build wiring: no `add_subdirectory` in the superproject refers to this directory. The
upstream `Makefile` cannot be used, because it does `include config.mk` and this tree ships
`config.inc`.

**Test.** `testing/` is wired to a `pthread_workqueue` target no build defines. Not runnable.

**Traps.**
- `src/api.c` carries `Copyright (c) 2000-2008, Apple Inc.` alongside its ISC grant, with no APSL
  header. Apple-derived code under a permissive notice is the licence question in review, and
  section 1's "Never commit" list is about.
- `src/windows/` is dead in a Darling checkout but still in the tree, and the upstream `Makefile`
  builds it by default.
- There is no submodule pointer to bump: the superproject tracks this directory, so a change here
  is a superproject commit.
