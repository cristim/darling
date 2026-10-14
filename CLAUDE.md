# Working on Darling

**[AGENTS.md](AGENTS.md) is the source of truth.** It carries the two rules that are checked in
every review: the clean-room boundary (no disassembly, no decompilation, no reading machine code)
and the commit standard. Read it before changing anything here.

## Operational notes

The traps that make this repository produce a confident wrong answer instead of an error: the
submodule layout, the build graph, running a locally built runtime, and container and prefix
lifecycle.

- One checklist per repository lives in each checkout's `AGENTS.md`, section 3.
- A fuller write-up of the submodule, build and prefix rules, in the checkout that has been
  collecting them: `~/src/darling-sdkfix/AGENTS.md`.

## Scope

This file is about this repository. The global guidance in `~/src/.claude/CLAUDE.md` and
`~/.claude/CLAUDE.md` still applies, and this file's rules take precedence where they conflict.
