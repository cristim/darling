# The sources as a module of their own name, TeaOwn, and the 4 tests against it; then ./p runs them.
set -e
m="-Xcc -fmodule-map-file=$PWD/shim/module.modulemap"
swiftc -swift-version 5 -emit-library -emit-module -module-name TeaOwn $m src/*.swift -o libTeaOwn.dylib
printf '#!/bin/sh\nr=0\n' > p
for t in di async lifecycle collections; do
  sed -e 's/^import TeaFoundation$/import TeaOwn/' -e 's/^var failures = 0$/var failures = 0; let unbuffered: Int32 = setvbuf(stdout, nil, _IONBF, 0)/' tests/teafoundation_${t}_swift.swift > $t.swift
  swiftc -swift-version 5 $m -I . -L . -lTeaOwn $t.swift -module-name t_$t -o t_$t
  printf 'echo "== %s"; ./t_%s || { echo "rc $?"; r=1; }\n' $t $t >> p
done
# Is the Lock protocol of macOS class-bound? The size of its existential: a number.
cat > lock.swift <<'S'
import Darwin
dlopen("/System/Library/PrivateFrameworks/TeaFoundation.framework/TeaFoundation", RTLD_NOW)
func size<T>(_: T.Type) -> Int { MemoryLayout<T>.size }
if let type = _typeByName("13TeaFoundation4Lock_p") { print("Lock", _openExistential(type, do: size)) } else { print("Lock none") }
S
swiftc lock.swift -o lock
printf './lock\nexit $r\n' >> p
chmod +x p
