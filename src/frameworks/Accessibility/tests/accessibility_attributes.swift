// Copyright (C) 2026 Lubos Dolezel
//
// The accessibility attributes of AttributedString. Passes on macOS 26.7.3 too.
import Foundation
import Accessibility

typealias Scope = AttributeScopes.AccessibilityAttributes

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}

// Encodes and decodes a value as an attributed string does.
struct Box<Key: CodableAttributedStringKey>: Codable {
    let value: Key.Value
    init(_ value: Key.Value) { self.value = value }
    init(from decoder: Decoder) throws { value = try Key.decode(from: decoder) }
    func encode(to encoder: Encoder) throws { try Key.encode(value, to: encoder) }
}

func test<Key: CodableAttributedStringKey & MarkdownDecodableAttributedStringKey>(
    _ keyPath: WritableKeyPath<AttributedString, Key.Value?>, _ key: Key.Type, _ value: Key.Value,
    name: String, markdownName: String, objectiveC: NSObject, json: String
) throws {
    check(Key.name == name, "\(name): name")
    check(Key.markdownName == markdownName, "\(name): Markdown name")

    var string = AttributedString("x")
    string[keyPath: keyPath] = value
    check(string[Key.self] == value, "\(name): the property sets the attribute")

    let converted = try NSAttributedString(string, including: \.accessibility)
    let attributes = converted.attributes(at: 0, effectiveRange: nil)
    check(attributes.count == 1 && (attributes[.init(name)] as? NSObject) == objectiveC, "\(name): Objective-C value")
    // Without a scope, Foundation looks for the scopes of the loaded frameworks.
    let byDefault = NSAttributedString(string).attribute(.init(name), at: 0, effectiveRange: nil)
    check((byDefault as? NSObject) == objectiveC, "\(name): converted without naming the scope")

    let encoded = try JSONEncoder().encode([Box<Key>(value)])
    check(String(decoding: encoded, as: UTF8.self) == "[\(json)]", "\(name): JSON")
    check(try JSONDecoder().decode([Box<Key>].self, from: encoded)[0].value == value, "\(name): from JSON")

    let markdown = try AttributedString(
        markdown: "^[x](\(markdownName): \(json.replacingOccurrences(of: "\"", with: "'")))", including: \.accessibility,
        options: .init(allowsExtendedAttributes: true))
    check(markdown[Key.self] == value, "\(name): from Markdown")
}

func fromObjectiveC(_ name: String, _ value: Any) throws -> AttributedString {
    try AttributedString(NSAttributedString(string: "x", attributes: [.init(name): value]), including: \.accessibility)
}

try test(\.accessibilityTextCustom, Scope.TextCustomAttribute.self, ["one", "two"], name: "AXCustom",
         markdownName: "accessibilityTextCustom", objectiveC: ["one", "two"] as NSArray, json: #"["one","two"]"#)
try test(\.accessibilitySpeechPhoneticNotation, Scope.IPANotationAttribute.self, "lɪv", name: "AXIPANotation",
         markdownName: "accessibilitySpeechPhoneticNotation", objectiveC: "lɪv" as NSString, json: #""lɪv""#)
try test(\.accessibilitySpeechIncludesPunctuation, Scope.IncludesPunctuationAttribute.self, true, name: "AXPunctuation",
         markdownName: "accessibilitySpeechIncludesPunctuation", objectiveC: true as NSNumber, json: "true")
try test(\.accessibilitySpeechSpellsOutCharacters, Scope.SpellOutAttribute.self, true, name: "AXSpellOut",
         markdownName: "accessibilitySpeechSpellsOutCharacters", objectiveC: true as NSNumber, json: "true")
try test(\.accessibilitySpeechAnnouncementsQueued, Scope.QueueAnnouncementAttribute.self, true, name: "AXQueueAnnouncement",
         markdownName: "accessibilitySpeechAnnouncementsQueued", objectiveC: true as NSNumber, json: "true")
try test(\.accessibilitySpeechAdjustedPitch, Scope.AdjustedPitchAttribute.self, 0.5, name: "AXPitch",
         markdownName: "accessibilitySpeechAdjustedPitch", objectiveC: 1.5 as NSNumber, json: "0.5")
try test(\.accessibilityHeadingLevel, Scope.HeadingLevelAttribute.self, .h2, name: "AXHeadingLevel",
         markdownName: "accessibilityHeadingLevel", objectiveC: 2 as NSNumber, json: "2")
try test(\.accessibilityTextualContext, Scope.TextualContextAttribute.self, .sourceCode, name: "AXTextualContext",
         markdownName: "accessibilityTextualContext", objectiveC: "AXTextualContextSourceCode" as NSString, json: #""sourceCode""#)
try test(\.accessibilitySpeechAnnouncementPriority, Scope.AnnouncementPriorityAttribute.self, .high, name: "AXAnnouncementPriority",
         markdownName: "accessibilitySpeechAnnouncementPriority", objectiveC: "AXAnnouncementPriorityHigh" as NSString, json: #""high""#)

for (priority, string) in [(Scope.AnnouncementPriorityAttribute.AnnouncementPriority.low, "AXAnnouncementPriorityLow"),
                           (.default, "AXAnnouncementPriorityDefault"), (.high, "AXAnnouncementPriorityHigh")] {
    check(try Scope.AnnouncementPriorityAttribute.objectiveCValue(for: priority) == string as NSString, "\(priority) to \(string)")
    check(try Scope.AnnouncementPriorityAttribute.value(for: string as NSString) == priority, "\(string) to \(priority)")
}
check(try fromObjectiveC("AXAnnouncementPriority", "nonsense").accessibilitySpeechAnnouncementPriority == .default,
      "an unknown priority is the default one")
check(try fromObjectiveC("AXHeadingLevel", 9).accessibilityHeadingLevel == .unspecified, "an unknown heading level is unspecified")
do {
    _ = try fromObjectiveC("AXAnnouncementPriority", 5)
    check(false, "a number is not a priority")
} catch {
    check((error as? CocoaError)?.code == .coderInvalidValue, "a number is not a priority")
}

print(failures == 0 ? "PASS: accessibility_attributes" : "FAIL: accessibility_attributes (\(failures))")
exit(failures == 0 ? 0 : 1)
