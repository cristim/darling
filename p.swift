import AVFoundation
import Cinematic
import StoreKit

typealias P = Transaction.Offer.PaymentMode
let modes: [(P, String)] = [(.freeTrial, "FREE_TRIAL"), (.payAsYouGo, "PAY_AS_YOU_GO"), (.payUpFront, "PAY_UP_FRONT")]
for (i, m) in modes.enumerated() { print("mode", i, m.0.rawValue == m.1, m.0.rawValue.count) }
if #available(macOS 15.4, *) { print("onetime", P.oneTime.rawValue == "ONE_TIME", P.oneTime.rawValue.count) }

let styles: [CNSpatialAudioRenderingStyle] = [.standard, .studio, .inFrame, .cinematic, .studioForegroundStem, .inFrameForegroundStem, .cinematicForegroundStem, .studioBackgroundStem, .inFrameBackgroundStem, .cinematicBackgroundStem]
print("styles", styles.map { $0.rawValue })
let codes: [CNCinematicError.Code] = [.unknown, .unreadable, .incomplete, .malformed, .unsupported, .incompatible, .cancelled, .downloadFailed]
print("codes", codes.map { $0.rawValue })
print("domain", CNCinematicError.errorDomain == "CNCinematicErrorDomain", CNCinematicError.errorDomain.count)
print("supported", CNAssetSpatialAudioInfo.isSupported)

var wav = Data("RIFF".utf8)
func le(_ v: Int, _ n: Int) { for i in 0..<n { wav.append(UInt8((v >> (8 * i)) & 255)) } }
le(36 + 3200, 4); wav += Data("WAVEfmt ".utf8); le(16, 4); le(1, 2); le(1, 2); le(8000, 4); le(16000, 4); le(2, 2); le(16, 2)
wav += Data("data".utf8); le(3200, 4); wav += Data(count: 3200)
let good = URL(fileURLWithPath: NSTemporaryDirectory() + "media-probe.wav")
try! wav.write(to: good)
let sem = DispatchSemaphore(value: 0)
Task {
    for (i, url) in [good, URL(fileURLWithPath: "/nonexistent/x.wav")].enumerated() {
        let asset = AVURLAsset(url: url)
        print("contains", i, await CNAssetSpatialAudioInfo.assetContainsSpatialAudio(asset: asset))
        do { _ = try await CNAssetSpatialAudioInfo(asset: asset); print("init", i, "ok") }
        catch { let e = error as NSError; print("init", i, "code", e.code, "cinematic", e.domain == "CNCinematicErrorDomain", "av", e.domain == AVFoundationErrorDomain, "cocoa", e.domain == NSCocoaErrorDomain) }
    }
    sem.signal()
}
sem.wait()
