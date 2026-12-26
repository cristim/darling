cd "$(dirname "$0")"
check() { printf 'import AppKit\nimport PencilKit\n%s\n' "$2" > t.swift; r=$(swiftc -typecheck -target x86_64-apple-macosx${3:-26.0} t.swift 2>&1 | grep -m1 'error:' | sed 's/.*error: //'); echo "$1: ${r:-accepted}"; }
for p in "ink = PKInk(.pen, color: .red)" "path = PKStrokePath()" "transform = .identity" "mask = nil"; do check "PKStroke.${p%% *}" "func f(_ x: inout PKStroke) { x.$p }"; done
for p in "color = .red" "inkType = .pen"; do check "PKInk.${p%% *}" "func f(_ x: inout PKInk) { x.$p }"; done
for p in "location = .zero" "size = .zero" "opacity = 1"; do check "PKStrokePoint.${p%% *}" "func f(_ x: inout PKStrokePoint) { x.$p }"; done
check "PKStrokePath.creationDate" "func f(_ x: inout PKStrokePath) { x.creationDate = Date() }"
for t in pen pencil marker monoline fountainPen watercolor crayon reed; do check "InkType.$t on 11" "let x = PKInkingTool.InkType.$t" 11.0; done
for t in Pen Pencil Marker Monoline FountainPen Watercolor Crayon Reed; do printf '#import <PencilKit/PencilKit.h>\nid x(void) { return PKInkType%s; }\n' $t > t.m; echo "PKInkType$t on 11: $(clang -fsyntax-only -Wunguarded-availability -target x86_64-apple-macosx11.0 t.m 2>&1 | grep -m1 -E 'warning:|error:' | sed 's/.*: \(warning\|error\): //; s/.*warning: //')"; done
