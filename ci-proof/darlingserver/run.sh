#!/usr/bin/env bash
# Host test of the pending darlingserver overlay branch.
. "$(dirname "$0")/../lib.sh"
need git cc c++ python3 unshare
versions
[ "$(id -u)" != 0 ] || exit 1
repo "$GITHUB_REPOSITORY_OWNER" darlingserver
tree darlingserver c51d7691478d527e2091a8d6e8eef8bac88a4f85 dserver
repo darlinghq darling
tree darling e1da64e96d4ffd4cf848aa2e9c1babae35bd092a darling
export DSERVER=$work/dserver LIBSIMPLE_INCLUDE=$work/darling/src/libsimple/include GEN=$work/gen
# the headers a build generates, which the syntax check of darlingserver.cpp includes
mkdir -p "$GEN/gen/include/darlingserver" "$GEN/gen/internal-include/darlingserver" "$GEN/gen/src" "$GEN/cfg" "$GEN/codesign-include/kern"
python3 "$DSERVER/scripts/generate-rpc-wrappers.py" "$GEN/gen/include/darlingserver/rpc.h" \
	"$GEN/gen/internal-include/darlingserver/rpc.internal.h" "$GEN/gen/src/rpc.c" '"../include/darlingserver/rpc.h"' || exit 1
printf '#define LIBEXEC_PATH "/usr/local/libexec/darling"\n#define INSTALL_PREFIX "/usr/local"\n' > "$GEN/cfg/darling-config.h"
cp "$DSERVER/duct-tape/xnu/osfmk/kern/cs_blobs.h" "$GEN/codesign-include/kern/" || exit 1
ln -s gen/include "$GEN/include"
ln -s gen/internal-include "$GEN/internal-include"
job overlay bash "$ci/darlingserver/job.sh"
exit $status
