// Asks the runtime about types whose names we already hold. Prints our names, yes/no and sizes only.
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif

protocol CtlClassBound: AnyObject {}
protocol CtlOpaque {}
struct CtlBox<T> {}
struct CtlEqBox<T: Equatable> {}
struct Plain {}
struct Eq: Equatable {}
struct Ha: Hashable {}
struct Co: Codable {}
final class Cls {}

func sizeOf<T>(_ t: T.Type) -> String { "\(MemoryLayout<T>.size) align=\(MemoryLayout<T>.alignment)" }
func layout(_ name: String) -> String {
    guard let t = _typeByName(name) else { return "nil" }
    return _openExistential(t, do: sizeOf)
}
func found(_ name: String) -> String { _typeByName(name) == nil ? "nil" : "ok" }
let args: [(String, Any.Type)] = [("plain", Plain.self), ("equatable", Eq.self), ("hashable", Ha.self), ("codable", Co.self), ("class", Cls.self)]
func mangled(_ t: Any.Type) -> String { _mangledTypeName(t)! }
func bound(_ base: String, _ nested: Bool, _ list: [String]) -> String {
    let resolved = _typeByName(base + "y" + (nested ? "_" : "") + list.joined() + "G")
    return resolved == nil ? "nil" : "ok"
}

setvbuf(stdout, nil, _IONBF, 0)
// Controls: without these exact answers the run is void.
let me = String(reflecting: Plain.self).split(separator: ".").first!
let own = "\(me.utf8.count)\(me)"
print("SY control class-bound", layout(own + "13CtlClassBound_p"))
print("SY control opaque", layout(own + "9CtlOpaque_p"))
var box = mangled(CtlBox<Int>.self), eqbox = mangled(CtlEqBox<Int>.self)
box.removeLast(3); eqbox.removeLast(3)
print("SY control box plain", bound(box, false, [mangled(Plain.self)]))
print("SY control eqbox plain", bound(eqbox, false, [mangled(Plain.self)]))
print("SY control eqbox equatable", bound(eqbox, false, [mangled(Eq.self)]))

