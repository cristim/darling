// Asks the runtime, by name, for value types that the names Podcasts' main executable imports spell.
// Prints only the name asked for and size, stride and alignment.
import Darwin

struct Control { var a: Int64; var b: UInt8 }

func layoutOf<T>(_ t: T.Type) -> String {
    "size=\(MemoryLayout<T>.size) stride=\(MemoryLayout<T>.stride) align=\(MemoryLayout<T>.alignment)"
}
func layout(_ name: String) -> String {
    guard let t = _typeByName(name) else { return "nil" }
    return _openExistential(t, do: layoutOf)
}

setvbuf(stdout, nil, _IONBF, 0)
// Controls: without 9/16/8 and 16/16/8 the run is void.
let me = String(reflecting: Control.self).split(separator: ".").first!
print("SY control own", layout("\(me.utf8.count)\(me)7ControlV"))
print("SY control Swift.String", layout("SS"))

for f in ["PodcastsUI", "PodcastsFoundation"] {
    print("SY dlopen", f, dlopen("/System/iOSSupport/System/Library/PrivateFrameworks/\(f).framework/\(f)", RTLD_NOW) == nil ? "failed" : "ok")
}
let types = [
    "10PodcastsUI14ShelfIDBuilderV",
    "10PodcastsUI22PageRenderContentTypesV",
    "10PodcastsUI18InteractionContextV4ViewO",
    "10PodcastsUI18InteractionContextV15EpisodeCellTypeO",
    "10PodcastsUI20SearchResultsGroupIDV",
    "10PodcastsUI24MetricsDataConfigurationV",
    "10PodcastsUI8LazyDateV",
    "10PodcastsUI28DownloadPickerLoadingOverlayV",
    "10PodcastsUI27GlobalSettingsDeepLinkStateC11DestinationO",
    "18PodcastsFoundation13ArtworkFormatO",
    "18PodcastsFoundation14ArtworkRequestV11DestinationO",
    "18PodcastsFoundation14ArtworkRequestV6EffectO",
    "18PodcastsFoundation22RestrictionsControllerC20ExplicitContentStateO",
    "18PodcastsFoundation24EpisodeUnavailableReasonO",
    "18PodcastsFoundation20MetricsActionContextV",
    "18PodcastsFoundation19MetricsActionResultV",
    "18PodcastsFoundation18MetricsContentKindV",
    "18PodcastsFoundation13MetricsIDTypeV",
    "18PodcastsFoundation15MetricsTargetIDV",
    "18PodcastsFoundation17MetricsTargetTypeV",
    "18PodcastsFoundation17MetricsActionTypeV",
    "18PodcastsFoundation8CropCodeO",
    "18PodcastsFoundation11CacheDomainVyAA14ArtworkRequestVG",
]
for name in types { print("SY type", name, layout(name)) }
print("SY done", types.count)
