#!/usr/bin/env bash
# Host tests of the pending CMake path and Gestalt branches of darling and darling-Libc.
. "$(dirname "$0")/../lib.sh"
need git cc clang clang++ ninja make python3 ruby
# the mig and link tests were written against CMake 4, which splits and reports arguments differently
python3 -m venv "$work/venv" && "$work/venv/bin/pip" install -q cmake==4.5.1 || exit 1
export PATH=$work/venv/bin:$PATH
need cmake
versions
[ "$(id -u)" != 0 ] || exit 1
repo "$GITHUB_REPOSITORY_OWNER" darling
repo "$GITHUB_REPOSITORY_OWNER" darling-Libc
tree darling 73faab7d4ad1f44a8d9e008c3561ec8737b32076 mig
tree darling 04ad1616fd02442003efd20eac627e23a2cec472 gestalt
tree darling-Libc 4b41215769a4ec1fec129ed0b5f42c2ed6d5aad3 libc
# basic-headers links into these two submodules
for s in AvailabilityVersions architecture; do
	git -C "$work/gestalt" config "submodule.src/external/$s.url" "https://github.com/darlinghq/darling-$s.git"
	git -C "$work/gestalt" submodule update -q --init "src/external/$s" || exit 1
done
export DARLING_MIG=$work/mig DARLING_GESTALT=$work/gestalt LIBC_DIR=$work/libc
job mig-gestalt bash "$ci/darling/mig/all.sh"
exit $status
