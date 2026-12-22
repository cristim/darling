#!/usr/bin/env bash
# Host tests of pending AppKit and UIFoundation fixes: after, before, mutations.
. "$(dirname "$0")/../../lib.sh"
q=$ci/queue
need clang python3 git gcc
versions
C=$work/cocotron D=$work/darling
git clone -q --no-checkout https://github.com/cristim/darling-cocotron.git "$C" || exit 1
git clone -q --filter=blob:none --no-checkout https://github.com/cristim/darling.git "$D" || exit 1
at() { git -C "$1" worktree add -q --detach "$work/$3" "$2" || exit 1; }
at "$C" ae8881724 printop
at "$C" bded54dce nested
at "$C" 6312d78407fcec06ebd9480a838d19c2af227546 uifont
at "$D" e4b8fcbe32156ca9c5158aefc20518a34eca6640 typesetter
for n in printop nested uifont typesetter; do
	W=$work/$n job "$n" bash "$q/appkit/$n.sh"
done
exit $status
