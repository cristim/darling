#!/bin/bash
# FORK TEST ONLY. Never to be upstreamed.
#
# On cristim/darling the relative submodule URLs in .gitmodules resolve to
# https://github.com/cristim/<name>.git, but only some of those repositories
# are forked. For every name without a usable fork, send the clone to
# darlinghq/<name> instead. Run from the root of the Darling checkout, before
# "git submodule update".
set -euo pipefail

# Nested submodules (listed in the .gitmodules of a submodule, so not visible
# here) that also have relative URLs, and forks that cannot serve the commit
# the pins ask for because they are stale (found by fetching each pinned commit
# from its fork with --depth 1).
extra="ctest darling-pam_modules bomutils"

names=$( { git config -f .gitmodules --get-regexp '^submodule\..*\.url$' \
             | awk '$2 ~ /^\.\.\//{print $2}' | sed -E 's#^\.\./##; s#\.git$##'
           echo $extra | tr ' ' '\n'; } | sort -u)

for n in $names; do
  if err=$(GIT_TERMINAL_PROMPT=0 git ls-remote "https://github.com/cristim/$n.git" HEAD 2>&1 >/dev/null); then
    case " $extra " in *" $n "*) ;; *) continue ;; esac
  # A missing repository reads as "not found" when authenticated and as a
  # credentials prompt when not.
  elif ! grep -q -e 'not found' -e 'could not read Username' <<<"$err"; then
    echo "ls-remote cristim/$n failed for another reason: $err" >&2
    exit 1
  fi
  echo "rewriting cristim/$n -> darlinghq/$n"
  git config --global "url.https://github.com/darlinghq/$n.git.insteadOf" "https://github.com/cristim/$n.git"
  # A few .gitmodules entries have no .git suffix.
  if git config -f .gitmodules --get-regexp '^submodule\..*\.url$' | grep -qx "[^ ]* ../$n"; then
    git config --global "url.https://github.com/darlinghq/$n.insteadOf" "https://github.com/cristim/$n"
  fi
done
