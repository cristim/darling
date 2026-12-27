import AppIntents

// A widget that the user configures through an intent. As for TimelineProvider, no widget host calls any of this.

public struct AppIntentRecommendation<Intent> where Intent: WidgetConfigurationIntent {}

public protocol AppIntentTimelineProvider {
    associatedtype Entry: TimelineEntry
    associatedtype Intent: WidgetConfigurationIntent
    typealias Context = TimelineProviderContext

    func placeholder(in context: Context) -> Entry
    func snapshot(for configuration: Intent, in context: Context) async -> Entry
    func timeline(for configuration: Intent, in context: Context) async -> Timeline<Entry>
    func getSnapshot(for configuration: Intent, in context: Context, completion: @escaping (Entry) -> Void)
    func getTimeline(for configuration: Intent, in context: Context, completion: @escaping (Timeline<Entry>) -> Void)
    func recommendations() -> [AppIntentRecommendation<Intent>]
    func relevances() async -> WidgetRelevances<Intent>
    func relevance() async -> WidgetRelevance<Intent>
}

extension AppIntentTimelineProvider {
    public func getSnapshot(for configuration: Intent, in context: Context, completion: @escaping (Entry) -> Void) {
        Task { completion(await snapshot(for: configuration, in: context)) }
    }

    public func getTimeline(for configuration: Intent, in context: Context, completion: @escaping (Timeline<Entry>) -> Void) {
        Task { completion(await timeline(for: configuration, in: context)) }
    }

    public func recommendations() -> [AppIntentRecommendation<Intent>] { [] }

    public func relevances() async -> WidgetRelevances<Intent> { WidgetRelevances() }

    public func relevance() async -> WidgetRelevance<Intent> { WidgetRelevance() }
}
