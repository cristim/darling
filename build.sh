# Three builds: the probe and the test against Apple's Cinematic, the test against our class, and against a broken copy.
swiftc -swift-version 5 probe.swift -o probe 2> probe.log || { grep error: probe.log | cut -c1-200; }
swiftc -swift-version 5 cinematic_swift.swift -o apple 2> apple.log || { grep error: apple.log | cut -c1-200; }
{
	echo 'enum CNSpatialAudioRenderingStyle: Int { case cinematic, cinematicBackgroundStem, cinematicForegroundStem, inFrame, inFrameBackgroundStem, inFrameForegroundStem, standard, studio, studioBackgroundStem, studioForegroundStem }'
	grep -v '^@_exported import Cinematic' CNAssetSpatialAudioInfo.swift
	grep -v '^import Cinematic' cinematic_swift.swift
} > main.swift
swiftc -swift-version 5 -D DARLING main.swift -o ours 2> ours.log || { grep error: ours.log | cut -c1-200; }
# Broken copy: any audio track counts as spatial audio.
mkdir broken; sed 's/return layout?.pointee.mChannelLayoutTag == .*/return layout == nil || layout != nil/' main.swift > broken/main.swift
swiftc -swift-version 5 -D DARLING broken/main.swift -o mutant 2> mutant.log || { grep error: mutant.log | cut -c1-200; }
printf '#!/bin/sh\nfor b in probe apple ours mutant; do echo "== $b"; ./$b > out.log 2>&1; r=$?; grep -v Cinematic: out.log | head -20; echo "exit $r"; done\n' > p
chmod +x p
