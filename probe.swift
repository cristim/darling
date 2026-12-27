import Foundation
import CoreData

func ix(_ l: String, _ r: [Range<Int>]) {
    if let s = IndexSet(integersIn: RangeSet(r)) { print("ix", l, "count", s.count, "ranges", s.rangeView.count) }
    else { print("ix", l, "nil") }
}
ix("empty", []); ix("two", [2..<5, 8..<9]); ix("neg", [-3..<2]); ix("negonly", [-9 ..< -3]); ix("mixed", [-3 ..< -1, 4..<6])
ix("max", [0..<Int.max]); ix("top", [Int.max - 2..<Int.max])
print("spot", NSCoreDataCoreSpotlightDelegate.indexDidUpdateNotification.rawValue)

let dir = URL(fileURLWithPath: NSTemporaryDirectory()).appendingPathComponent("loc\(getpid()).bundle")
for (lang, v) in [("en", "en-value"), ("fr", "fr-value"), ("de", "de-value")] {
    let d = dir.appendingPathComponent("\(lang).lproj")
    try! FileManager.default.createDirectory(at: d, withIntermediateDirectories: true)
    try! "\"key\" = \"\(v)\";\n".write(to: d.appendingPathComponent("Localizable.strings"), atomically: true, encoding: .utf8)
}
let b = Bundle(url: dir)!
var o = String.LocalizationOptions()
for l in [nil, "fr", "de", "fr-CA", "xx", ""] as [String?] {
    o._localization = l
    print("loc", l ?? "nil", "->", String(localized: "key", options: o, bundle: b), "res",
          String(localized: LocalizedStringResource("key", bundle: .atURL(dir)), options: o), "missing", String(localized: "absent", options: o, bundle: b))
}

for id in ["en_US", "en_GB", "fr_FR"] {
    for m in [0.0, 5, 90, 150, 1000, 1500, 1700, 20000, 123456] {
        print("road", id, m, Measurement(value: m, unit: UnitLength.meters).formatted(.measurement(width: .abbreviated, usage: .road).locale(Locale(identifier: id))))
    }
    for (v, u) in [(1.0, UnitEnergy.kilocalories), (523.4, .kilocalories), (10000, .joules), (1000, .kilojoules), (0.5, .kilowattHours)] {
        print("workout", id, v, u.symbol, Measurement(value: v, unit: u).formatted(.measurement(width: .abbreviated, usage: .workout).locale(Locale(identifier: id))))
    }
}
print("usage eq", MeasurementFormatUnitUsage<UnitLength>.road == .general, MeasurementFormatUnitUsage<UnitLength>.road == .asProvided)

final class T: NSObject { var v = 0 }
let names: [NSNotification.Name] = [.NSUndoManagerDidUndoChange, .NSUndoManagerDidRedoChange, .NSUndoManagerDidOpenUndoGroup, .NSUndoManagerWillCloseUndoGroup, .NSUndoManagerDidCloseUndoGroup]
@MainActor func run() {
    let um = UndoManager(); um.groupsByEvent = false; let t = T()
    for n in names {
        NotificationCenter.default.addObserver(forName: n, object: um, queue: nil) { note in
            print("note", note.name.rawValue, note.userInfo?.map { "\($0.key)=\($0.value)" }.sorted().joined(separator: ",") ?? "nil")
        }
    }
    let nc = NotificationCenter.default
    let tk = [
        nc.addObserver(of: um, for: .didUndoChange) { m in print("msg undo", m.groupIsDiscardable) },
        nc.addObserver(of: um, for: .didRedoChange) { m in print("msg redo", m.groupIsDiscardable) },
        nc.addObserver(of: um, for: .didOpenUndoGroup) { _ in print("msg open") },
        nc.addObserver(of: um, for: .willCloseUndoGroup) { _ in print("msg willclose") },
        nc.addObserver(of: um, for: .didCloseUndoGroup) { m in print("msg didclose", m.groupIsDiscardable) },
    ]
    for d in [false, true] {
        print("case", d)
        um.beginUndoGrouping(); um.registerUndo(withTarget: t) { t in um.registerUndo(withTarget: t) { _ in } }
        um.setActionIsDiscardable(d); um.endUndoGrouping(); um.undo(); um.redo(); um.removeAllActions()
    }
    print("post by message")
    nc.post(UndoManager.DidUndoChangeMessage(groupIsDiscardable: true), subject: um)
    nc.post(UndoManager.DidCloseUndoGroupMessage(groupIsDiscardable: false), subject: um)
    nc.post(UndoManager.DidOpenUndoGroupMessage(), subject: um)
    print("post by name, bare")
    nc.post(name: .NSUndoManagerDidUndoChange, object: um)
    print("names", UndoManager.DidUndoChangeMessage.name.rawValue, UndoManager.WillCloseUndoGroupMessage.name.rawValue)
    for x in tk { nc.removeObserver(x) }
}
MainActor.assumeIsolated { run() }
