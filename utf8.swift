import Foundation
typealias O = AttributedString.MarkdownParsingOptions
let file = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("u.md")
func run(_ name: String, _ f: () throws -> String) {
    do { print("utf8", name, "->", try f().debugDescription) } catch { let n = error as NSError; print("utf8", name, "->", type(of: error), n.domain, n.code) }
}
func s(_ a: AttributedString) -> String { String(a.characters) }
for (label, bytes) in [("a FF b", [0x61, 0xff, 0x62]), ("FF b", [0xff, 0x62]), ("a FF", [0x61, 0xff]), ("cut é", [0x61, 0xc3]), ("a NUL b", [0x61, 0, 0x62]), ("BOM a", [0xef, 0xbb, 0xbf, 0x61]), ("empty", [])] as [(String, [UInt8])] {
    let data = Data(bytes); try! data.write(to: file)
    for (n, o) in [("throw", O()), ("partial", O(failurePolicy: .returnPartiallyParsedIfPossible))] {
        run("\(label) data \(n)") { s(try AttributedString(markdown: data, options: o)) }
        run("\(label) data scope \(n)") { s(try AttributedString(markdown: data, including: \.foundation, options: o)) }
        run("\(label) file \(n)") { s(try AttributedString(contentsOf: file, options: o)) }
        run("\(label) ns data \(n)") { try NSAttributedString(markdown: data, options: o).string }
        run("\(label) ns file \(n)") { try NSAttributedString(contentsOf: file, options: o, baseURL: nil).string }
    }
}
