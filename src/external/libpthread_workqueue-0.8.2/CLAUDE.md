# libpthread_workqueue-0.8.2

**[AGENTS.md](AGENTS.md) is the source of truth.** It carries the clean-room boundary (no
disassembly, no decompilation, no reading machine code), the commit standard, and section 3 with this
repository's build wiring, tests and traps.

A vendored copy of `pthread_workqueue` 0.8.2 that no part of the Darling build
uses. It is tracked by the superproject, not a submodule, and `../libpthread_workqueue` is a
symlink to this directory.

The global guidance in `~/src/.claude/CLAUDE.md` also applies, and this repository's own rules take precedence
where the two conflict.
