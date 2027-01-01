# VideosUI.framework provenance

A private framework of macOS. Here it has 36 of the 41 names that the TV application imports. The names come from the
application's own import records, and a run on macOS 26 (x86_64, hosted runner) confirmed them. Kinds and texts were
observed there with `dlsym`, public types and the public Objective-C runtime.

| Fact | Status |
|---|---|
| Stubs on `NSObject`: `VUIMediaShareCoordinator`, `VUITVAppLauncher`, `VUIUpNextRequestManager`, `VUIVideosPlayable` | from the imported names, measured, [run 52139027829](https://github.com/cristim/darling/actions/runs/52139027829) |
| Methods of the classes | not known: they log every message that `NSObject` does not have |
| 23 texts | guessed from the names; macOS only told that the guesses are equal, [run 52139027829](https://github.com/cristim/darling/actions/runs/52139027829), [run 52139371781](https://github.com/cristim/darling/actions/runs/52139371781) |
| 9 texts, `NAME(...)` in `VideosUI.m` | GUESS: unknown, only the lengths were recorded, [run 52139027829](https://github.com/cristim/darling/actions/runs/52139027829). One guess for each was not equal, [run 52139371781](https://github.com/cristim/darling/actions/runs/52139371781). Here the texts are the names of the constants |
| Other names of the framework | missing |
| Dylib versions `1.0.0`, 64-bit only | guess |

## Missing on purpose

Judging by their names, these imports belong to purchases or to playback protection (the age check before playback). They
are left out, with no replacement or workaround. The application imports each of them strongly, so it does not start with this framework.

- `VUIPurchaser`
- `VUIPlaybackStartupCoordinator`
- `VUIPlaybackStartupCoordinatorMetadataFrequencyOfAgeConfirmationKey`
- `VUIPlaybackStartupCoordinatorMetadataRequiredAgeForPlaybackKey`
- `VUILibrarySidebarItemRentalsIdentifier`
