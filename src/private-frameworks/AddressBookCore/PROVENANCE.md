# AddressBookCore.framework provenance

There is no public documentation. The name comes from the import records of applications that use the framework.
Behavior was observed with `dlsym` and the public Objective-C runtime on macOS 26.7.3 (x86_64, hosted runner):
[run 52079084211](https://github.com/cristim/darling/actions/runs/52079084211).

| Fact | Status |
|---|---|
| `ABAddressBook` is the same class in `AddressBookCore` and `AddressBook` | measured |
| The class is in `AddressBook` here, and `AddressBookCore` re-exports that framework | our own choice. Which other names `AddressBookCore` has on macOS was not looked at |
| Dylib versions `1.0.0`, 64-bit only | guess |
