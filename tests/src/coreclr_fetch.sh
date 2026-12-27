#!/bin/bash
# Puts Microsoft's .NET 10.0.16 runtime for this CPU where coreclr_initialize.c looks for it.
set -eu
case $(uname -m) in
  arm64) rid=osx-arm64 sum=33373e33c543962c02936761c1f5f0fa766896b503f878bc4b6bcb153175f1595e2788c40a9c8592bfc338cfc13080189668cc9b97dba396d8370dee1ba727f7;;
  x86_64) rid=osx-x64 sum=d0ee2807121728e01e0520f8e87c6cec3f0b450c86e6ceb41e52b73df2a02cf5f13d9845f7c2df0085ae93346710c4de12c91ddafe079d336f5ce78b9a2fa5cb;;
  *) echo "FAIL unknown CPU $(uname -m)"; exit 2;;
esac
dir=/private/tmp/coreclr-test
mkdir -p "$dir"
curl -fsSL --retry 3 -o "$dir/runtime.tar.gz" \
  "https://builds.dotnet.microsoft.com/dotnet/Runtime/10.0.16/dotnet-runtime-10.0.16-$rid.tar.gz"
got=$(shasum -a 512 "$dir/runtime.tar.gz" | cut -d' ' -f1)
[ "$got" = "$sum" ] || { echo "FAIL checksum $got"; exit 3; }
tar -xzf "$dir/runtime.tar.gz" -C "$dir"
ls "$dir/shared/Microsoft.NETCore.App/10.0.16/libcoreclr.dylib"
echo "PASS $rid"
