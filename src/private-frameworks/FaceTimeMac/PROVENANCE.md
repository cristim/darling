# FaceTimeMac.framework provenance

There is no public documentation. The names come from the import records of FaceTime and Phone. Everything measured was
measured by name with public runtime functions and programs of our own on macOS 26 (x86_64, hosted runner, Mac Catalyst).

| Fact | Status |
|---|---|
| Superclasses of `MacApplicationController`, `LaunchByUrlMonitor` and `MenuBar`; `MacHelperBundle` is an empty structure, `AppMode` takes one byte, `RootViewControllerPresentation` 48 bytes, `LaunchByUrlMonitor` instance 40 bytes | [measured](https://github.com/cristim/darling/actions/runs/52202890631), [measured](https://github.com/cristim/darling/actions/runs/52210446898) |
| The protocols are not limited to classes | [measured](https://github.com/cristim/darling/actions/runs/52210446898) |
| The module is built without library evolution | from the imported names: offsets of fields, and `AppMode` without a value for each case |
| Applications read `launchedToTest`, `launchedByUserActivity` and `notificationServiceManager` at exported offsets | from the imported names; the offsets differ from macOS |
| `isTelephonyURL` for `tel`, `isPhoneAppVoicemailURL` for `vmshow`, `voicemailMessageUUID` is the query item `uuid` | [measured](https://github.com/cristim/darling/actions/runs/52210445712) |
| `isFaceTimeAppViewLinkDetailsURL` is no for every URL that was tried | [measured](https://github.com/cristim/darling/actions/runs/52210445712), what makes it yes is unknown |
| Text of the notification name `recentsBecameVisible` | [measured](https://github.com/cristim/darling/actions/runs/52210445712): equal to its own name |
| `LaunchByUrlMonitor`: a new monitor answers no for an URL and an activity | [measured](https://github.com/cristim/darling/actions/runs/52210445712), what makes it yes is unknown |
| `OpenURL` has 21 bytes on macOS (padded here with a private fifth flag to match) | measured; the fifth flag's meaning is unknown |
| Cases of `AppMode` and their order; requirements of the protocols; name of the setting for "always on top"; texts of `MacDockMenuItemsProvider`; `terminateApp()` calling `exit(0)` | guess |
| Titles that a user can see | our own wording |
| Menus, alerts, settings, opening URLs, the Dock menu and the helper bundle | missing, each call is logged |
| `makeFaceTimeTouchBar` returns nothing | known difference, there is no Touch Bar |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
