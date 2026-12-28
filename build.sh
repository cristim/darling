# The test against Apple's Cinematic, against our class, and against three broken copies of it.
swiftc -swift-version 5 cinematic_swift.swift -o apple 2> apple.log || { grep error: apple.log | cut -c1-200; }
{
	printf 'public enum CNSpatialAudioRenderingStyle: Int {\n'
	sed -n 's/^\tCNSpatialAudioRenderingStyle\([A-Za-z]*\) = \([0-9]*\),/\1 \2/p' CNSpatialAudioRenderingStyle.h |
		awk '{ n = $1; if (n ~ /^InFrame/) n = "in" substr(n, 3); else n = tolower(substr(n, 1, 1)) substr(n, 2); print "case " n " = " $2 }'
	printf '}\n'
	grep -v '^@_exported import Cinematic' CNAssetSpatialAudioInfo.swift |
		sed 's/CMAudioFormatDescriptionGetChannelLayout(format, &size)/CMAudioFormatDescriptionGetChannelLayout(format, sizeOut: \&size)/'
	grep -v '^import Cinematic' cinematic_swift.swift
} > main.swift
mkdir lone any domain
cp main.swift lone/; cp main.swift any/; cp main.swift domain/
# Broken: an ambisonic track alone counts; any audio track counts; another error domain.
sed -i -e 's/!asset.tracks(withMediaType: .metadata).isEmpty/true/' -e 's/guard audio.contains(where: .*),$/guard true,/' lone/main.swift
sed -i 's/return audio.first { track in$/return asset.tracks(withMediaType: .audio).first { _ in true } ?? audio.first { track in/' any/main.swift
sed -i 's/domain: "CNCinematicErrorDomain", code: 5/domain: "OtherErrorDomain", code: 5/' domain/main.swift
sed -i 's/guard audio.contains(where: .*),$/guard true,/; s/!asset.tracks(withMediaType: .metadata).isEmpty/true/' any/main.swift
swiftc -swift-version 5 main.swift -o ours 2> ours.log || { grep error: ours.log | cut -c1-200; }
for m in lone any domain; do swiftc -swift-version 5 $m/main.swift -o mutant-$m 2> $m.log || { grep error: $m.log | cut -c1-200; }; done
printf '#!/bin/sh\nfor b in apple ours mutant-lone mutant-any mutant-domain; do echo "== $b"; ./$b > out.log 2>&1; r=$?; grep -E "^(FAIL|PASS)" out.log | head -5; echo "exit $r"; done\n' > p
chmod +x p
