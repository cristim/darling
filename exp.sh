#!/bin/bash
set -u
here=$(dirname "$(realpath "$0")"); export DEBIAN_FRONTEND=noninteractive
apt-get update -q >/dev/null; apt-get install -yq --no-install-recommends ca-certificates curl jq xz-utils procps psmisc xdg-user-dirs libstdc++6 libegl1 libgl1 libglu1-mesa libx11-6 libxcursor1 libxext6 libxi6 libxrandr2 libxkbfile1 libxkbcommon0 libwayland-client0 libwayland-cursor0 libcairo2 libfontconfig1 libfreetype6 libgif7 libjpeg-turbo8 libpng16-16t64 libtiff6 libpulse0 libavcodec62 libavformat62 libavutil60 libswresample6 libswscale9 libdbus-1-3 libfuse2t64 fuse3 libvulkan1 libllvm21 libgbm1 ocl-icd-libopencl1 >/dev/null
mkdir -p /b; c=$(uname -m); c=${c/aarch64/arm64}; bash $here/prepare.sh nightly /b; bash $here/prepare.sh fetch /b macho host-$c
useradd -m tester; chown tester /prefix
apt-get install -yq clang lld python3 > /dev/null; tar xf $here/overlay.tar -C /
L=/opt/darling/libexec/darling; A=$c; F=$L/System/Library/Frameworks
mkdir -p /prefix/w; clang -target $A-apple-macos11 -ffreestanding -fno-stack-protector -g -c $here/probe.c -o /prefix/w/p.o
ld64.lld -arch $A -platform_version macos 11.0 11.0 -syslibroot $L -F/System/Library/Frameworks -o /prefix/w/p /prefix/w/p.o -lSystem -framework CoreGraphics -framework CoreFoundation -undefined dynamic_lookup 2>&1 | head -20
chmod -R a+rX /prefix/w; ls -l /prefix/w
d() { timeout -k 5 "$1" runuser -u tester -- env DPREFIX=/prefix/p PATH="$PATH:/opt/darling/bin" darling "${@:2}" < /dev/null 2>&1; }
d 300 shell true; for a in 0 1 2; do echo "##### probe $a"; d 100 shell /Volumes/SystemRoot/prefix/w/p $a; echo "exit $?"; done
cp $here/t03-$A /prefix/w/t03; chmod 755 /prefix/w/t03; echo "##### the test"; d 100 shell /Volumes/SystemRoot/prefix/w/t03; echo "exit $?"
exit 0
