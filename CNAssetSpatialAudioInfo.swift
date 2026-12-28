// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import AVFoundation
@_exported import Cinematic
import CoreMedia
import Foundation

public class CNAssetSpatialAudioInfo {
	private let track: AVAssetTrack

	public init(asset: AVAsset) async throws {
		guard let track = Self.spatialAudioTrack(of: asset) else {
			throw NSError(domain: "CinematicErrorDomain", code: 1, userInfo: [
				NSLocalizedDescriptionKey: "The asset has no spatial audio track that can be read."
			])
		}
		self.track = track
	}

	public class func assetContainsSpatialAudio(asset: AVAsset) async -> Bool {
		spatialAudioTrack(of: asset) != nil
	}

	public var defaultSpatialAudioTrack: AVAssetTrack { track }

	// GUESS: Darling cannot separate speech from ambience, so the mix has no parameters and the sound stays as recorded.
	public func audioMix(effectIntensity: Float32, renderingStyle: CNSpatialAudioRenderingStyle) -> AVAudioMix {
		_ = Self.reportUnchangedSound
		return AVAudioMix()
	}

	private static let reportUnchangedSound: Void =
		NSLog("Cinematic: speech and ambience cannot be separated; the audio mix does not change the sound.")

	// Spatial audio is first order ambisonics: the four channels of the HOA ACN SN3D layout.
	// GUESS: the stereo and metadata tracks that accompany it in a recording are not required here.
	private static func spatialAudioTrack(of asset: AVAsset) -> AVAssetTrack? {
		asset.tracks(withMediaType: .audio).first { track in
			track.formatDescriptions.contains { description in
				var size = 0
				let layout = CMAudioFormatDescriptionGetChannelLayout(description as! CMFormatDescription, sizeOut: &size)
				return layout?.pointee.mChannelLayoutTag == kAudioChannelLayoutTag_HOA_ACN_SN3D | 4
			}
		}
	}
}
