// What does composeRecording(from:) do with real audio? Compares names, sizes and contents before and after.
import AVFoundation
import CryptoKit
import Foundation
import TelephonyUtilities

func state(_ url: URL) -> [String] {
    let names = [""] + (FileManager.default.enumerator(atPath: url.path)?.allObjects as? [String] ?? []).sorted()
    return names.compactMap { name in
        guard let data = try? Data(contentsOf: url.appendingPathComponent(name)) else { return nil }
        return "\(name) \(data.count) \(SHA256.hash(data: data).description.suffix(12))"
    }
}
func tone(_ url: URL, _ frequency: Float, _ channels: AVAudioChannelCount = 1) throws {
    let file = try AVAudioFile(forWriting: url, settings: [AVFormatIDKey: kAudioFormatMPEG4AAC, AVSampleRateKey: 44100, AVNumberOfChannelsKey: channels])
    let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 44100)!
    buffer.frameLength = 44100
    for c in 0..<Int(channels) { for i in 0..<44100 { buffer.floatChannelData![c][i] = 0.2 * sin(Float(i) * frequency * 2 * .pi / 44100) } }
    try file.write(from: buffer)
}
func attempt(_ url: URL, _ label: String) async {
    let before = state(url)
    var result = "returned"
    do { try await RecordingMediaComposer.composeRecording(from: url) }
    catch { let e = error as NSError; result = "threw \(String(reflecting: type(of: error))) domain=\(e.domain) code=\(e.code)" }
    let after = state(url)
    print("\(label): \(result); files \(before == after ? "unchanged" : "changed\n  before \(before)\n  after \(after)")")
}
let base = FileManager.default.temporaryDirectory.appendingPathComponent("tu-probe-2")
try? FileManager.default.removeItem(at: base)
for name in ["one", "two", "described"] {
    try FileManager.default.createDirectory(at: base.appendingPathComponent(name), withIntermediateDirectories: true)
}
let mono = base.appendingPathComponent("mono.m4a"), stereo = base.appendingPathComponent("stereo.m4a")
try tone(mono, 440); try tone(stereo, 440, 2)
try tone(base.appendingPathComponent("one/a.m4a"), 440)
for name in ["two", "described"] {
    try tone(base.appendingPathComponent("\(name)/a.m4a"), 440)
    try tone(base.appendingPathComponent("\(name)/b.m4a"), 660)
}
let text = #"{"locale":"en_US","startTimeStamp":1234.5,"localHandle":"a","remoteHandle":"b"}"#
try Data(text.utf8).write(to: base.appendingPathComponent("described/metadata.json"))
await attempt(mono, "mono m4a file")
await attempt(stereo, "stereo m4a file")
await attempt(base.appendingPathComponent("one"), "directory with one m4a")
await attempt(base.appendingPathComponent("two"), "directory with two m4a")
await attempt(base.appendingPathComponent("described"), "directory with two m4a and metadata.json")
