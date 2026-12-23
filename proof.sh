#!/bin/bash
# the new test with the nightly's launcher, then with the one built from this branch
set -u
here=$(dirname "$(realpath "$0")"); export DEBIAN_FRONTEND=noninteractive
apt-get update -q >/dev/null; apt-get install -yq --no-install-recommends ca-certificates curl jq xz-utils procps psmisc xdg-user-dirs libstdc++6 libegl1 libgl1 libglu1-mesa libx11-6 libxcursor1 libxext6 libxi6 libxrandr2 libxkbfile1 libxkbcommon0 libwayland-client0 libwayland-cursor0 libcairo2 libfontconfig1 libfreetype6 libgif7 libjpeg-turbo8 libpng16-16t64 libtiff6 libpulse0 libavcodec62 libavformat62 libavutil60 libswresample6 libswscale9 libdbus-1-3 libfuse2t64 fuse3 libvulkan1 libllvm21 libgbm1 ocl-icd-libopencl1 >/dev/null
mkdir -p /b; c=$(uname -m); c=${c/aarch64/arm64}; bash $here/prepare.sh nightly /b; bash $here/prepare.sh fetch /b macho host-$c
useradd -m tester; chown tester /prefix
apt-get install -yq python3 procps > /dev/null
t() { timeout -k 10 900 runuser -u tester -- env DPREFIX=/prefix/$1 PATH="$PATH:/opt/darling/bin" python3 /graceful.py < /dev/null; echo "$1: exit $?"; ps -eo pid,ppid,stat,etimes,args | grep -E 'darlingserver|mldr|launchd' | grep -v grep; }
cp $here/tests/launcher/graceful-shutdown.py /graceful.py; chmod 644 /graceful.py
echo "##### nightly's launcher"; t before
cp --preserve=mode /opt/darling/bin/darling /darling.nightly; stat -c '%A %U %n' /opt/darling/bin/darling
install -m 4755 $here/build/src/startup/darling /opt/darling/bin/darling; ldd /opt/darling/bin/darling | grep 'not found'
echo "##### new launcher"; t after || true
echo "##### server-death.py with the new launcher"; cp $here/tests/launcher/server-death.py /sd.py; chmod 644 /sd.py; timeout -k 10 900 runuser -u tester -- env DPREFIX=/prefix/after PATH="$PATH:/opt/darling/bin" python3 /sd.py < /dev/null; echo "exit $?"
echo "##### rootless"; chmod 755 /opt/darling/bin/darling; sysctl -w kernel.apparmor_restrict_unprivileged_userns=0 2>&1; timeout -k 10 900 runuser -u tester -- env DARLING_ROOTLESS=1 DPREFIX=/prefix/rootless PATH="$PATH:/opt/darling/bin" python3 /graceful.py < /dev/null; echo "exit $?"
exit 0
