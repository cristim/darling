State at the FULL HOLD (Dec 28 ~00:0x). Branch feat/jetengine-swift does NOT exist yet (nothing pushed there).
p2/ = files to commit on cristim/darling from darlinghq/darling master (c5bc78231 when read):
 commit 1 (msg1): src/private-frameworks/JetEngine/{CMakeLists.txt, src/JetEngine.c, swift/{ObjectGraph,OpaqueMetatype,Promise}.swift, swift/aliases.txt}
 commit 2 (msg2): tests/jetengine.swift, src/private-frameworks/JetEngine/PROVENANCE.md
 Trailer: Co-Authored-By: Claude Sonnet 5.6 <noreply@anthropic.com>
Mac proof: run 52182978911 (ci-proof/appstore-jet-kinds 9ff222b51af8): 34/34 names x86_64+arm64, tests 0 failures, trap names type,
 faults secondwins and noalias failed as expected; oldwins fault did not compile (no result).
Rerun a9c94da6952900d0c6ba630273928f010106c519 (same branch) has the fixed oldwins fault and a ReusePool<ViewRecycler<NSView>> line: result NOT read yet.
 Its run.txt is inside notes/mac-probe.yml.
Plan for the other 197 names: logging 33, preferences 14, state 37, events/scheduler 13, metrics pipeline 32,
 impressions/page 27, actions 18, bag/account/JSON/automation 19, SwiftUI modifiers 4 (needs OpenSwiftUI).
