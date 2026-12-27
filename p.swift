import Foundation
import GroupActivities
setvbuf(stdout, nil, _IONBF, 0)
var m = GroupActivityMetadata()
m.title = "Listen"; m.subtitle = "To this"; m.type = .watchTogether
m.fallbackURL = URL(string: "https://example.org/a"); m.supportsContinuationOnTV = true
func show(_ n: String, _ c: GroupActivityMetadata) {
    print(n, "title", c.title == m.title, c.title == nil, "subtitle", c.subtitle == m.subtitle, c.subtitle == nil,
          "url", c.fallbackURL == m.fallbackURL, c.fallbackURL == nil, "type", c.type == m.type, c.type == .generic, "tv", c.supportsContinuationOnTV)
}
do {
    let j = try JSONEncoder().encode(m); print("json bytes", j.count, "same as empty", try JSONEncoder().encode(GroupActivityMetadata()).count == j.count)
    show("json", try JSONDecoder().decode(GroupActivityMetadata.self, from: j))
} catch { print("json threw", error is EncodingError, error is DecodingError) }
do {
    show("plist", try PropertyListDecoder().decode(GroupActivityMetadata.self, from: PropertyListEncoder().encode(m)))
} catch { print("plist threw", error is EncodingError, error is DecodingError) }
