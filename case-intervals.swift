import Foundation
import SwiftUI

@main struct Probe {
    @MainActor static func main() {
        begin()
        for down in [true, false] {
            for hours in [true, false] {
                let r = Date() ... Date().addingTimeInterval(3)
                timed("interval-to-end down=\(down) hours=\(hours)", en, r.upperBound, 5,
                      Text(timerInterval: r, countsDown: down, showsHours: hours))
            }
        }
        let past = Date().addingTimeInterval(-100) ... Date().addingTimeInterval(-40)
        let later = Date().addingTimeInterval(60) ... Date().addingTimeInterval(120)
        for down in [true, false] {
            still("interval-past down=\(down)", en, past.upperBound, Text(timerInterval: past, countsDown: down))
            still("interval-not-begun down=\(down)", en, later.upperBound, Text(timerInterval: later, countsDown: down))
            let r = Date() ... Date().addingTimeInterval(60)
            for (place, pause) in [("inside", 10.0), ("before", -10.0), ("after", 70.0)] {
                timed("pause-\(place) down=\(down)", en, r.upperBound, 2,
                      Text(timerInterval: r, pauseTime: r.lowerBound.addingTimeInterval(pause), countsDown: down))
            }
        }
        let long = Date() ... Date().addingTimeInterval(36000)
        still("interval-ten-hours", en, long.upperBound, Text(timerInterval: long))
        let short = Date() ... Date().addingTimeInterval(9)
        still("interval-nine-seconds", en, short.upperBound, Text(timerInterval: short))
    }
}
