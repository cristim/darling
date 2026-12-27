import Foundation
setvbuf(stdout, nil, _IONBF, 0)
do { try run() } catch { say("threw", label(error)) }
