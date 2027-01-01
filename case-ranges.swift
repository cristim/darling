import Foundation
import SwiftUI

@main struct Probe {
    @MainActor static func main() {
        begin()
        for locale in [en] + others {
            let range = Date() ... Date().addingTimeInterval(3)
            still("closed-range", locale, range.lowerBound, Text(range))
            still("date-interval", locale, range.lowerBound, Text(DateInterval(start: range.lowerBound, end: range.upperBound)))
        }
    }
}
