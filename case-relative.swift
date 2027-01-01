import Foundation
import SwiftUI

@main struct Probe {
    @MainActor static func main() {
        measure([("relative", .relative), ("offset", .offset)])
    }
}
