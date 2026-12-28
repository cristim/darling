"""What the names cannot say, and what exists outside AppStoreKit. Every entry is a choice; UNDECIDED.tsv records the guesses."""

import glob, os, re

# Swift spellings of imported C and Objective-C types.
C_NAMES = {
    "CGColorRef": "CGColor", "CGMutablePathRef": "CGMutablePath", "NSNotificationName": "NSNotification.Name",
    "NSAttributedStringKey": "NSAttributedString.Key", "NSObject": "NSObjectProtocol",
    "NSCollectionViewItemHighlightState": "NSCollectionViewItem.HighlightState",
    "NSUserDefaults": "UserDefaults", "NSImageSymbolConfiguration": "NSImage.SymbolConfiguration", "NSImageSymbolScale": "NSImage.SymbolScale",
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
    AMSMediaTokenServiceProtocol AMSFeatureFlag AMSDialogResult AMSDialogRequest AMSAuthenticateResult
    AMSAuthenticateRequest ASDSubscriptionEntitlements LPImageType""".split())

SDK_MODULES = {"SwiftUI", "Combine", "AppKit"}

# The modules whose sources are in deps/ (commits in NOTES.md): their types are read from those sources.
DEPS = {"JetEngine": "je", "JetUI": "ju", "GameCenterUI": "gc", "AppState": "as"}
_DECL = re.compile(r"^([ \t]*)(?:@objc )?(?:(?:public|open) )(?:final )?(?:indirect )?(?:protocol|class|struct|enum|typealias) (\w+)")


def _declared(directory):
    found = set()
    for f in glob.glob(os.path.join(os.path.dirname(os.path.abspath(__file__)), "deps", directory, "*.swift")):
        outer = None
        for line in open(f):
            m = _DECL.match(line)
            if m and not m[1]:
                outer = m[2]
                found.add((outer,))
            elif m and outer and len(m[1].expandtabs(4)) == 4:
                found.add((outer, m[2]))
            elif line.startswith(("extension ", "}")):
                e = re.match(r"extension (\w+)", line)
                outer = e[1] if e else None
    assert found, directory
    return found


DECLARED = {mod: _declared(d) for mod, d in DEPS.items()}
JETENGINE_HAVE = {p[0] for p in DECLARED["JetEngine"] if len(p) == 1}
JETENGINE_NESTED = {p for p in DECLARED["JetEngine"] if len(p) == 2}
JETUI_HAVE = {p[0] for p in DECLARED["JetUI"] if len(p) == 1}

# Classes whose Objective-C metaclass is imported have an Objective-C ancestor; which one is not in the names.
CLASS_BOUND = {}
SUPERCLASS = {("AppStoreKit", n): s for n, s in (
    ("BaseView", "NSView"), ("ButtonView", "NSView"), ("ClickableView", "NSView"), ("BackgroundView", "NSView"),
    ("ImageButtonView", "NSView"), ("BaseCollectionViewCell", "NSView"), ("ShelfContextMenu", "NSObject"))}
# Generic parameter names of types of other modules, for extensions of them.
FOREIGN_PARAMS = {("JetEngine", "StatePath"): ["Component"], ("Swift", "Array"): ["Element"],
                  ("JetEngine", "ActionDispatcher"): ["Graph"]}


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
        ("init(rawValue)", "public init?(rawValue p0: Swift.String) { notWritten(\"%s.init(rawValue:)\") }")],
    ("Swift", "OptionSet"): [
        ("rawValue", "public var rawValue: Swift.Int { notWritten(\"%s.rawValue\") }"),
        ("init(rawValue)", "public init(rawValue p0: Swift.Int) { notWritten(\"%s.init(rawValue:)\") }"),
    ],
    ("JetEngine", "PageModel"): [("pageMetrics", "public var pageMetrics: JetEngine.PageMetrics { notWritten(\"%s.pageMetrics\") }")],
    ("JetEngine", "ViewModel"): [("impressionMetrics", "public var impressionMetrics: JetEngine.ImpressionMetrics? { notWritten(\"%s.impressionMetrics\") }")],
    ("JetEngine", "Stateful"): [("init()", "public init() { notWritten(\"%s.init()\") }")],
    ("JetEngine", "MetricsEventRecorder"): [("record", "public func record(_ p0: JetEngine.LintedMetricsEvent, topic p1: Swift.String?) { notWritten(\"%s.record\") }")],
    ("JetEngine", "Logger"): [("write", "public func write(_ p0: JetEngine.LogMessage, level p1: Swift.String) { notWritten(\"%s.write\") }")],
    ("JetEngine", "TaskScheduler"): [("schedule", "public func schedule(_ p0: @escaping () -> Void) { notWritten(\"%s.schedule\") }")],
    ("JetEngine", "AnyPreferenceKey"): [("lookupName", "public var lookupName: Swift.String { notWritten(\"%s.lookupName\") }")],
    ("JetEngine", "Preferences"): [
        ("removeValue", "public func removeValue(forKey p0: any JetEngine.AnyPreferenceKey) { notWritten(\"%s.removeValue\") }"),
        ("object", "public func object(forKey p0: Swift.String) -> Any? { notWritten(\"%s.object\") }"),
        ("set", "public func set(_ p0: Any?, forKey p1: Swift.String) { notWritten(\"%s.set\") }")],
    ("SwiftUI", "View"): [("body", "public var body: some SwiftUI.View { return notWrittenValue(\"%s.body\") as Swift.Never }")],
    ("JetUI", "Measurable"): [("measurements", "public func measurements(fitting " + _SIZE + ") -> JUMeasurements { notWritten(\"%s.measurements\") }")],
    ("JetUI", "Placeable"): [
        ("measure", "public func measure(toFit p0: CGSize, with p1: JUTraitCollection) -> JUMeasurements { notWritten(\"%s.measure\") }"),
        ("place", "public func place(at p0: CGRect, with p1: JUTraitCollection) { notWritten(\"%s.place\") }")],
    ("JetUI", "Layout"): [("placeChildren", "public func placeChildren(relativeTo p0: CGRect, in p1: any JetUI.JetTraitEnvironment) -> JetUI.LayoutRect { notWritten(\"%s.placeChildren\") }")],
    ("JetUI", "CustomLayout"): [("layout", "public var layout: some JetUI.PrimitiveLayout { return notWrittenValue(\"%s.layout\") as NotWrittenLayout }")],
}
