// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers
//
// CNAssetSpatialAudioInfo: an asset without spatial audio is refused, and a missing file does not crash.
// The public part uses only public API, so it also runs against Apple's Cinematic.

import AVFoundation
import Cinematic
import CoreMedia
import Foundation

private func fail(_ message: String) -> Never {
	fputs("FAIL: \(message)\n", stderr)
	exit(1)
}

// A short stereo recording of silence: 16-bit PCM in a WAV file.
private func writeStereoWave(to url: URL) {
	var data = Data()
	func text(_ s: String) { data.append(contentsOf: Array(s.utf8)) }
	func number(_ v: UInt32, _ bytes: Int) { for i in 0..<bytes { data.append(UInt8(truncatingIfNeeded: v >> (8 * i))) } }
	let size: UInt32 = 4800 * 4
	text("RIFF"); number(36 + size, 4); text("WAVE")
	text("fmt "); number(16, 4); number(1, 2); number(2, 2); number(48000, 4); number(192000, 4); number(4, 2); number(16, 2)
	text("data"); number(size, 4)
	data.append(Data(count: Int(size)))
	do { try data.write(to: url) } catch { fail("cannot write \(url.path): \(error)") }
}

private func expectRefused(_ asset: AVAsset, _ what: String) async {
	if await CNAssetSpatialAudioInfo.assetContainsSpatialAudio(asset: asset) {
		fail("\(what) is reported as spatial audio")
	}
	do {
		_ = try await CNAssetSpatialAudioInfo(asset: asset)
		fail("init accepts \(what)")
	} catch {
		if error.localizedDescription.isEmpty { fail("the error for \(what) has no description") }
	}
}

#if DARLING
// Darling's demuxer gives file tracks no channel layout, so the layouts are built here.
private final class LayoutTrack: AVAssetTrack {
	var descriptions: [Any] = []
	override var formatDescriptions: [Any] { descriptions }
}

private final class LayoutAsset: AVAsset {
	var audio: [AVAssetTrack] = []
	override func tracks(withMediaType mediaType: AVMediaType) -> [AVAssetTrack] {
		mediaType == .audio ? audio : []
	}
}

private func track(tag: AudioChannelLayoutTag, channels: UInt32) -> AVAssetTrack {
	var format = AudioStreamBasicDescription(mSampleRate: 48000, mFormatID: kAudioFormatLinearPCM,
		mFormatFlags: kAudioFormatFlagIsFloat | kAudioFormatFlagIsPacked, mBytesPerPacket: 4 * channels,
		mFramesPerPacket: 1, mBytesPerFrame: 4 * channels, mChannelsPerFrame: channels, mBitsPerChannel: 32,
		mReserved: 0)
	var layout = AudioChannelLayout()
	layout.mChannelLayoutTag = tag
	var description: CMAudioFormatDescription?
	let status = CMAudioFormatDescriptionCreate(allocator: kCFAllocatorDefault, asbd: &format,
		layoutSize: MemoryLayout<AudioChannelLayout>.size, layout: &layout, magicCookieSize: 0, magicCookie: nil,
		extensions: nil, formatDescriptionOut: &description)
	guard status == 0, let description else { fail("CMAudioFormatDescriptionCreate: \(status)") }
	let result = LayoutTrack()
	result.descriptions = [description]
	return result
}

private func spatialLayouts() async {
	let asset = LayoutAsset()
	asset.audio = [track(tag: kAudioChannelLayoutTag_Stereo, channels: 2),
		track(tag: kAudioChannelLayoutTag_Quadraphonic, channels: 4)]
	await expectRefused(asset, "an asset with stereo and quadraphonic tracks")

	let ambisonic = track(tag: kAudioChannelLayoutTag_HOA_ACN_SN3D | 4, channels: 4)
	asset.audio.append(ambisonic)
	if !(await CNAssetSpatialAudioInfo.assetContainsSpatialAudio(asset: asset)) {
		fail("a first order ambisonic track is not found")
	}
	do {
		let info = try await CNAssetSpatialAudioInfo(asset: asset)
		if info.defaultSpatialAudioTrack !== ambisonic { fail("the default track is not the ambisonic one") }
		let mix: AVAudioMix = info.audioMix(effectIntensity: 0.5, renderingStyle: .cinematic)
		_ = mix
	} catch {
		fail("init refuses a first order ambisonic track: \(error)")
	}
}
#endif

let directory = FileManager.default.temporaryDirectory
	.appendingPathComponent("cinematic-\(ProcessInfo.processInfo.processIdentifier)")
do { try FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true) } catch {
	fail("cannot create \(directory.path): \(error)")
}
let wave = directory.appendingPathComponent("stereo.wav")
writeStereoWave(to: wave)

let plain = AVURLAsset(url: wave)
// Without this the refusal below would prove nothing.
if plain.tracks(withMediaType: .audio).count != 1 { fail("the WAV file has no audio track") }
await expectRefused(plain, "a stereo WAV file")
await expectRefused(AVURLAsset(url: directory.appendingPathComponent("missing.mov")), "a missing file")
#if DARLING
await spatialLayouts()
#endif

try? FileManager.default.removeItem(at: wave)
try? FileManager.default.removeItem(at: directory)
print("PASS")
