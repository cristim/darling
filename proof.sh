#!/usr/bin/env bash
# packages | build | nightly | test, in this order, as root in an ubuntu:26.04 container on an arm64 runner.
set -euo pipefail
NIGHTLY=nightly/20261221/darling-20261221-a187a99405
URL=https://objectstorage.eu-frankfurt-1.oraclecloud.com/n/frkl6trjljgg/b/darlinghq/o
PR4625=ec52b6f207 PR4628=4dc6e6c924
R=/opt/darling/libexec/darling MLDR=$R/usr/libexec/darling/mldr
L=$PWD/logs; mkdir -p "$L" /t
export DEBIAN_FRONTEND=noninteractive

packages() {
	apt-get update -q
	apt-get install -yq --no-install-recommends ca-certificates curl xz-utils git procps xdg-user-dirs llvm lld \
		clang cmake make bison flex pkg-config libfmt-dev g++ libbsd-dev libssl-dev libxml2-dev libdbus-1-dev libcap2-bin python3-yaml \
		libstdc++6 libegl1 libgl1 libglu1-mesa libx11-6 libxcursor1 libxext6 libxi6 libxrandr2 libxkbfile1 libxkbcommon0 \
		libwayland-client0 libwayland-cursor0 libcairo2 libfontconfig1 libfreetype6 libgif7 libjpeg-turbo8 \
		libpng16-16t64 libtiff6 libpulse0 libavcodec62 libavformat62 libavutil60 libswresample6 libswscale9 \
		libdbus-1-3 libfuse2t64 fuse3 libvulkan1 mesa-vulkan-drivers libllvm21 libgbm1 ocl-icd-libopencl1 > "$L/apt.log" 2>&1 || { tail -20 "$L/apt.log"; exit 1; }
	getconf PAGESIZE; uname -rm
}

build() {
	export GIT_LFS_SKIP_SMUDGE=1 GIT_AUTHOR_NAME=ci GIT_AUTHOR_EMAIL=ci@invalid GIT_COMMITTER_NAME=ci GIT_COMMITTER_EMAIL=ci@invalid
	git config --global --add safe.directory '*'
	git clone -q --filter=blob:none --no-checkout https://github.com/darlinghq/darling.git /src
	cd /src
	local base pr sha tree
	base=$(git rev-parse --verify "${NIGHTLY##*-}^{commit}")
	git fetch -q origin pull/4625/head pull/4628/head
	git checkout -q --detach "$base"
	git submodule update -q --init --depth 1 --jobs 8 src/external/{darlingserver,cctools-port,bootstrap_cmds,dolphin-ppc,moira,multiversal,cctools,architecture,dyld,xnu}
	for pr in 4625 4628; do
		sha=PR$pr; sha=$(git rev-parse --verify "${!sha}^{commit}")
		tree=$(git merge-tree --write-tree --no-messages --merge-base="$(git merge-base origin/master "$sha")" "$base" "$sha")
		git checkout -q --detach "$(git commit-tree "$tree" -p "$base" -m "$pr")"
		echo "== PR $pr at $sha on the nightly's $base"; git diff --stat "$base" HEAD | cat
		cmake -S . -B /build -DDARLING_BUILD_MACHO=OFF '-DDARLING_EMU_GUESTS=x86_64;i386' -DCMAKE_INSTALL_PREFIX=/opt/darling -DCMAKE_BUILD_TYPE=RelWithDebInfo \
			-DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ > "$L/configure-$pr.log" 2>&1 || { tail -30 "$L/configure-$pr.log"; exit 1; }
		cmake --build /build --parallel "$(nproc)" --target mldr > "$L/build-$pr.log" 2>&1 || { grep -E 'error|\*\*\*' "$L/build-$pr.log"; exit 1; }
		cp "$(find /build/src/startup -type f -name mldr -perm -u+x)" "/t/mldr-$pr"
	done
	sha256sum /t/mldr-*
}

