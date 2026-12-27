import Foundation

extension String {
    /// Values for the `\(placeholder:)` interpolations of a localization value.
    @available(macOS 13, iOS 16, tvOS 16, watchOS 9, *)
    public struct LocalizationOptions : @unchecked Sendable {
        public var replacements: [any CVarArg]?
        // Kept but not applied: the lookup still uses the bundle's preferred localization.
        public var _localization: String?

        public init() {}
    }

}
