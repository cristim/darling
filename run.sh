# Prints labels and counts only, no text that Apple's framework produces.
set -u
F="-swift-version 5 -target x86_64-apple-macosx26.0"
rc=0
run() { # name, expected (pass|fail), dir with a module or ""
  if [ -n "$3" ]; then swiftc $F -I "$3" -L "$3" -lGeoToolbox -Xlinker -rpath -Xlinker "$PWD/$3" tests/geotoolbox.swift -o "t-$1" 2>"$1.err"
  else # Apple's SDK does not declare the members of the last part
    mkdir -p pub; sed '/^\/\/ The members the public module interface does not show/,/^print(failures/{/^print(failures/!d;}' tests/geotoolbox.swift > pub/geotoolbox.swift
    swiftc $F pub/geotoolbox.swift -o "t-$1" 2>"$1.err"; fi || { echo "$1: test does not compile"; grep error: "$1.err"; rc=1; return; }
  perl -e 'alarm 60; exec @ARGV' "./t-$1" > "$1.out" 2>&1; s=$?
  echo "== $1: exit $s, ok $(grep -c '^ok:' "$1.out"), FAIL $(grep -c '^FAIL:' "$1.out"), expected $2"
  grep -E '^(LOADED|FAIL):' "$1.out"
  if [ "$2" = pass ]; then [ $s = 0 ] || rc=1; else grep -q '^FAIL: .*description\|^FAIL: c5 public' "$1.out" || rc=1; fi
}
lib() { # dir, sed program
  mkdir -p "$1"; sed -e "$2" src/PlaceDescriptor.swift > "$1/P.swift"
  [ -z "$2" ] || ! cmp -s "$1/P.swift" src/PlaceDescriptor.swift || { echo "$1: mutation did not apply"; rc=1; }
  swiftc $F -enable-library-evolution -parse-as-library -module-name GeoToolbox -emit-library -emit-module -emit-module-path "$1/GeoToolbox.swiftmodule" \
    -Xlinker -install_name -Xlinker @rpath/libGeoToolbox.dylib "$1/P.swift" -o "$1/libGeoToolbox.dylib" || { echo "$1: module does not compile"; rc=1; }
}
lib ours '' & lib noaddress '/known.append("address")/d' & lib nomapkit '/known.append("MapKit/d' & lib noname 's/commonName.map {.*} ?? //' &
wait
lib nameonlyalone 's/\\(place) with/Place with/' & lib mapkitelse '/coordinate != nil { known/{N;s/}\n[[:space:]]*if serviceIdentifier/} else if serviceIdentifier/;}' &
wait
run apple pass ""
run ours pass ours
run noaddress fail noaddress
run nomapkit fail nomapkit
run noname fail noname
run nameonlyalone fail nameonlyalone
run mapkitelse fail mapkitelse
cat > show.swift <<'S'
import GeoToolbox
import CoreLocation
let c = CLLocationCoordinate2D(latitude: 1, longitude: 2)
print(PlaceDescriptor(representations: [.address("a"), .coordinate(c)], commonName: "Cafe"))
print(PlaceDescriptor(representations: [], commonName: nil))
S
swiftc $F -I ours -L ours -lGeoToolbox -Xlinker -rpath -Xlinker "$PWD/ours" show.swift -o show && { echo "== our wording"; ./show; }
exit $rc
