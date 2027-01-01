// Asks the runtime for existential types of protocols whose descriptors the App Store's main executable imports.
// Prints the mangled name we asked for and the size: 8 an Objective-C protocol, 16 class-bound, 40 not class-bound.
#if canImport(Darwin)
import Darwin
#else
import Glibc
#endif
#if canImport(Combine)
import Combine
#endif

public protocol CtlClassBound: AnyObject {}
public protocol CtlOpaque {}
struct Plain {}

func sizeOf<T>(_ t: T.Type) -> String { "\(MemoryLayout<T>.size)" }
func layout(_ name: String) -> String {
    guard let t = _typeByName(name + "_p") else { return "nil" }
    return _openExistential(t, do: sizeOf)
}

setvbuf(stdout, nil, _IONBF, 0)
// Controls: without exactly 16, 40, 16 (Actor), 16 (ObservableObject), 40 the run is void.
let me = String(reflecting: Plain.self).split(separator: ".").first!
let own = "\(me.utf8.count)\(me)"
print("SY control own class-bound", layout(own + "13CtlClassBound"))
print("SY control own plain", layout(own + "9CtlOpaque"))
print("SY control public class-bound Swift.Actor", layout("ScA"))
#if canImport(Combine)
print("SY dlopen Combine", dlopen("/System/Library/Frameworks/Combine.framework/Combine", RTLD_NOW) == nil ? "failed" : "ok")
print("SY control public class-bound Combine.ObservableObject", layout("7Combine16ObservableObject"))
#endif
print("SY control public plain Swift.CustomStringConvertible", layout("s23CustomStringConvertible"))

