import Foundation
import ImagePlayground

// Prints numbers, booleans and whether something equals our own guess. Never a text that comes from the system.
typealias E = ImageCreator.Error
typealias P = ImagePlaygroundPersonalizationPolicy
let order: [E] = [.notSupported, .unavailable, .creationCancelled, .faceInImageTooSmall, .unsupportedLanguage,
    .unsupportedInputImage, .backgroundCreationForbidden, .creationFailed, .conceptsRequirePersonIdentity]
print("cases", E.allCases.count, "order", E.allCases.map { order.firstIndex(of: $0) ?? -1 })
print("codes", order.map(\.errorCode), "bridged codes", order.map { ($0 as NSError).code })
let n = ["ImagePlayground.ImageCreator.Error", "ImagePlaygroundErrorDomain", "ImageCreatorErrorDomain", "com.apple.ImagePlayground"]
print("domain guess", n.firstIndex(of: E.errorDomain) ?? -1, "length", E.errorDomain.count)
print("description nil", order.map { $0.errorDescription == nil })
print("reason nil", order.map { $0.failureReason == nil }, "suggestion nil", order.map { $0.recoverySuggestion == nil })
print("user info", order.map(\.errorUserInfo.count))
let all: [P] = [.automatic, .enabled, .disabled]
print("raw is Int", P.RawValue.self == Int.self, "is String", P.RawValue.self == String.self)
print("raw numbers", all.map { ($0.rawValue as Any) as? Int ?? -1 })
print("raw equals the case name", zip(all, ["automatic", "enabled", "disabled"]).map { (($0.rawValue as Any) as? String) == $1 })
