import Foundation
import SwiftUI

@main struct Probe {
    @MainActor static func main() {
        measure([("timer", .timer)])
        let shots = [TextAlignment.leading, .center, .trailing].map { alignment -> Data in
            subject.set(framed(Text(Date(timeIntervalSinceNow: -5), style: .timer), en, alignment), wait: 0.2)
            return subject.shot()
        }
        say("timer-alignment leading=center", shots[0] == shots[1], "leading=trailing", shots[0] == shots[2])
    }
}
