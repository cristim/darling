#!/bin/bash
# Builds, assembles, and verifies nightly macOS-host Darling userland artifacts across all 4 guest
# architectures (arm64, x86_64, i386, ppc) and both macOS host engine architectures (arm64, x86_64).
#
# usage:
#   nightly-macos-userland.sh guest <arm64|x86_64|i386|ppc> <out_dir>
#   nightly-macos-userland.sh engine <arm64|x86_64> <out_dir>
#   nightly-macos-userland.sh assemble <in_dir> <out_dir> [--strict] [--commit SHA] [--date YYYYMMDD]
#   nightly-macos-userland.sh verify <nightly_dir>
set -euo pipefail
here=$(cd "$(dirname "$0")" && pwd -P)
src=$(cd "$here/../.." && pwd -P)
exec python3 "$here/nightly_macos_userland.py" "$src" "$@"
