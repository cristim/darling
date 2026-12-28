// Prints numbers and booleans only.
import AVFoundation
import Cinematic
import CoreMedia
import Foundation

let styles: [CNSpatialAudioRenderingStyle] = [.cinematic, .cinematicBackgroundStem, .cinematicForegroundStem, .inFrame,
	.inFrameBackgroundStem, .inFrameForegroundStem, .standard, .studio, .studioBackgroundStem, .studioForegroundStem]
print("raw values in name order", styles.map { $0.rawValue })

let url = FileManager.default.temporaryDirectory.appendingPathComponent("foa.caf")
do {
	let layout = AVAudioChannelLayout(layoutTag: kAudioChannelLayoutTag_HOA_ACN_SN3D | 4)!
	let format = AVAudioFormat(standardFormatWithSampleRate: 48000, channelLayout: layout)
	let file = try AVAudioFile(forWriting: url, settings: format.settings)
	let buffer = AVAudioPCMBuffer(pcmFormat: file.processingFormat, frameCapacity: 4800)!
	buffer.frameLength = 4800
	try file.write(from: buffer)
} catch { print("cannot write the ambisonic file", (error as NSError).code) }
let asset = AVURLAsset(url: url)
for track in asset.tracks(withMediaType: .audio) {
	for description in track.formatDescriptions {
		var size = 0
		let layout = CMAudioFormatDescriptionGetChannelLayout(description as! CMFormatDescription, sizeOut: &size)
		print("layout tag is HOA ACN SN3D, 4 channels:", layout?.pointee.mChannelLayoutTag == kAudioChannelLayoutTag_HOA_ACN_SN3D | 4)
	}
}
print("plain ambisonic PCM file is spatial audio:", await CNAssetSpatialAudioInfo.assetContainsSpatialAudio(asset: asset))
for (name, subject) in [("ambisonic", asset), ("missing", AVURLAsset(url: URL(fileURLWithPath: "/nonexistent.mov")))] {
	do {
		_ = try await CNAssetSpatialAudioInfo(asset: subject)
		print(name, "init succeeds")
	} catch {
		let e = error as NSError
		print(name, "init throws; domain is CNCinematicErrorDomain:", e.domain == "CNCinematicErrorDomain",
			"is AVFoundationErrorDomain:", e.domain == "AVFoundationErrorDomain", "code", e.code)
	}
}
