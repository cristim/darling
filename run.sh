#!/bin/bash
set -u; uname -m; fail=0
git clone -q --filter=blob:none --no-checkout https://github.com/cristim/darling-xnu.git c && cd c && git sparse-checkout set --no-cone '/tests/madvise*' '/darling/src/libsystem_kernel/emulation/src/xnu_syscall/bsd/impl/mman/' && git checkout -q 69818df3c32bb5a37552c4045f5fdd6f3d14f17d || exit 1
echo '## with the change'; timeout 120 ruby tests/madvise-free-reuse.rb . || fail=1
echo '## old madvise.c, new test: must fail'; git checkout -q c23fc378e3c6616ea17f7835f30c3b9e23ce97a6 -- darling/src/libsystem_kernel/emulation/src/xnu_syscall/bsd/impl/mman/madvise.c; if timeout 120 ruby tests/madvise-free-reuse.rb . > o.txt 2>&1; then echo PASSES; fail=1; fi; tail -3 o.txt
echo "fail=$fail"; exit $fail
