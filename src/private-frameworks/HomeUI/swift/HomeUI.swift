// SPDX-License-Identifier: GPL-3.0-only
// Copyright (C) 2026 Darling Developers

import Foundation
import HomeAccessoryControlUI
import HomeDataModel
import HomeShims

private func stub(_ name: String = #function) {
	NSLog("STUB: HomeUI %@ does nothing", name)
}

open class DashboardContext {
	public let home: HMHome
	public let room: HMRoom?

	private init(home: HMHome, room: HMRoom? = nil) {
		self.home = home
		self.room = room
	}

	public class func homeDashboard(for home: HMHome) -> DashboardContext {
		stub()
		return DashboardContext(home: home)
	}

	public class func roomDashboard(for room: HMRoom, in home: HMHome) -> DashboardContext {
		stub()
		return DashboardContext(home: home, room: room)
	}

	public class func speakersAndTVsDashboard(with title: String?, for home: HMHome) -> DashboardContext {
		stub()
		return DashboardContext(home: home)
	}

	public class func scenesDashboard(with title: String?, for home: HMHome) -> DashboardContext {
		stub()
		return DashboardContext(home: home)
	}

	public class func camerasDashboard(with title: String?, for home: HMHome) -> DashboardContext {
		stub()
		return DashboardContext(home: home)
	}

	public class func categoryDashboard(for group: HFAccessoryTypeGroup, in home: HMHome, room: HMRoom?) -> DashboardContext {
		stub()
		return DashboardContext(home: home, room: room)
	}

	open var allowsHomeNavigation: Bool {
		stub()
		return false
	}

	open var overrideDashboardTitle: String? {
		stub()
		return nil
	}

	open var accessoryTypeGroup: HFAccessoryTypeGroup? {
		stub()
		return nil
	}

	open var shouldHideForGuests: Bool {
		stub()
		return false
	}

	open var typeDescriptionForAnalytics: String? {
		stub()
		return nil
	}

	open func accessoryRepresentableHasStandardTileRepresentation(_ accessory: HFAccessoryRepresentable) -> Bool {
		stub()
		return false
	}
}

public class AccessoryControlsHelper {
	public static func controlModules(for accessory: HFAccessoryRepresentable) -> [Device.ControlModule] {
		stub()
		return []
	}
}

public struct SidebarTabElementBuilder {
	public enum Kind {
		case home
		case room(UUID)
		case category(UUID)
		case automation(Bool)
		case learn
	}

	public var kind: Kind

	public init?(from identifier: HFHomeAppTabIdentifier, home: HMHome) {
		stub()
		return nil
	}

	public static func createRooms(with snapshot: StateSnapshot) -> [SidebarTabElementBuilder] {
		stub()
		return []
	}

	public static func createCategories(with snapshot: StateSnapshot, home: HMHome) -> [SidebarTabElementBuilder] {
		stub()
		return []
	}

	public static func createBaseLevelTabs(with home: HMHome) -> [SidebarTabElementBuilder] {
		stub()
		return []
	}

	public static var DefaultTabs: [HFHomeAppTabIdentifier] {
		stub()
		return []
	}

	public var shouldUseCustomTabBarAppearance: Bool {
		stub()
		return false
	}

	public var homeAppTabIdentifier: HFHomeAppTabIdentifier {
		stub()
		return HFHomeAppTabIdentifier(rawValue: "")
	}

	public var navigationBarClass: UINavigationBar.Type {
		stub()
		return UINavigationBar.self
	}

	public var accessibilityIdentifier: String {
		stub()
		return ""
	}

	public var shouldHideNavigationBar: Bool {
		stub()
		return false
	}

	public var id: String {
		stub()
		return ""
	}

	public var title: String {
		stub()
		return ""
	}

	public var tabIcon: UIImage? {
		stub()
		return nil
	}
}

public protocol DashboardPresentationManagerDelegate: AnyObject {
	func didUpdateDashboarContext(dashboardContext: DashboardContext)
}

open class DashboardPresentationManager {
	public static let shared = DashboardPresentationManager()

	/// Never called: nothing changes the dashboard here.
	open weak var delegate: DashboardPresentationManagerDelegate?
}

public protocol ActionSetAccessoryPickerViewControllerDelegate: AnyObject {
}

open class ActionSetAccessoryPickerViewController: UIViewController {
	public init(actionSetBuilder: HFActionSetBuilder, delegate: ActionSetAccessoryPickerViewControllerDelegate?) {
		stub()
		super.init()
	}
}

open class DataModelAccessoryControlViewController: UIViewController {
}
