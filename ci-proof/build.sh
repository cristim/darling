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
cmake --build build --target darlingserver -j "$(nproc)"
strip -o out/darlingserver "$(find build/src/external/darlingserver -maxdepth 1 -name darlingserver -type f)"
cp darling/src/external/darlingserver/scripts/generate-rpc-wrappers.py out/
for f in rpc.h rpc.c rpc.internal.h; do cp "$(find build/src/external/darlingserver -name "$f" | head -1)" out/; done
# the loader is a bonus: the server is still uploaded when it does not build in this reduced checkout
if cmake --build build --target mldr -j "$(nproc)" > mldr.log 2>&1; then
	cp "$(find build/src/startup/mldr -maxdepth 1 -name mldr -type f)" out/mldr
else
	grep -aE 'error|Error' mldr.log | head -40
fi
git -C darling rev-parse HEAD > out/built-from
git -C darling submodule status src/external/darlingserver >> out/built-from
sha256sum out/*
