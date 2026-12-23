#!/bin/bash
# Builds and runs every probe; one failing probe does not stop the others.
cd "$(dirname "$0")/probes"
mkdir -p ../out
sw_vers; uname -m
probe() { # <name> <source> <clang flags> -- <arguments>...
	local name=$1 source=$2 flags=() code
	shift 2
	while [[ $1 != -- ]]; do flags+=("$1"); shift; done
	shift
	echo "##### $name"
	clang -O2 -w "$source" "${flags[@]}" -o "../out/$name.bin" 2>&1 || { echo "NOT COMPILED"; return; }
	perl -e 'alarm 120; exec @ARGV' "../out/$name.bin" "$@" 2>&1
	code=$?
	echo "exit $code"
}
fw=/System/Library/Frameworks
probe matrix probe-measurement-matrix.m -fobjc-arc -framework Foundation --
probe measurement probe-measurement-formatter.m -fobjc-arc -framework Foundation --
probe http constants.c -fblocks -- $fw/CFNetwork.framework/Versions/A/CFNetwork string kCFHTTPVersion1_0 kCFHTTPVersion1_1 kCFHTTPVersion2_0 kCFHTTPVersion3_0
probe tis constants.c -fblocks -- $fw/Carbon.framework/Versions/A/Frameworks/HIToolbox.framework/Versions/A/HIToolbox string kTISPropertyInputSourceID kTISPropertyInputModeID kTISPropertyBundleID
probe weights constants.c -fblocks -- $fw/AppKit.framework/Versions/C/AppKit cgfloat NSFontWeightUltraLight NSFontWeightThin NSFontWeightLight NSFontWeightRegular NSFontWeightMedium NSFontWeightSemibold NSFontWeightBold NSFontWeightHeavy NSFontWeightBlack
probe devicecheck constants.c -fblocks -- $fw/DeviceCheck.framework/Versions/A/DeviceCheck dcdevice
probe task-policy task-info-policy.c --
probe number-keys probe-nsnumberformatter-keys.m -framework Foundation --
probe wide-gamut probe-wide-gamut.c -framework CoreGraphics -framework CoreFoundation --
probe image-edges probe-o2image-edges.c -framework CoreGraphics -framework CoreFoundation --
probe uttype probe-uttype-newer.m -framework Foundation -framework UniformTypeIdentifiers --
probe calendar probe-calendar-nanosecond.m -framework Foundation --
probe blend probe-blend-destination.m -fobjc-arc -framework Foundation -framework CoreGraphics -framework ImageIO --
probe kvc probe-kvc-struct-size.m -fno-objc-arc -framework Foundation --
probe base64 probe-dispatch-base64-padding.c --
for n in 1 2 3 4 5 6 7; do
	probe "print-$n" probe-print-operation.m -fno-objc-arc -framework Cocoa -framework Quartz -- $n
done
