import Foundation
import UIKit
extension UIButton {
    public struct Configuration {
        public static func clearGlass() -> Configuration { return Configuration() }
        public static func _clearGlass() -> Configuration { return clearGlass() }
    }
}
