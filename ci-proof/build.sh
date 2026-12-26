#!/usr/bin/env bash
set -euo pipefail
export GIT_CONFIG_COUNT=1 GIT_CONFIG_KEY_0=safe.directory GIT_CONFIG_VALUE_0='*'
pacman-key --init
pacman-key --populate archlinuxarm
sed -i 's/^CheckSpace/#CheckSpace/' /etc/pacman.conf
pacman -Syu --noconfirm --needed --disable-sandbox --ignore 'linux-aarch64,linux-firmware*' \
	base-devel clang llvm cmake git file python pkgconf libcap libbsd openssl libxml2 dbus cairo gdk-pixbuf2 glib2 \
	librsvg libjpeg-turbo libpng libtiff giflib freetype2 fontconfig libx11 libxext libxrandr libxi libxcursor \
	xorgproto linux-api-headers
cd /w
mkdir -p out
cmake -S darling -B build -DCMAKE_INSTALL_PREFIX=/opt/darling-ci-proofxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxxx -DCMAKE_POSITION_INDEPENDENT_CODE=ON -DDEBIAN_PACKAGING=ON \
	-DCOMPONENTS=stock,jsc,cli_extra,cli_dev_gui_stubs -DCMAKE_BUILD_TYPE=RelWithDebInfo -DDARLING_BUILD_MACHO=OFF
collect() {
	cmake --build build --target darlingserver -j "$(nproc)"
	local bin
	bin=$(find build/src/external/darlingserver -maxdepth 1 -name darlingserver -type f)
	strip -o "out/darlingserver-$1" "$bin"
	readelf -d "$bin" | grep NEEDED
}
git -C darling/src/external/darlingserver apply --stat --apply /w/darling/ci-proof/ppc-thread-state.patch
git -C darling/src/external/darlingserver apply --stat --apply /w/darling/ci-proof/rpc-pointers.patch
collect sigstate
git -C darling/src/external/darlingserver apply --stat --apply /w/darling/ci-proof/region-recurse.patch
collect region
cp darling/src/external/darlingserver/scripts/generate-rpc-wrappers.py out/
for f in rpc.h rpc.c rpc.internal.h; do cp "$(find build/src/external/darlingserver -name "$f" | head -1)" out/; done
sha256sum out/*
