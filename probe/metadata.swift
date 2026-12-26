// Which JSON does RecordingMetadata decode? Asks the public JSONDecoder and reads its public errors.
import Foundation
import TelephonyUtilities

func show(_ m: RecordingMetadata) -> String {
    "local=\(m.localHandle.debugDescription) remote=\(m.remoteHandle.debugDescription) start=\(m.startTimeStamp.timeIntervalSinceReferenceDate)"
}
func attempt(_ object: [String: Any], _ label: String) -> Error? {
    let data = try! JSONSerialization.data(withJSONObject: object, options: .sortedKeys)
    do {
        print("\(label): ok", show(try JSONDecoder().decode(RecordingMetadata.self, from: data)))
        return nil
    } catch { print("\(label): \(error)"); return error }
}

// Adds each key and type that the decoder asks for, until it is satisfied.
var object: [String: Any] = [:]
for step in 0..<40 {
    guard let error = attempt(object, "step \(step)") as? DecodingError else { break }
    switch error {
    case .keyNotFound(let key, let context):
        guard context.codingPath.isEmpty else { print("nested key"); exit(0) }
        object[key.stringValue] = "text-\(key.stringValue)"
    case .typeMismatch(let type, let context):
        guard context.codingPath.count == 1 else { print("nested type"); exit(0) }
        let name = context.codingPath[0].stringValue
        print("  \(name) wants \(type)")
        if type == Bool.self { object[name] = true }
        else if type is any BinaryInteger.Type { object[name] = 7 }
        else if type is any BinaryFloatingPoint.Type || type == Date.self { object[name] = 1234.5 }
        else if "\(type)".hasPrefix("Array") { object[name] = [Any]() }
        else { object[name] = [String: Any]() }
    default:
        print("  stopped"); exit(0)
    }
}
// Every key: absent, and null.
for key in object.keys.sorted() {
    var copy = object
    copy[key] = nil; _ = attempt(copy, "without \(key)")
    copy[key] = NSNull(); _ = attempt(copy, "null \(key)")
}
var extra = object; extra["unknown"] = 1
_ = attempt(extra, "unknown key")
extra = object
for (k, v) in object where v is String { extra[k] = "" }
_ = attempt(extra, "empty strings")
