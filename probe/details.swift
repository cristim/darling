// Conversions and invalid values that the first probe left open.
import Foundation
import Accessibility
typealias Scope = AttributeScopes.AccessibilityAttributes
typealias P = Scope.AnnouncementPriorityAttribute
typealias H = Scope.HeadingLevelAttribute
typealias T = Scope.TextualContextAttribute
typealias Pitch = Scope.AdjustedPitchAttribute

func attempt(_ label: String, _ body: () throws -> Any) {
    do { print("\(label) -> \(try body())".replacingOccurrences(of: "\n", with: " ")) }
    catch let e as CocoaError { print("\(label) -> CocoaError \(e.code.rawValue)") }
    catch { print("\(label) -> \(type(of: error)) \(error)".replacingOccurrences(of: "\n", with: " ")) }
}
for v in [-2, -1, -0.75, -0.5, -0.1, 0, 0.1, 0.25, 0.5, 1, 2, .infinity, .nan] as [Double] {
    attempt("pitch \(v) to objc") { let n = try Pitch.objectiveCValue(for: v); return "\(n) type=\(String(cString: n.objCType))" }
    attempt("pitch objc \(v) to swift") { try Pitch.value(for: NSNumber(value: v)) }
}
for c in [T.TextualContext.plain, .console, .fileSystem, .messaging, .narrative, .sourceCode, .spreadsheet, .wordProcessing] {
    attempt("context \(c) to objc") { try T.objectiveCValue(for: c) }
    attempt("context \(c) and back") { try T.value(for: T.objectiveCValue(for: c)) }
    attempt("context raw string \(c.rawValue) to swift") { try T.value(for: c.rawValue as NSString) }
}
for s in ["", "nonsense", "AXTextualContextPlain", "AXTextualContextNonsense"] { attempt("context objc '\(s)'") { try T.value(for: s as NSString) } }
for p in [P.AnnouncementPriority.low, .default, .high] {
    attempt("priority \(p) and back") { try P.value(for: P.objectiveCValue(for: p)) }
    attempt("priority raw string \(p.rawValue) to swift") { try P.value(for: p.rawValue as NSString) }
}
for s in ["", "nonsense"] { attempt("priority objc '\(s)'") { try P.value(for: s as NSString) } }
for h in [H.HeadingLevel.unspecified, .h1, .h6] { attempt("heading \(h) to objc") { try H.objectiveCValue(for: h) } }
for n in [-1, 0, 1, 6, 7, 9, 2.7] as [Double] { attempt("heading objc \(n)") { try H.value(for: NSNumber(value: n)) } }
print("rawValue: \(String(describing: H.HeadingLevel(rawValue: 9))) \(String(describing: T.TextualContext(rawValue: "nonsense"))) \(String(describing: P.AnnouncementPriority(rawValue: "nonsense")))")

let wrongValues: [(String, Any)] = [("AXHeadingLevel", 5), ("AXHeadingLevel", "2"), ("AXPitch", "1.5"), ("AXTextualContext", 5), ("AXSpellOut", "yes"), ("AXCustom", "one"), ("AXIPANotation", 5), ("AXSpellOut", 1)]
for (name, value) in wrongValues {
    let n = NSAttributedString(string: "x", attributes: [.init(name): value])
    attempt("scoped from \(name)=\(value) (\(type(of: value)))") { try AttributedString(n, including: \.accessibility) }
    attempt("default from \(name)=\(value) (\(type(of: value)))") { AttributedString(n) }
}
for json in [#"["x",{"AXHeadingLevel":9}]"#, #"["x",{"AXTextualContext":"nonsense"}]"#, #"["x",{"AXAnnouncementPriority":"nonsense"}]"#, #"["x",{"AXPitch":7}]"#] {
    attempt("json \(json)") { try JSONDecoder().decode(AttributedString.self, from: Data(json.utf8), configuration: Scope.decodingConfiguration) }
}
let markdownCases: [(String, String)] = [(H.markdownName, "9"), (H.markdownName, "0"), (H.markdownName, "-1"), (H.markdownName, "2.5"), (H.markdownName, "true"),
               (T.markdownName, "'nonsense'"), (T.markdownName, "'AXTextualContextSourceCode'"), (T.markdownName, "'SourceCode'"), (T.markdownName, "5"),
               (P.markdownName, "'nonsense'"), (Pitch.markdownName, "7"), (Pitch.markdownName, "'x'"),
               (Scope.TextCustomAttribute.markdownName, "['one', 'two']"), (Scope.IPANotationAttribute.markdownName, "'lɪv'")]
for (k, v) in markdownCases {
    attempt("markdown \(k): \(v)") { try AttributedString(markdown: "^[x](\(k): \(v))", including: \.accessibility) }
}
