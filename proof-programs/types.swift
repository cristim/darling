import Foundation
import UniformTypeIdentifiers
let ids = ["public.plain-text","public.utf8-plain-text","public.utf16-external-plain-text","public.utf16-plain-text","public.text","public.delimited-values-text","public.comma-separated-values-text","public.tab-separated-values-text","public.utf8-tab-separated-values-text","public.json","public.source-code","public.swift-source","public.data","public.image","public.png","public.jpeg","public.rtf","public.html","public.url","public.file-url","com.apple.flat-rtfd","com.apple.traditional-mac-plain-text"]
for i in ids { let t = UTType(i); print("TYPE", i, "ext=\(t?.preferredFilenameExtension ?? "nil") mime=\(t?.preferredMIMEType ?? "nil") tags=\(t?.tags.map { "\($0.key.rawValue)=\($0.value)" }.sorted().description ?? "no type")") }
