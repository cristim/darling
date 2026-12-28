# The sources as modules of their own names, TeaOwn and ChartsOwn, and the tests against them; then ./p runs them.
set -e
m="-Xcc -fmodule-map-file=$PWD/shim/module.modulemap"
own="s/^import TeaFoundation$/import TeaOwn/;s/TeaFoundation\./TeaOwn./g;s/^import TeaCharts$/import ChartsOwn/;s/TeaCharts\./ChartsOwn./g"
swiftc -swift-version 5 -emit-library -emit-module -module-name TeaOwn $m src/*.swift -o libTeaOwn.dylib
sed -e "$own" charts/FrameworkAssembly.swift > ChartsOwn.swift
swiftc -swift-version 5 -emit-library -emit-module -parse-as-library -module-name ChartsOwn $m -I . -L . -lTeaOwn ChartsOwn.swift -o libChartsOwn.dylib
printf '#!/bin/sh\nr=0\n' > p
for t in di async lifecycle collections binary routing misc charts; do
  sed -e "$own" -e 's/^var failures = 0$/var failures = 0; let unbuffered: Int32 = setvbuf(stdout, nil, _IONBF, 0)/' tests/teafoundation_${t}_swift.swift > $t.swift
  swiftc -swift-version 5 $m -I . -L . -lTeaOwn -lChartsOwn $t.swift -module-name t_$t -o t_$t
  printf 'echo "== %s"; ./t_%s || { echo "rc $?"; r=1; }\n' $t $t >> p
done
printf 'exit $r\n' >> p
chmod +x p
