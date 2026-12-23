#!/bin/bash
set -u; uname -m; uname -r; fail=0
git clone -q --filter=blob:none --no-checkout https://github.com/cristim/darling-xnu.git c && cd c && git sparse-checkout set --no-cone '/tests/madvise*' '/darling/src/libsystem_kernel/emulation/src/xnu_syscall/bsd/impl/mman/' && git checkout -q 851148dabccf3f55fd9d99fa2b915720f007a7bb || exit 1
echo '## with the change'; timeout 120 ruby tests/madvise-free-reuse.rb . || fail=1
for o in c23fc378e3c6616ea17f7835f30c3b9e23ce97a6 69818df3c32bb5a37552c4045f5fdd6f3d14f17d; do echo "## madvise.c of $o, new test: must fail"; git checkout -q $o -- darling/src/libsystem_kernel/emulation/src/xnu_syscall/bsd/impl/mman/madvise.c; if timeout 120 ruby tests/madvise-free-reuse.rb . > o.txt 2>&1; then echo PASSES; fail=1; fi; tail -3 o.txt; done
echo "fail=$fail"; exit $fail