nightly() {
	local part file=${NIGHTLY##*/}
	curl -fsS --retry 3 -o /t/sums "$URL/${NIGHTLY//\//%2F}-SHA256SUMS"
	for part in macho host-arm64; do
		curl -fsS --retry 3 -o "/t/$file-$part.tar.xz" "$URL/${NIGHTLY//\//%2F}-$part.tar.xz"
		(cd /t && grep -E "[ *]$file-$part.tar.xz\$" sums | sha256sum -c -)
		tar -xJf "/t/$file-$part.tar.xz" -C /; rm "/t/$file-$part.tar.xz"
	done
	cp "$MLDR" /t/mldr-nightly
	# x86_64-only programs: the nightly's own env and echo, and the Metal probe linked against the nightly
	llvm-lipo "$R/usr/bin/env" -thin x86_64 -output /t/env64
	llvm-lipo "$R/bin/echo" -thin x86_64 -output /t/echo64
	local a
	for a in x86_64 arm64; do
		clang -target "$a-apple-macos11" -c metal-device.c -o "/t/metal-$a.o"
		ld64.lld -arch "$a" -platform_version macos 11 11 -syslibroot "$R" -o "/t/metal-$a" "/t/metal-$a.o" \
			"$R/usr/lib/libSystem.B.dylib" "$R/System/Library/Frameworks/Metal.framework/Versions/A/Metal"
	done
	# #4625's setup: a complete library root next to an install whose dynamic linker is arm64 only
	cp -a "$R" /x86root
	llvm-lipo "$R/usr/lib/dyld" -remove x86_64 -remove i386 -output /t/dyld-arm; chmod 755 /t/dyld-arm
	cp -p "$R/usr/lib/dyld" /t/dyld-full
	llvm-lipo -archs /t/dyld-full /t/dyld-arm 2>/dev/null || { llvm-lipo -archs /t/dyld-full; llvm-lipo -archs /t/dyld-arm; }
	useradd -m tester; chown tester /prefix; chmod -R a+rX /t /x86root
}

guest() { # <seconds> <darling arguments>...
	local s=$1; shift
	timeout -k 10 "$s" runuser -u tester -- env DPREFIX="/prefix/p" PATH="$PATH:/opt/darling/bin" darling "$@" < /dev/null
}
stop() { guest 60 shutdown > /dev/null 2>&1 || :; pkill -KILL -u tester || :; sleep 1; }

run() { # <mldr> <test> <seconds> <text of a pass> <arguments>...
	local m=$1 t=$2 s=$3 want=$4 log=$L/$2-$1.log rc=0 d=/prefix/p/private/var/log/dserver.log flood status; shift 4
	: > "$d" 2>/dev/null || :
	guest "$s" shell "$@" > "$log" 2>&1 || rc=$?
	flood=$(grep -ac 'unimplemented for architecture' "$d" || :)
	if ((rc == 0)) && grep -qaE "$want" "$log"; then status=PASS; else status=FAIL; fi
	printf '%s\t%s\t%s\trc=%s\tflood=%s\t%s\n' "$t" "$m" "$status" "$rc" "$flood" "$(grep -aE 'mismatch|x86-child|metal-device|Invalid instruction|Iridium|Indium' "$log" | tr '\n' ';' | cut -c1-300)" | tee -a "$L/results.tsv"
	((rc != 124 && rc != 137)) || { stop; guest 120 shell true > /dev/null 2>&1 || echo "reboot failed"; }
}

test_all() {
	local m V=/Volumes/SystemRoot
	guest 300 shell true > "$L/boot.log" 2>&1 || { cat "$L/boot.log"; exit 1; }
	stop; ln -s "$V/x86root" /prefix/p/x86root
	for m in nightly 4625 4628; do
		stop; cp "/t/mldr-$m" "$MLDR"; [[ ! -e $R/bin/mldr ]] || cp "/t/mldr-$m" "$R/bin/mldr"
		cp /t/dyld-full "$R/usr/lib/dyld"
		guest 120 shell true > "$L/boot-$m.log" 2>&1 || { echo "$m does not boot"; cat "$L/boot-$m.log"; continue; }
		run "$m" x86-direct 60 x86-child "$V/t/echo64" x86-child
		run "$m" metal-arm64 90 'metal-device: returned' "$V/t/metal-arm64"
		run "$m" metal-x86_64 90 'metal-device: returned' "$V/t/metal-x86_64"
		stop; cp /t/dyld-arm "$R/usr/lib/dyld"
		guest 120 shell true >> "$L/boot-$m.log" 2>&1 || { echo "$m does not boot with the arm64 dyld"; continue; }
		run "$m" root-direct 60 x86-child /usr/bin/env __mldr_DYLD_ROOT_PATH=/x86root DYLD_ROOT_PATH=/x86root "$V/t/echo64" x86-child
		run "$m" root-child 60 x86-child /usr/bin/env __mldr_DYLD_ROOT_PATH=/x86root DYLD_ROOT_PATH=/x86root "$V/t/env64" "$V/t/echo64" x86-child
	done
	stop
	{ echo '| test | mldr | result | rc | server errors | output |'; echo '|---|---|---|---|---|---|'; sed 's/|/\\|/g; s/\t/ | /g; s/^/| /; s/$/ |/' "$L/results.tsv"; } | tee -a "${GITHUB_STEP_SUMMARY:-/dev/null}"
	local want t
	want='root-child 4625|metal-x86_64 4628|root-direct nightly|x86-direct nightly|metal-arm64 nightly'
	while read -r -d '|' t; do grep -qP "^${t% *}\t${t#* }\tPASS" "$L/results.tsv" || { echo "not passed: $t"; want=bad; }; done <<< "$want|"
	[[ $want != bad ]]
}

case ${1:-} in packages|build|nightly) "$1" ;; test) test_all ;; *) exit 2 ;; esac
