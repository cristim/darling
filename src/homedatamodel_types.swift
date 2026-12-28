// The types of HomeDataModel that Home imports.
// On macOS (Mac Catalyst only) build the module from Darling's sources and link Apple's framework:
// see the ci-proof run that the pull request names.

import Darwin
import FeatureFlags
import Foundation
import HomeDataModel
#if !targetEnvironment(macCatalyst)
import HomeDataModelShims
#endif

var failures = 0

func expect(_ ok: Bool, _ what: String) {
	print("\(ok ? "ok" : "FAIL"): \(what)")
	if !ok { failures += 1 }
}

// Not inlined: otherwise the compiler answers these questions itself and never asks the library.
@inline(never) func isFeature(_ value: Any) -> Bool { value is any FeatureFlagsKey }
@inline(never) func isAdapter(_ value: Any) -> Bool { value is any ThermostatSPIAdapter }

@main struct Test {
	static func main() {
		setvbuf(stdout, nil, _IOLBF, 0)
		expect(isFeature(HomeAppFeatures.adaptiveNavigation) && isFeature(UIKitFeatures.floatingTabBar), "both features are feature flags")
		print("info: features enabled: \(HomeAppFeatures.adaptiveNavigation.isEnabled) \(UIKitFeatures.floatingTabBar.isEnabled)")
		expect(isAdapter(DefaultThermostatSPIAdapter()), "the default adapter conforms to its protocol")
		let coverages: Set<StateSnapshot.Coverage> = [.everythingElse, .everythingElse]
		expect(coverages.count == 1, "equal coverages are one element of a set")
		var evaluated = 0
		func message() -> String { evaluated += 1; return "a message of the test" }
		expect(debug_assert(1 + failures > 0, message()), "debug_assert returns a condition that holds")
		expect(evaluated == 0, "debug_assert does not ask for the message then")
#if targetEnvironment(macCatalyst)
		print("info: debug_assert(false) returns \(debug_assert(failures < 0, message())), messages \(evaluated)")
#else
		expect(!debug_assert(failures < 0, message()) && evaluated == 1, "debug_assert returns a condition that does not hold, and logs")
		expect(DataModel.shared === DataModel.shared, "there is one data model")
		// Without homes: the classes of HomeKit are only created here.
		let home = HMHome(), manager = HMHomeManager()
		let snapshot = StateSnapshot(updateType: .all(nil), homeManager: manager, home: home, previousStateSnapshot: nil,
			coverages: coverages, thermostatSupport: DefaultThermostatSPIAdapter())
		expect(Set([snapshot, snapshot]).count == 1, "a snapshot equals itself")
		let rooms = [UUID(), UUID()]
		home.sidebarRoomsSortOrder = rooms
		expect(home.sidebarRoomsSortOrder == rooms, "a home keeps the order of its rooms")
#endif
		print(failures == 0 ? "PASS" : "FAILED \(failures)")
		exit(failures == 0 ? 0 : 1)
	}
}
