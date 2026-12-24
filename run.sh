#!/bin/bash
# Builds the test programs of mio and tokio for both CPUs, runs the Intel ones here, and packs them.
sw_vers -productVersion; cargo --version
export MACOSX_DEPLOYMENT_TARGET=11.0 CARGO_PROFILE_TEST_DEBUG=0 CARGO_TERM_COLOR=never
rustup target add aarch64-apple-darwin x86_64-apple-darwin > /dev/null 2>&1
git clone -q --depth 1 -b v1.0.3 https://github.com/tokio-rs/mio.git || echo "no mio"
git clone -q --depth 1 -b tokio-1.43.0 https://github.com/tokio-rs/tokio.git || echo "no tokio"
mkdir -p out
build() { # <name> <dir> <cargo arguments...>
  local n=$1 d=$2 t; shift 2
  for t in x86_64 aarch64; do
    mkdir -p out/$t
    (cd $d && cargo test --no-run --target $t-apple-darwin --message-format=json "$@" 2> build.err) > b.json || { echo "BUILD FAILED $n $t"; grep -E '^error' $d/build.err | head -5; }
    python3 - $n $t <<'P'
import json,shutil,sys
n,t=sys.argv[1:]
c=0
for l in open('b.json'):
    try: d=json.loads(l)
    except ValueError: continue
    if d.get('executable') and d.get('profile',{}).get('test'):
        shutil.copy(d['executable'],'out/%s/%s-%s'%(t,n,d['target']['name'])); c+=1
print('built',n,t,c)
P
  done
}
build mio mio --all-features
build tokio tokio/tokio --features full --test 'tcp_*' --test 'udp' --test 'uds_*' --test 'io_async_fd' --test 'signal_*' --test 'process_*' --test 'time_*' --test 'net_*'
strip -x out/*/* 2>/dev/null; codesign -f -s - out/*/* 2>/dev/null
for f in out/x86_64/*; do
  python3 - $f <<'P'
import subprocess,sys
f=sys.argv[1]
try:
    p=subprocess.run([f,'--test-threads=1'],stdout=subprocess.PIPE,stderr=subprocess.STDOUT,timeout=120); o=p.stdout.decode('utf8','replace'); r=p.returncode
except subprocess.TimeoutExpired as e: o=(e.stdout or b'').decode('utf8','replace'); r='timeout'
print('MAC',f.split('/')[-1],r,[l for l in o.splitlines() if l.startswith('test result')])
for l in o.splitlines():
    if l.startswith('test ') and l.endswith('FAILED'): print('  ',l)
P
done
for t in x86_64 aarch64; do tar -C out -cJf suites-$t.tar.xz $t; ls -l suites-$t.tar.xz | awk '{print $5}'; shasum -a 256 suites-$t.tar.xz; done
