"""What the names cannot say, and what exists outside AppStoreKit. Every entry is a choice; UNDECIDED.tsv records the guesses."""

# Swift spellings of imported C and Objective-C types.
C_NAMES = {
    "CGColorRef": "CGColor", "CGMutablePathRef": "CGMutablePath", "NSNotificationName": "NSNotification.Name",
    "NSAttributedStringKey": "NSAttributedString.Key", "NSObject": "NSObjectProtocol",
    "NSCollectionViewItemHighlightState": "NSCollectionViewItem.HighlightState",
    "NSImageSymbolConfiguration": "NSImage.SymbolConfiguration", "NSImageSymbolScale": "NSImage.SymbolScale",
    "NSVisualEffectMaterial": "NSVisualEffectView.Material", "NSVisualEffectBlendingMode": "NSVisualEffectView.BlendingMode",
}

# __C types that Foundation and CoreGraphics give.
C_FOUNDATION = set("""CGSize CGRect CGPoint CGColorRef CGMutablePathRef NSNumber NSError NSUserDefaults NSAttributedString
    NSAttributedStringKey NSObject NSNotificationName NSUserActivity NSEdgeInsets""".split())
# AppStoreKit's own Objective-C types: our header declares them.
C_OWN = set("ASKActionPresentationStyle ASKPagePresentationOptions ASKImageRenderIntent ASKFootnotePresentationStyle "
            "ASKLoadResourceOperation".split())
# Types of private frameworks: stand-in header for the compile.
C_PRIVATE = set("""AMSUIDynamicContentViewProtocol AMSFamilyMember AMSPromise AMSProcessInfo AMSURLSession AMSURLResult
    AMSMediaTokenServiceProtocol AMSFeatureFlag AMSDialogResult AMSDialogRequest AMSBagProtocol AMSAuthenticateResult
    AMSAuthenticateRequest ASDSubscriptionEntitlements LPImageType""".split())

SDK_MODULES = {"SwiftUI", "Combine", "AppKit"}

# cristim/darling feat/jetengine-swift d8a6a5b1a0 and feat/jetui-swift be512cc000: the types those sources declare.
JETENGINE_HAVE = set("""EventSubscription EventEmitter SyncEvent AsyncEvent LogMessage Logger OSLogger CompoundLogger
    ReplayLogger MetricsLogger Dependency BaseObjectGraph Injectable OpaqueMetatype AnyPreferenceKey PreferenceKey
    Preferences LocalPreferences TaskScheduler Promise AnyStateful Stateful NilState StatePath StateStore
    TransientStateStore StateLens WritableStateLens ReadOnlyLens DiffableLens""".split())
JETENGINE_NESTED = {("MetricsLogger", "Configuration")}
JETUI_HAVE = set("""JetTraitsViewController JUContentUnavailableViewController CustomTextStyle Dimensions AnyDimension
    ZeroDimension StaticDimension VerticalFlowLayout VerticalStackLayout FlankedHorizontalLayout JetFontTextStyle
    JetFontDescriptorSymbolicTraits FontUseCase FontSource LineHeightDimension Baselines LayoutRect MeasurementRange
    AspectRatio Measurable Placeable Layout LayoutView MetricsConfigurable EstimatedMeasurable Placement PlacementSequence
    PrimitiveLayout CustomLayout StaticMeasurable VerticalMarginsMeasurable Margins Center Pin Resize Constrain Recycler
    ReusePool ViewRecycler Separator VerticalStack HorizontalStack DisjointStack StackMeasurable LayoutTextView
    TextMeasurable TextAppearance DynamicTextAppearance LabelPlaceholder AppStore JetTraitEnvironment
    TraitEnvironmentPlaceholder JUContentSizeCategoryPreference JUTraitEnvironmentLayoutDirectionPreference
    LayoutViewPlaceholder""".split())

# Protocols that need ": AnyObject" and classes that need a superclass for the module to compile. Filled by compile errors.
CLASS_BOUND = {}
SUPERCLASS = {}
# Conformances that a use forces (a Set element, a generic argument) although no imported name shows them.
FORCED = {}


def opaque(path, member):
    """(protocol of an opaque result, concrete type the stopped body names)."""
    if member == "layout":
        return "JetUI.PrimitiveLayout", "NotWrittenLayout"
    return "SwiftUI.View", "Swift.Never"


# Requirements of protocols of other modules, as witnesses: (member name, declaration). %s is the conforming type.
EQUATABLE = [("==", "public static func == (p0: %s, p1: %s) -> Swift.Bool { notWritten(\"%s.==\") }")]
HASHABLE = EQUATABLE + [("hash", "public func hash(into p0: inout Swift.Hasher) { notWritten(\"%s.hash\") }")]
_SIZE = "p0: CGSize, in p1: any JetUI.JetTraitEnvironment"
WITNESSES = {
    ("Swift", "Equatable"): EQUATABLE,
    ("Swift", "Hashable"): HASHABLE,
    ("Swift", "RawRepresentable"): [
        ("rawValue", "public var rawValue: Swift.String { notWritten(\"%s.rawValue\") }"),
        ("init", "public init?(rawValue p0: Swift.String) { notWritten(\"%s.init(rawValue:)\") }")],
    ("Swift", "OptionSet"): [
        ("rawValue", "public var rawValue: Swift.Int { notWritten(\"%s.rawValue\") }"),
        ("init", "public init(rawValue p0: Swift.Int) { notWritten(\"%s.init(rawValue:)\") }")],
    ("SwiftUI", "View"): [("body", "public var body: some SwiftUI.View { return notWrittenValue(\"%s.body\") as Swift.Never }")],
    ("JetUI", "Measurable"): [("measurements", "public func measurements(fitting " + _SIZE + ") -> JUMeasurements { notWritten(\"%s.measurements\") }")],
    ("JetUI", "Placeable"): [
        ("measure", "public func measure(toFit p0: CGSize, with p1: JUTraitCollection) -> JUMeasurements { notWritten(\"%s.measure\") }"),
        ("place", "public func place(at p0: CGRect, with p1: JUTraitCollection) { notWritten(\"%s.place\") }")],
    ("JetUI", "Layout"): [("placeChildren", "public func placeChildren(relativeTo p0: CGRect, in p1: any JetUI.JetTraitEnvironment) -> JetUI.LayoutRect { notWritten(\"%s.placeChildren\") }")],
    ("JetUI", "CustomLayout"): [("layout", "public var layout: some JetUI.PrimitiveLayout { return notWrittenValue(\"%s.layout\") as NotWrittenLayout }")],
}
