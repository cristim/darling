// Asks the Swift runtime about types by our own guess of their names: exists or not, size, class or not.
import Foundation
setvbuf(stdout, nil, _IONBF, 0)
print("loaded", dlopen("/System/Library/PrivateFrameworks/AppAnalytics.framework/AppAnalytics", RTLD_NOW) != nil)
struct Plain {}
struct Coded: Codable {}
func name(_ n: String) -> String { "\(n.utf8.count)\(n)" }
func size(_ t: Any.Type) -> String { func f<T>(_: T.Type) -> String { "\(MemoryLayout<T>.size)" }; return _openExistential(t, do: f) }
func ask(_ what: String, _ mangled: String) { let t = _typeByName(mangled); print(what, t == nil ? "no" : "yes size \(size(t!)) class \(t! is AnyClass)") }
let plain = _mangledTypeName(Plain.self)!, coded = _mangledTypeName(Coded.self)!, m = "12AppAnalytics"
for (n, k) in [("ProcessEvent", "V"), ("SessionData", "V"), ("EventProperty", "O"), ("EventSubmitResult", "O")] {
	ask(n + "<Plain>", m + name(n) + k + "y" + plain + "G"); ask(n + "<Coded>", m + name(n) + k + "y" + coded + "G")
}
for n in ["EndpointType", "UploadClientFactory", "CrashDetectorType", "UserIDStorageType", "UserStartDateStorageType", "StorefrontProviderType", "MigrationUserIDStorageType", "TimestampConfigurationProviderType", "PrivacyValidationProviderType", "EventProcessorType", "ProcessEventType", "DataEventType", "EventType", "DataEventFormatter"] {
	ask("any " + n, m + name(n) + "_p")
}
for n in ["ContentType", "Session", "Group", "SessionGroup", "SessionChange", "Batch", "DataEventFormatter", "TimestampGranularity", "TimeDurationGranularity", "TimestampJitter", "PrivacyValidation", "LoggingEventProcessorFormat", "DataEventTrait", "FlushEvents", "SyncRequirements", "FlushProcessor", "Client", "Endpoint", "JSON", "SessionObserver", "ProcessorManager", "AccessSessionManager", "EventProcessorType"] {
	for k in ["V", "O", "C"] where _typeByName(m + name(n) + k) != nil { ask(n + " " + k, m + name(n) + k) }
}
for s in ["7SessionV4KindO", "7SessionC4KindO", "14SessionManagerC7OptionsV", "10BatchEventV5EventV", "10BatchEventV8MetadataV", "10BatchEventV15PrivateMetadataV"] { ask(s, m + s) }
