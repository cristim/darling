# macOS-Host Userland Builders (`src/startup/mldr/macos/userland`)

SPDX-License-Identifier: GPL-3.0-only

Reproducible, source-based builders and Mach-O verifiers for the 4-arch macOS-host Darling userland (`arm64`, `x86_64`, `i386`, `ppc`).

## Tools

### `build_darlinghost.sh`

Builds `/usr/lib/libdarlinghost.dylib` from a single `gen/<lib>.c` hostlib table across all four guest architectures so emulated stubs never drift out of sync with the table hash (`___dh_abi_hash`):

```sh
LD64=/path/to/powerpc-apple-darwin8-ld \
  src/startup/mldr/macos/userland/build_darlinghost.sh all OUT
```

- `arm64`: delegates to `src/desktop-integration/darlinghost/tools/build_client.sh guest`, targeting macOS `11.0`.
- `x86_64`: generates trap stubs via `hostlib-stubgen.py x86_64`, targeting macOS `10.6` with `LD64`/`nm` (no chained fixups).
- `i386`: generates trap stubs via `hostlib-stubgen.py i386`, targeting macOS `10.6` with `LD64`.
- `ppc`: generates trap stubs via `hostlib-stubgen.py ppc`, targeting macOS `10.5` with `LD64`/`as`/`nm` and verifying no `LC_DYLD_INFO` or `LC_DYLD_INFO_ONLY` load command is emitted.

Optional environment variables:
- `TABLE`: path to `gen/<lib>.c` (default: `src/startup/mldr/emu/hostlib/gen/libdarlinghost.c`).
- `LIB_NAME`, `LIB_INDEX`: override the `HL_LIB` / `HL_LIB_INDEX` macros passed to `hl_dump.c`.
- `EXPECT_HASH`: 16-hex digest pin (e.g. `bc750aaf74ba54a3` for the 31-fn table or a newer 36-fn table digest from `pr/video-hostlib-gl` / `#7567`); fails loudly if the table hash differs.
- `SKIP_ARM64_CLIENT=1`: skip building the `arm64` guest client (for non-`libdarlinghost` table tests).

Each built architecture writes `<OUT>/<arch>/usr/lib/libdarlinghost.dylib` and a deterministic `<OUT>/<arch>/manifest.txt` with zero host paths:
- emulated stubs (`x86_64`, `i386`, `ppc`): `arch`, `kind`, `install_name`, `minos`, `abi_hash`, `fn_count`, `sha256`.
- native `arm64` client (does not embed `___dh_abi_hash`): `arch`, `kind`, `install_name`, `minos`, `table_abi_hash`, `table_fn_count`, `exported_count`, `sha256`.

### `check_userland.py`

Read-only Mach-O verifier (never executes the inspected binary). Enforces:
- exact thin architecture slice (`--arch`),
- exact install name (`--install-name`),
- minimum macOS version (`--minos`),
- no `LC_DYLD_CHAINED_FIXUPS` (default on),
- PPC 10.5 rule (`--ppc-105`: `LC_VERSION_MIN_MACOSX 10.5`, no `LC_DYLD_INFO`/`LC_DYLD_INFO_ONLY`),
- no `_elfcalls` symbols or Linux/elfcalls load commands (default on),
- no host toolchain/Homebrew/Xcode/home path load commands (default on),
- exact (`--expect-exports`) or subset (`--subset-of`) symbol checks,
- exact 8 raw big-endian bytes of `___dh_abi_hash` in `(__DATA,__data)` (`--expect-abi-hash`).

## Tests

```sh
LD64=/path/to/powerpc-apple-darwin8-ld bash tests/mldr/macos/userland_darlinghost_test.sh
```
