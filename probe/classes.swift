// Which of these classes are subclasses of NSObject, and whether EndpointType is an Objective-C protocol.
import Foundation
_ = dlopen("/System/Library/PrivateFrameworks/AppAnalytics.framework/AppAnalytics", RTLD_NOW)
for n in ["AccessTracker", "AppSessionManager", "BridgedTracker", "Client", "Endpoint", "FlushManager", "LoggingEventProcessor", "SessionManager", "Tracker", "TrackingConsent", "UploadBatchEventConfig", "CrashDetector", "FlushProcessor", "JSON", "LazyEventProcessor", "UploadBatchEventProcessor", "URLSessionUploadClientFactory", "SessionObserver", "ProcessorManager", "AccessSessionManager", "Group"] {
	let t = _typeByName("12AppAnalytics\(n.utf8.count)\(n)C"); print(n, t is NSObject.Type)
}
print("EndpointType", NSProtocolFromString("AAEndpointType") != nil)
for n in ["FlushProcessor", "LazyEventProcessor", "URLSessionUploadClientFactory", "Client", "Endpoint", "JSON"] { if let c = _typeByName("12AppAnalytics\(n.utf8.count)\(n)C") as? AnyClass { print("size", n, class_getInstanceSize(c)) } }
_ = dlopen("./libown.dylib", RTLD_NOW)
