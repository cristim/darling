import Foundation
// Bar customization does not exist here, so a fixed group is an ordinary one.
extension UIBarButtonItemGroup {
    public static func fixedGroup(representativeItem: UIBarButtonItem? = nil, items: [UIBarButtonItem]) -> UIBarButtonItemGroup {
        return UIBarButtonItemGroup(barButtonItems: items, representativeItem: representativeItem)
    }
}
