import AppIntents
import Foundation
@_spi(ForOpenSwiftUIOnly) import SwiftUI

// Darling has no widget host: a configuration keeps what it is given and shows nothing.

public struct StaticConfiguration<Content>: WidgetConfiguration where Content: View {
    private let kind: String
    private let provider: Any
    private let content: Any

    public init<Provider>(kind: String, provider: Provider, @ViewBuilder content: @escaping (Provider.Entry) -> Content)
        where Provider: TimelineProvider {
        self.kind = kind
        self.provider = provider
        self.content = content
    }

    public var body: EmptyWidgetConfiguration { EmptyWidgetConfiguration() }
}

public struct AppIntentConfiguration<Intent, Content>: WidgetConfiguration where Intent: WidgetConfigurationIntent, Content: View {
    private let kind: String
    private let provider: Any
    private let content: Any

    public init<Provider>(kind: String, intent: Intent.Type = Intent.self, provider: Provider,
                          @ViewBuilder content: @escaping (Provider.Entry) -> Content)
        where Intent == Provider.Intent, Provider: AppIntentTimelineProvider {
        self.kind = kind
        self.provider = provider
        self.content = content
    }

    public var body: EmptyWidgetConfiguration { EmptyWidgetConfiguration() }
}

extension WidgetConfiguration {
    nonisolated public func configurationDisplayName(_ displayNameKey: LocalizedStringKey) -> some WidgetConfiguration { self }

    nonisolated public func description(_ descriptionKey: LocalizedStringKey) -> some WidgetConfiguration { self }

    nonisolated public func supportedFamilies(_ families: [WidgetFamily]) -> some WidgetConfiguration { self }

    nonisolated public func enabled(_ enabled: Bool) -> some WidgetConfiguration { self }

    nonisolated public func enableContentMarginsForFirstParty(_ enabled: Bool) -> some WidgetConfiguration { self }
}

extension ContainerBackgroundPlacement {
    public static var widget: ContainerBackgroundPlacement { ContainerBackgroundPlacement(name: "widget") }
}
