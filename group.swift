import Foundation
import UIKit
// Bar customization does not exist here, so a fixed group is an ordinary one.
extension UIBarButtonItemGroup {
    public static func fixedGroup(representativeItem: UIBarButtonItem? = nil, items: [UIBarButtonItem]) -> UIBarButtonItemGroup {
        // The factory also sets each item's buttonGroup, which the plain initializer does not.
        return __fixedGroup(withRepresentativeItem: representativeItem, items: items)
    }
}
