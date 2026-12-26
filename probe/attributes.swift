// Prints the names, value types and conversions of the documented accessibility attributes.
import Foundation
import Accessibility

typealias Scope = AttributeScopes.AccessibilityAttributes

func show(_ label: String, _ value: Any) { print("\(label): \(value)") }

func key<K: AttributedStringKey>(_ type: K.Type) {
    print("key \(K.self) name=\(K.name) value=\(K.Value.self) size=\(MemoryLayout<K>.size) inherited=\(K.inheritedByAddedText) boundaries=\(String(describing: K.runBoundaries)) invalidation=\(String(describing: K.invalidationConditions))")
    print("  encodable=\(K.self is any EncodableAttributedStringKey.Type) decodable=\(K.self is any DecodableAttributedStringKey.Type) objc=\(K.self is any ObjectiveCConvertibleAttributedStringKey.Type)")
    if let m = K.self as? any MarkdownDecodableAttributedStringKey.Type { print("  markdownName=\(m.markdownName)") }
}

func convert(_ label: String, _ build: (inout AttributedString) -> Void) {
    var s = AttributedString("x")
    build(&s)
    let plain = NSAttributedString(s)
    print("convert \(label)")
    for (k, v) in plain.attributes(at: 0, effectiveRange: nil) { print("  default \(k.rawValue) = \(v) [\(type(of: v))]") }
    do {
        let scoped = try NSAttributedString(s, including: \.accessibility)
        for (k, v) in scoped.attributes(at: 0, effectiveRange: nil) {
            print("  scoped \(k.rawValue) = \(v) isNSNumber=\(v is NSNumber) isNSString=\(v is NSString) isNSArray=\(v is NSArray)")
        }
        let back = try AttributedString(scoped, including: \.accessibility)
        print("  round trip equal=\(back == s)")
    } catch { print("  scoped error \(error)") }
    do {
        let data = try JSONEncoder().encode(s, configuration: Scope.encodingConfiguration)
        print("  json \(String(decoding: data, as: UTF8.self))")
        let back = try JSONDecoder().decode(AttributedString.self, from: data, configuration: Scope.decodingConfiguration)
        print("  json round trip equal=\(back == s)")
    } catch { print("  json error \(error)") }
}

key(Scope.TextCustomAttribute.self); key(Scope.IPANotationAttribute.self); key(Scope.HeadingLevelAttribute.self)
key(Scope.AdjustedPitchAttribute.self); key(Scope.TextualContextAttribute.self); key(Scope.QueueAnnouncementAttribute.self)
key(Scope.IncludesPunctuationAttribute.self); key(Scope.AnnouncementPriorityAttribute.self); key(Scope.SpellOutAttribute.self)

typealias P = Scope.AnnouncementPriorityAttribute.AnnouncementPriority
for p in [P.low, .default, .high] { print("priority \(p) raw=\(p.rawValue)") }
typealias H = Scope.HeadingLevelAttribute.HeadingLevel
for h in [H.unspecified, .h1, .h2, .h3, .h4, .h5, .h6] { print("heading \(h) raw=\(h.rawValue)") }
typealias T = Scope.TextualContextAttribute.TextualContext
for t in [T.plain, .console, .fileSystem, .messaging, .narrative, .sourceCode, .spreadsheet, .wordProcessing] { print("context \(t) raw=\(t.rawValue)") }
print("scope size=\(MemoryLayout<Scope>.size)")

convert("priority high") { $0.accessibilitySpeechAnnouncementPriority = .high }
convert("priority low") { $0.accessibilitySpeechAnnouncementPriority = .low }
convert("priority default") { $0.accessibilitySpeechAnnouncementPriority = .default }
convert("pitch") { $0.accessibilitySpeechAdjustedPitch = 0.5 }
convert("queued") { $0.accessibilitySpeechAnnouncementsQueued = true }
convert("punctuation") { $0.accessibilitySpeechIncludesPunctuation = true }
convert("spell out") { $0.accessibilitySpeechSpellsOutCharacters = true }
convert("ipa") { $0.accessibilitySpeechPhoneticNotation = "lɪv" }
convert("heading") { $0.accessibilityHeadingLevel = .h2 }
convert("context") { $0.accessibilityTextualContext = .sourceCode }
convert("custom") { $0.accessibilityTextCustom = ["one", "two"] }

func fromObjC(_ label: String, _ name: String, _ value: Any) {
    let n = NSAttributedString(string: "x", attributes: [NSAttributedString.Key(name): value])
    do { print("from objc \(label): \(try AttributedString(n, including: \.accessibility))".replacingOccurrences(of: "\n", with: " ")) }
    catch { print("from objc \(label): error \(error)") }
}
fromObjC("priority unknown", Scope.AnnouncementPriorityAttribute.name, "nonsense")
fromObjC("priority wrong class", Scope.AnnouncementPriorityAttribute.name, 5)
fromObjC("pitch 2", Scope.AdjustedPitchAttribute.name, 2)
fromObjC("heading 9", Scope.HeadingLevelAttribute.name, 9)

func markdown(_ text: String) {
    do {
        let s = try AttributedString(markdown: text, including: \.accessibility)
        print("markdown \(text): \(s)".replacingOccurrences(of: "\n", with: " "))
    } catch { print("markdown \(text): error \(error)") }
}
for (k, v) in [(Scope.HeadingLevelAttribute.markdownName, "2"), (Scope.HeadingLevelAttribute.markdownName, "'h2'"),
               (Scope.TextualContextAttribute.markdownName, "'sourceCode'"),
               (Scope.TextualContextAttribute.markdownName, "'\(T.sourceCode.rawValue)'"),
               (Scope.AnnouncementPriorityAttribute.markdownName, "'high'"),
               (Scope.AnnouncementPriorityAttribute.markdownName, "'\(P.high.rawValue)'"),
               (Scope.AdjustedPitchAttribute.markdownName, "0.5"), (Scope.SpellOutAttribute.markdownName, "true")] {
    markdown("^[x](\(k): \(v))")
}
