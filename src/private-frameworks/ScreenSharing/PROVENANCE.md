# ScreenSharing.framework provenance

There is no public documentation. The names come from the import records of applications that use the framework.
Behavior was observed with `dlsym`, public types and the public Objective-C runtime on macOS 26.7.3 (x86_64, hosted
runner):
[run 52073643792](https://github.com/cristim/darling/actions/runs/52073643792),
[run 52076985716](https://github.com/cristim/darling/actions/runs/52076985716),
[run 52077251428](https://github.com/cristim/darling/actions/runs/52077251428).

| Fact | Status |
|---|---|
| Names and superclasses of the classes | from the imported names, measured, [run 52073643792](https://github.com/cristim/darling/actions/runs/52073643792). Not imported, only measured as superclasses: `SSCredentials`, `SSInputEvent` |
| Methods of the classes | unknown, they are stubs that log every message that their superclass does not have |
| Texts of `kSSDeviceInfoDeviceEnclosureColor`, `kSSDeviceInfoDeviceHousingColor`, `kSSDeviceInfoDeviceIdentifier` | guessed; macOS only told that the guesses are equal, [run 52076985716](https://github.com/cristim/darling/actions/runs/52076985716) |
| Text of `kSSDeviceInfoDeviceEnclosureRGBColor` | unknown, 23 characters. It is not equal to our guess, so here it is the name of the constant |
| `gSSZoomTable` | not read. Its type and values are not known, here it is 256 bytes of zeros |
| `SSIsInternalBuild` | NO, [run 52076985716](https://github.com/cristim/darling/actions/runs/52076985716) |
| `SSGetScreenSharingApplicationSupportFolder` | a path as a string, another one than here, [run 52076985716](https://github.com/cristim/darling/actions/runs/52076985716). The folder here is our own choice |
| `setupTimebase` | returns, [run 52076985716](https://github.com/cristim/darling/actions/runs/52076985716). What it does is not known, here nothing |
| `TSPreferencesCopyAppValue`, `TSPreferencesCopyValue` | raise an exception with the arguments of the `CFPreferences` functions of similar name, [run 52076985716](https://github.com/cristim/darling/actions/runs/52076985716). They log and return NULL |
| The `ardlog` functions, `SSSetRFBPacketLogging`, `AskToCancelFileActiveFileTransfers` | not called on macOS, arguments and results are guesses. No log is written |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |
