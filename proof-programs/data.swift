import Foundation
import UniformTypeIdentifiers
for i in ["net.daringfireball.markdown","public.source-code","public.utf8-tab-separated-values-text","public.tab-separated-values-text","public.delimited-values-text","public.script","public.comma-separated-values-text"] {
  guard let t = UTType(i) else { print("DATA", i, "no type"); continue }
  print("DATA", i, "declared=\(t.isDeclared) desc=\(t.localizedDescription ?? "nil") ext=\(t.tags[.filenameExtension] ?? []) mime=\(t.tags[.mimeType] ?? []) super=\(t.supertypes.map(\.identifier).sorted())")
}
for e in ["md","markdown","mdown","mkd","markdn","txt","text","tsv","tab"] { let t = UTType(filenameExtension: e); print("DATA ext", e, t?.identifier ?? "nil", t?.isDeclared ?? false) }
for m in ["text/markdown","text/x-markdown"] { let t = UTType(mimeType: m); print("DATA mime", m, t?.identifier ?? "nil", t?.isDeclared ?? false) }