#if canImport(Darwin)
for f in ["JetEngine", "JetUI"] {
    print("SY dlopen", f, dlopen("/System/Library/PrivateFrameworks/\(f).framework/\(f)", RTLD_NOW) == nil ? "failed" : "ok")
}
#endif
let protocols: [(String, String)] = [
    ("JetEngine.ActionImplementation", "9JetEngine20ActionImplementation_p"),
    ("JetEngine.ActionModel", "9JetEngine11ActionModel_p"),
    ("JetEngine.AnyPreferenceKey", "9JetEngine16AnyPreferenceKey_p"),
    ("JetEngine.AnyStateful", "9JetEngine11AnyStateful_p"),
    ("JetEngine.ComponentModel", "9JetEngine14ComponentModel_p"),
    ("JetEngine.EventEmitter", "9JetEngine12EventEmitter_p"),
    ("JetEngine.ImpressionsTracker", "9JetEngine18ImpressionsTracker_p"),
    ("JetEngine.Injectable", "9JetEngine10Injectable_p"),
    ("JetEngine.Logger", "9JetEngine6Logger_p"),
    ("JetEngine.MetricsEventLinter", "9JetEngine18MetricsEventLinter_p"),
    ("JetEngine.MetricsEventRecorder", "9JetEngine20MetricsEventRecorder_p"),
    ("JetEngine.MetricsFieldsBuilder", "9JetEngine20MetricsFieldsBuilder_p"),
    ("JetEngine.MetricsFieldsProvider", "9JetEngine21MetricsFieldsProvider_p"),
    ("JetEngine.PageModel", "9JetEngine9PageModel_p"),
    ("JetEngine.Preferences", "9JetEngine11Preferences_p"),
    ("JetEngine.StateStore", "9JetEngine10StateStore_p"),
    ("JetEngine.Stateful", "9JetEngine8Stateful_p"),
    ("JetEngine.TaskScheduler", "9JetEngine13TaskScheduler_p"),
    ("JetEngine.ViewModel", "9JetEngine9ViewModel_p"),
    ("JetUI.AnyDimension", "5JetUI12AnyDimension_p"),
    ("JetUI.CustomLayout", "5JetUI12CustomLayout_p"),
    ("JetUI.CustomTextStyle", "5JetUI15CustomTextStyle_p"),
    ("JetUI.DiffableDataPresenter", "5JetUI21DiffableDataPresenter_p"),
    ("JetUI.EstimatedMeasurable", "5JetUI19EstimatedMeasurable_p"),
    ("JetUI.JetTraitEnvironment", "5JetUI19JetTraitEnvironment_p"),
    ("JetUI.Layout", "5JetUI6Layout_p"),
    ("JetUI.LayoutTextView", "5JetUI14LayoutTextView_p"),
    ("JetUI.LayoutView", "5JetUI10LayoutView_p"),
    ("JetUI.Measurable", "5JetUI10Measurable_p"),
    ("JetUI.MetricsConfigurable", "5JetUI19MetricsConfigurable_p"),
    ("JetUI.Placeable", "5JetUI9Placeable_p"),
    ("JetUI.PlacementSequence", "5JetUI17PlacementSequence_p"),
    ("JetUI.PrimitiveLayout", "5JetUI15PrimitiveLayout_p"),
    ("JetUI.Recycler", "5JetUI8Recycler_p")
]
for (n, m) in protocols { print("SY protocol", n, layout(m)) }
let nominals: [(String, String)] = [
    ("JetEngine.Account", "9JetEngine7AccountV"),
    ("JetEngine.ActionDispatcher", "9JetEngine16ActionDispatcherV"),
    ("JetEngine.ActionDispatcher.MetricsBehavior", "9JetEngine16ActionDispatcherV15MetricsBehaviorO"),
    ("JetEngine.ActionMetrics", "9JetEngine13ActionMetricsV"),
    ("JetEngine.ActionOutcome", "9JetEngine13ActionOutcomeO"),
    ("JetEngine.AsyncEvent", "9JetEngine10AsyncEventC"),
    ("JetEngine.AutomationSemantics", "9JetEngine19AutomationSemanticsV"),
    ("JetEngine.Bag", "9JetEngine3BagV"),
    ("JetEngine.Bag.Profile", "9JetEngine3BagV7ProfileV"),
    ("JetEngine.BaseObjectGraph", "9JetEngine15BaseObjectGraphC"),
    ("JetEngine.BasicImpressionsTracker", "9JetEngine23BasicImpressionsTrackerC"),
    ("JetEngine.CompoundLogger", "9JetEngine14CompoundLoggerV"),
    ("JetEngine.Dependency", "9JetEngine10DependencyV"),
    ("JetEngine.DiffableLens", "9JetEngine12DiffableLensV"),
    ("JetEngine.EventSubscription", "9JetEngine17EventSubscriptionV"),
    ("JetEngine.FlowActionOptions", "9JetEngine17FlowActionOptionsV"),
    ("JetEngine.FlowActionPresentation", "9JetEngine22FlowActionPresentationV"),
    ("JetEngine.ImpressionMetrics", "9JetEngine17ImpressionMetricsV"),
    ("JetEngine.ImpressionMetrics.ID", "9JetEngine17ImpressionMetricsV2IDV"),
    ("JetEngine.InMemoryMetricsEventRecorder", "9JetEngine28InMemoryMetricsEventRecorderC"),
    ("JetEngine.JSONObject", "9JetEngine10JSONObjectV"),
    ("JetEngine.LintedMetricsEvent", "9JetEngine18LintedMetricsEventV"),
    ("JetEngine.LocalPreferences", "9JetEngine16LocalPreferencesC"),
    ("JetEngine.LogMessage", "9JetEngine10LogMessageV"),
    ("JetEngine.LogMessage.StringInterpolation", "9JetEngine10LogMessageV19StringInterpolationV"),
    ("JetEngine.MetricsData", "9JetEngine11MetricsDataV"),
    ("JetEngine.MetricsFieldExclusionRequest", "9JetEngine28MetricsFieldExclusionRequestV"),
    ("JetEngine.MetricsFieldInclusionRequest", "9JetEngine28MetricsFieldInclusionRequestV"),
    ("JetEngine.MetricsFieldsAggregator", "9JetEngine23MetricsFieldsAggregatorV"),
    ("JetEngine.MetricsFieldsContext", "9JetEngine20MetricsFieldsContextV"),
    ("JetEngine.MetricsFieldsContext.Property", "9JetEngine20MetricsFieldsContextV8PropertyV"),
    ("JetEngine.MetricsLogger", "9JetEngine13MetricsLoggerC"),
    ("JetEngine.MetricsLogger.Configuration", "9JetEngine13MetricsLoggerC13ConfigurationV"),
    ("JetEngine.MetricsPipeline", "9JetEngine15MetricsPipelineV"),
    ("JetEngine.NilState", "9JetEngine8NilStateV"),
    ("JetEngine.OSLogger", "9JetEngine8OSLoggerV"),
    ("JetEngine.OSLogger.Subsystem", "9JetEngine8OSLoggerV9SubsystemV"),
    ("JetEngine.OpaqueMetatype", "9JetEngine14OpaqueMetatypeV"),
    ("JetEngine.PageMetrics", "9JetEngine11PageMetricsV"),
    ("JetEngine.PageRenderEvent", "9JetEngine15PageRenderEventV"),
    ("JetEngine.PageRenderMetricsPresenter", "9JetEngine26PageRenderMetricsPresenterC"),
    ("JetEngine.PreferenceKey", "9JetEngine13PreferenceKeyV"),
    ("JetEngine.Promise", "9JetEngine7PromiseC"),
    ("JetEngine.ReadOnlyLens", "9JetEngine12ReadOnlyLensV"),
    ("JetEngine.ReplayLogger", "9JetEngine12ReplayLoggerC"),
    ("JetEngine.StateLens", "9JetEngine9StateLensV"),
    ("JetEngine.StatePath", "9JetEngine9StatePathV"),
    ("JetEngine.SyncEvent", "9JetEngine9SyncEventC"),
    ("JetEngine.TransientStateStore", "9JetEngine19TransientStateStoreC"),
    ("JetEngine.ViewWillDisappearReason", "9JetEngine23ViewWillDisappearReasonV"),
    ("JetEngine.WritableStateLens", "9JetEngine17WritableStateLensV"),
    ("JetUI.AppStore", "5JetUI8AppStoreO"),
    ("JetUI.AppStore.CenteredThreeLineTextLayout", "5JetUI8AppStoreO27CenteredThreeLineTextLayoutV"),
    ("JetUI.AspectRatio", "5JetUI11AspectRatioV"),
    ("JetUI.Baselines", "5JetUI9BaselinesV"),
    ("JetUI.Center", "5JetUI6CenterV"),
    ("JetUI.Center.Axis", "5JetUI6CenterV4AxisV"),
    ("JetUI.CollectionContent", "5JetUI17CollectionContentC"),
    ("JetUI.Constrain", "5JetUI9ConstrainV"),
    ("JetUI.DiffableDataStatePresenter", "5JetUI26DiffableDataStatePresenterC"),
    ("JetUI.Dimensions", "5JetUI10DimensionsV"),
    ("JetUI.DisjointStack", "5JetUI13DisjointStackV"),
    ("JetUI.DisjointStack.EdgePosition", "5JetUI13DisjointStackV12EdgePositionO"),
    ("JetUI.DisjointStack.Properties", "5JetUI13DisjointStackV10PropertiesV"),
    ("JetUI.DynamicTextAppearance", "5JetUI21DynamicTextAppearanceV"),
    ("JetUI.FlankedHorizontalLayout", "5JetUI23FlankedHorizontalLayoutV"),
    ("JetUI.FlankedHorizontalLayout.ViewAlignment", "5JetUI23FlankedHorizontalLayoutV13ViewAlignmentO"),
    ("JetUI.FontSource", "5JetUI10FontSourceO"),
    ("JetUI.FontUseCase", "5JetUI11FontUseCaseO"),
    ("JetUI.HorizontalStack", "5JetUI15HorizontalStackV"),
    ("JetUI.HorizontalStack.Alignment", "5JetUI15HorizontalStackV9AlignmentO"),
    ("JetUI.HorizontalStack.Properties", "5JetUI15HorizontalStackV10PropertiesV"),
    ("JetUI.JUContentSizeCategoryPreference", "5JetUI31JUContentSizeCategoryPreferenceC"),
    ("JetUI.JUContentUnavailableViewController", "5JetUI34JUContentUnavailableViewControllerC"),
    ("JetUI.JUContentUnavailableViewController.PresentationContext", "5JetUI34JUContentUnavailableViewControllerC19PresentationContextV"),
    ("JetUI.JULoadingViewController", "5JetUI23JULoadingViewControllerC"),
    ("JetUI.JULoadingViewController.PresentationContext", "5JetUI23JULoadingViewControllerC19PresentationContextV"),
    ("JetUI.JUTraitEnvironmentLayoutDirectionPreference", "5JetUI43JUTraitEnvironmentLayoutDirectionPreferenceC"),
    ("JetUI.JetFontDescriptorSymbolicTraits", "5JetUI31JetFontDescriptorSymbolicTraitsV"),
    ("JetUI.JetFontTextStyle", "5JetUI16JetFontTextStyleV"),
    ("JetUI.JetTraitsViewController", "5JetUI23JetTraitsViewControllerC"),
    ("JetUI.LabelPlaceholder", "5JetUI16LabelPlaceholderV"),
    ("JetUI.LabelPlaceholder.Options", "5JetUI16LabelPlaceholderV7OptionsV"),
    ("JetUI.LayoutRect", "5JetUI10LayoutRectV"),
    ("JetUI.LayoutViewPlaceholder", "5JetUI21LayoutViewPlaceholderC"),
    ("JetUI.LineHeightDimension", "5JetUI19LineHeightDimensionV"),
    ("JetUI.Margins", "5JetUI7MarginsV"),
    ("JetUI.MeasurementRange", "5JetUI16MeasurementRangeV"),
    ("JetUI.Pin", "5JetUI3PinV"),
    ("JetUI.Pin.Edge", "5JetUI3PinV4EdgeO"),
    ("JetUI.Placement", "5JetUI9PlacementV"),
    ("JetUI.Resize", "5JetUI6ResizeV"),
    ("JetUI.Resize.Rule", "5JetUI6ResizeV4RuleO"),
    ("JetUI.ReusePool", "5JetUI9ReusePoolV"),
    ("JetUI.Separator", "5JetUI9SeparatorV"),
    ("JetUI.Separator.Position", "5JetUI9SeparatorV8PositionO"),
    ("JetUI.StackMeasurable", "5JetUI15StackMeasurableV"),
    ("JetUI.StackMeasurable.Axis", "5JetUI15StackMeasurableV4AxisO"),
    ("JetUI.StaticDimension", "5JetUI15StaticDimensionV"),
    ("JetUI.StaticMeasurable", "5JetUI16StaticMeasurableV"),
    ("JetUI.TextAppearance", "5JetUI14TextAppearanceV"),
    ("JetUI.TextMeasurable", "5JetUI14TextMeasurableV"),
    ("JetUI.TraitEnvironmentPlaceholder", "5JetUI27TraitEnvironmentPlaceholderC"),
    ("JetUI.VerticalFlowLayout", "5JetUI18VerticalFlowLayoutV"),
    ("JetUI.VerticalFlowLayout.Child", "5JetUI18VerticalFlowLayoutV5ChildV"),
    ("JetUI.VerticalFlowLayout.ExclusionCondition", "5JetUI18VerticalFlowLayoutV18ExclusionConditionV"),
    ("JetUI.VerticalFlowLayout.HorizontalPlacement", "5JetUI18VerticalFlowLayoutV19HorizontalPlacementO"),
    ("JetUI.VerticalFlowLayout.VerticalPlacement", "5JetUI18VerticalFlowLayoutV17VerticalPlacementO"),
    ("JetUI.VerticalMarginsMeasurable", "5JetUI25VerticalMarginsMeasurableV"),
    ("JetUI.VerticalStack", "5JetUI13VerticalStackV"),
    ("JetUI.VerticalStack.Alignment", "5JetUI13VerticalStackV9AlignmentO"),
    ("JetUI.VerticalStack.Edge", "5JetUI13VerticalStackV4EdgeV"),
    ("JetUI.VerticalStack.Placements", "5JetUI13VerticalStackV10PlacementsV"),
    ("JetUI.VerticalStack.Properties", "5JetUI13VerticalStackV10PropertiesV"),
    ("JetUI.VerticalStackLayout", "5JetUI19VerticalStackLayoutV"),
    ("JetUI.VerticalStackLayout.Alignment", "5JetUI19VerticalStackLayoutV9AlignmentO"),
    ("JetUI.VerticalStackLayout.Child", "5JetUI19VerticalStackLayoutV5ChildV"),
    ("JetUI.VerticalStackLayout.Child.Alignment", "5JetUI19VerticalStackLayoutV5ChildV9AlignmentO"),
    ("JetUI.VerticalStackLayout.ExclusionCondition", "5JetUI19VerticalStackLayoutV18ExclusionConditionV"),
    ("JetUI.ViewRecycler", "5JetUI12ViewRecyclerV"),
    ("JetUI.ZeroDimension", "5JetUI13ZeroDimensionV")
]
for (n, m) in nominals { print("SY nongeneric", n, found(m)) }
let generics: [(String, String, Int, Bool)] = [
    ("JetEngine.ActionDispatcher", "9JetEngine16ActionDispatcherV", 1, false),
    ("JetEngine.AsyncEvent", "9JetEngine10AsyncEventC", 1, false),
    ("JetEngine.DiffableLens", "9JetEngine12DiffableLensV", 1, false),
    ("JetEngine.EventSubscription", "9JetEngine17EventSubscriptionV", 1, false),
    ("JetEngine.MetricsFieldsContext.Property", "9JetEngine20MetricsFieldsContextV8PropertyV", 1, true),
    ("JetEngine.PreferenceKey", "9JetEngine13PreferenceKeyV", 1, false),
    ("JetEngine.Promise", "9JetEngine7PromiseC", 1, false),
    ("JetEngine.ReadOnlyLens", "9JetEngine12ReadOnlyLensV", 1, false),
    ("JetEngine.StateLens", "9JetEngine9StateLensV", 1, false),
    ("JetEngine.StatePath", "9JetEngine9StatePathV", 1, false),
    ("JetEngine.SyncEvent", "9JetEngine9SyncEventC", 1, false),
    ("JetEngine.TransientStateStore", "9JetEngine19TransientStateStoreC", 1, false),
    ("JetEngine.WritableStateLens", "9JetEngine17WritableStateLensV", 1, false),
    ("JetUI.CollectionContent", "5JetUI17CollectionContentC", 2, false),
    ("JetUI.DiffableDataStatePresenter", "5JetUI26DiffableDataStatePresenterC", 1, false),
    ("JetUI.ReusePool", "5JetUI9ReusePoolV", 1, false),
    ("JetUI.ViewRecycler", "5JetUI12ViewRecyclerV", 1, false)
]
for (name, base, count, nested) in generics {
    for (label, a) in args {
        let list = [String](repeating: mangled(a), count: count)
        print("SY generic", name, count, label, bound(base, nested, list))
    }
}
print("SY generic ActionDispatcher graph", bound("9JetEngine16ActionDispatcherV", false, ["9JetEngine15BaseObjectGraphC"]))
print("SY size CGSize", layout("So6CGSizeV"))
print("SY size JUMeasurements", layout("So14JUMeasurementsV"))
print("SY done")
