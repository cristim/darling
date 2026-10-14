#!/usr/bin/env bash
# Stamp a pointer AGENTS.md into a Darling checkout.
#
# Sections 1-5 of the superproject's AGENTS.md already apply to every Darling repository. This
# writes a short pointer rather than copying 300 lines per checkout, so the rules have exactly one
# place to be edited. Any repo-specific notes go below the pointer.
#
# Usage: stamp-agents-md.sh <path-to-checkout> [extra-notes-file]
set -euo pipefail
REPO="${1:?usage: stamp-agents-md.sh <checkout> [notes-file]}"
NOTES="${2:-}"
MAIN=/home/cristi/src/darling
if [ ! -d "$REPO" ]; then echo "not a directory: $REPO" >&2; exit 1; fi
if [ -e "$REPO/AGENTS.md" ] && ! head -1 "$REPO/AGENTS.md" | grep -q "superproject"; then
  echo "refusing to overwrite existing AGENTS.md: $REPO/AGENTS.md" >&2
  exit 1
fi
{
  echo "# Agent rules: $(basename "$REPO")"
  echo
  echo "**Sections 1-5 of the superproject's [\`AGENTS.md\`](/home/cristi/src/darling/AGENTS.md) apply"
  echo "here verbatim and are not restated.** Read it first: the clean-room boundary and the commit"
  echo "standard are identical across every Darling repository. Working practices are in section 4;"
  echo "the knowledge base is at"
  echo "[\`/home/cristi/src/darling/docs/agent-knowledge.md\`](/home/cristi/src/darling/docs/agent-knowledge.md)."
  echo
  echo "## This repository"
  echo
  if [ -n "$NOTES" ]; then cat "$NOTES"; else
    echo "Add anything specific to this checkout below."; fi
} > "$REPO/AGENTS.md"
echo "wrote $REPO/AGENTS.md"
