import SwiftUI
import WidgetKit

func p(_ s: String) { print("SY \(s)") }
var env = EnvironmentValues()
p("renderingMode default \(env.widgetRenderingMode)")
p("margins default \(env.widgetContentMargins.top) \(env.widgetContentMargins.leading) \(env.widgetContentMargins.bottom) \(env.widgetContentMargins.trailing)")
env.widgetRenderingMode = .vibrant
p("renderingMode after set \(env.widgetRenderingMode)")
typealias K = EnvironmentValues.ShowsWidgetBackgroundKey
p("key value type \(K.Value.self) default \(K.defaultValue)")
let types: [(String, Any.Type)] = [("relevance", TimelineEntryRelevance.self), ("policy", TimelineReloadPolicy.self),
    ("accented", WidgetAccentedRenderingMode.self), ("context", TimelineProviderContext.self), ("family", WidgetFamily.self)]
for (n, t) in types {
    p("\(n) Equatable=\(t is any Equatable.Type) Hashable=\(t is any Hashable.Type) Codable=\(t is any Codable.Type) Custom=\(t is any CustomStringConvertible.Type) CaseIterable=\(t is any CaseIterable.Type)")
}
let r = TimelineEntryRelevance(score: 2)
p("relevance score \(r.score) duration \(r.duration)")
struct E: TimelineEntry { var date: Date }
p("entry default relevance nil=\(E(date: Date()).relevance == nil)")
let d = Date(timeIntervalSince1970: 1)
p("policy after==after \(TimelineReloadPolicy.after(d) == .after(d)) after!=other \(TimelineReloadPolicy.after(d) != .after(d + 1)) atEnd!=never \(TimelineReloadPolicy.atEnd != .never)")
let t = Timeline(entries: [E(date: d)], policy: .never)
p("timeline \(t.entries.count) \(t.policy == .never)")
let modes: [WidgetAccentedRenderingMode] = [.fullColor, .accented, .desaturated, .accentedDesaturated]
p("accented modes distinct \(modes.indices.allSatisfy { i in modes.indices.allSatisfy { (modes[i] == modes[$0]) == (i == $0) } })")
struct P: TimelineProvider {
    func placeholder(in context: Context) -> E { E(date: Date()) }
    func getSnapshot(in context: Context, completion: @escaping (E) -> Void) {}
    func getTimeline(in context: Context, completion: @escaping (Timeline<E>) -> Void) {}
}
let done = DispatchSemaphore(value: 0)
Task {
    let a: WidgetRelevance<Void> = await P().relevance()
    let b: WidgetRelevances<Void> = await P().relevances()
    _ = (a, b)
    p("defaults returned")
    done.signal()
}
p("wait \(done.wait(timeout: .now() + 20) == .success)")
_ = Text("x").widgetAccentable().widgetURL(nil)
_ = Image(systemName: "star").widgetAccentedRenderingMode(.fullColor)
_ = Image(systemName: "star").widgetAccentedRenderingMode(nil)
