import Foundation
setvbuf(stdout, nil, _IONBF, 0)
MainActor.assumeIsolated {
	do { try run() } catch { say("threw", label(error)) }
}
