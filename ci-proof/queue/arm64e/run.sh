#!/usr/bin/env bash
# arm64e callbacks given to host libraries: the head passes; with one longjmp left signed it fails.
. "$(dirname "$0")/../../lib.sh"
q=$ci/queue
need clang python3 git
versions
W=$work/cocotron T=$work/darling I=$work/indium
git clone -q --filter=blob:none https://github.com/cristim/darling-cocotron.git "$W" || exit 1
git -C "$W" checkout -q --detach 3fdb4eb10e4448cae3787a2fd21bf978ac15b87b || exit 1
git clone -q --filter=blob:none --no-checkout https://github.com/darlinghq/darling.git "$T" || exit 1
git -C "$T" checkout -q --detach 53b225e1f || exit 1
git clone -q --filter=blob:none --no-checkout https://github.com/darlinghq/indium.git "$I" || exit 1
git -C "$I" checkout -q --detach b0129468e47b36b0501171d1d224a194f3a46be9 || exit 1
# only the submodules that the SDK and the framework headers link into, plus libcxx
python3 -I "$q/arm64e/headers.py" "$T" || exit 1
# the test looks for host headers in /usr/include only; libtiff puts tiffio.h in the multiarch directory
sudo ln -sf "/usr/include/$(uname -m)-linux-gnu/tiffio.h" /usr/include/tiffio.h
mkdir -p "$work/inc" && cp "$T/src/startup/mldr/elfcalls/elfcalls.h" "$work/inc/"
export W T I INC=$work/inc
job arm64e bash "$q/arm64e/test.sh"
exit $status