#if canImport(Darwin)
for f in ["AppStoreKit", "JetEngine"] {
    print("SY dlopen", f, dlopen("/System/Library/PrivateFrameworks/\(f).framework/\(f)", RTLD_NOW) == nil ? "failed" : "ok")
}
#endif
let protocols = [
    "11AppStoreKit0A12StateMachine",
    "11AppStoreKit0A15StateController",
    "11AppStoreKit0A21AdoptionPresenterView",
    "11AppStoreKit0A22StateControllerFactory",
    "11AppStoreKit0B31ViewControllerLifecycleObserver",
    "11AppStoreKit0aB19InstallStateMonitor",
    "11AppStoreKit12PlayableView",
    "11AppStoreKit13PaginatedPage",
    "11AppStoreKit14AvatarShowcase",
    "11AppStoreKit14ClickableModel",
    "11AppStoreKit14Interpolatable",
    "11AppStoreKit14NetworkInquiry",
    "11AppStoreKit14ScrollObserver",
    "11AppStoreKit14ShelfBasedPage",
    "11AppStoreKit14ShelfPresenter",
    "11AppStoreKit15PageGridCaching",
    "11AppStoreKit15RefreshablePage",
    "11AppStoreKit16ConfigurableCell",
    "11AppStoreKit16PageGridProvider",
    "11AppStoreKit16SidePackablePage",
    "11AppStoreKit17ImageViewProtocol",
    "11AppStoreKit17VideoViewDelegate",
    "11AppStoreKit17VideoViewProtocol",
    "11AppStoreKit18LayoutMarginsAware",
    "11AppStoreKit18NetworkObservation",
    "11AppStoreKit18PaginatedPresenter",
    "11AppStoreKit18ShelfComponentView",
    "11AppStoreKit18ShelfPresenterView",
    "11AppStoreKit18VideoViewContainer",
    "11AppStoreKit18VideoViewProviding",
    "11AppStoreKit19ActionPresenterView",
    "11AppStoreKit19ArtworkFetchingView",
    "11AppStoreKit19ContextMenuProvider",
    "11AppStoreKit19PerformanceTestable",
    "11AppStoreKit19VideoPlayerDelegate",
    "11AppStoreKit20ArtworkModelProtocol",
    "11AppStoreKit20ChartOrCategoryBrick",
    "11AppStoreKit20ConfigurableTextView",
    "11AppStoreKit20ExactHeightProviding",
    "11AppStoreKit20MetricsPagePresenter",
    "11AppStoreKit20ProductPresenterView",
    "11AppStoreKit20RestrictionsProtocol",
    "11AppStoreKit20UpdatesPresenterView",
    "11AppStoreKit20UpsellGridDisplaying",
    "11AppStoreKit21AnyVideoViewProviding",
    "11AppStoreKit21ArcadeTitleDisplaying",
    "11AppStoreKit21PerformanceTestRunner",
    "11AppStoreKit22AnyArtworkFetchingView",
    "11AppStoreKit22CellWithManagedArtwork",
    "11AppStoreKit22PaginatedPresenterView",
    "11AppStoreKit22UpdatablePresenterView",
    "11AppStoreKit23ArcadePagePresenterView",
    "11AppStoreKit23CollectionPresenterView",
    "11AppStoreKit23ComponentModelContainer",
    "11AppStoreKit23ConfigurableOfferButton",
    "11AppStoreKit23OfferLabelPresenterView",
    "11AppStoreKit23PurchaseHistoryProtocol",
    "11AppStoreKit23RefreshingPresenterView",
    "11AppStoreKit23ReloadablePresenterView",
    "11AppStoreKit23SelectablePagePresenter",
    "11AppStoreKit23UpsellGridPresenterView",
    "11AppStoreKit24AccountChannelsProviding",
    "11AppStoreKit24AccountPagePresenterView",
    "11AppStoreKit24ArticlePagePresenterView",
    "11AppStoreKit24AvatarShowcaseDisplaying",
    "11AppStoreKit24EstimatedHeightProviding",
    "11AppStoreKit24GenericPagePresenterView",
    "11AppStoreKit24LoadingPagePresenterView",
    "11AppStoreKit24OfferButtonConfiguration",
    "11AppStoreKit24OfferButtonPresenterView",
    "11AppStoreKit24SearchHintsPresenterView",
    "11AppStoreKit25ComponentModelContainment",
    "11AppStoreKit25ItemSupplementaryProvider",
    "11AppStoreKit25ManagedVideoViewProviding",
    "11AppStoreKit26CollectionElementsObserver",
    "11AppStoreKit26ComponentContainerDelegate",
    "11AppStoreKit26ShelfLayoutSpacingProvider",
    "11AppStoreKit26ShelfSupplementaryProvider",
    "11AppStoreKit26TopChartsPagePresenterView",
    "11AppStoreKit26TransparencyLinkDisplaying",
    "11AppStoreKit27AnyAvatarShowcaseDisplaying",
    "11AppStoreKit27GlobalSupplementaryProvider",
    "11AppStoreKit27ManagedArtworkModelProtocol",
    "11AppStoreKit27SearchGhostHintDataProvider",
    "11AppStoreKit28ArcadeSubscribePresenterView",
    "11AppStoreKit28SearchAdRotationDataProvider",
    "11AppStoreKit28SelectableShelfComponentView",
    "11AppStoreKit28TopChartSegmentPresenterView",
    "11AppStoreKit29ArcadeOfferLabelPresenterView",
    "11AppStoreKit29PurchasesContentPresenterView",
    "11AppStoreKit29TrendingSearchesPresenterView",
    "11AppStoreKit30ArcadeWelcomePagePresenterView",
    "11AppStoreKit30ChartOrCategoryBrickFontStyles",
    "11AppStoreKit30PageTitleEffectUpdateProviding",
    "11AppStoreKit30TransparencyLinkLayoutDelegate",
    "11AppStoreKit31DynamicViewControllerDisplaying",
    "11AppStoreKit31NestedModelImpressionsRecording",
    "11AppStoreKit33HeightProvidingShelfComponentView",
    "11AppStoreKit33PersonalizationDataSourceProtocol",
    "11AppStoreKit33ShelfComponentTypeMappingProvider",
    "11AppStoreKit34ShelfBasedCollectionViewController",
    "11AppStoreKit36AnyReusableSupplementaryRegistration",
    "11AppStoreKit36ArtworkPrefetchingShelfComponentView",
    "11AppStoreKit36SeparatorProvidingShelfComponentView",
    "11AppStoreKit37AccountChannelsProviderUpdateObserver",
    "11AppStoreKit37DelegatingShelfComponentContainerView",
    "11AppStoreKit42CollectionViewVisibleItemsObserverProvider",
    "11AppStoreKit49SegmentedSearchResultsPresenterTransitionObserver",
    "11AppStoreKit8Copyable",
    "11AppStoreKit9TimedPage",
    "9JetEngine18ImpressionsTracker"
]
for name in protocols { print("SY protocol", name, layout(name)) }
print("SY done", protocols.count)
