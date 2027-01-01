import Foundation
import SwiftUI

@main struct Probe {
    @MainActor static func main() {
        measure([("time", .time), ("date", .date)])
    }
}
