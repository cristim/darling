# NotesSupport.framework provenance

New code for Darling. No Apple library was inspected or run, and no private header was read.

Every exported name comes from the list of names that the Notes app imports from NotesSupport. Nothing else about the framework is known, so:

| Group | Behaviour |
|---|---|
| `IC*Cast`, `ICKeyPathFromSelector`, main-thread helpers | inferred from the name; the casts accept either argument order |
| `TSD*`, `TSUClamp` | inferred from the name. GUESS: argument order as in the name, `CGFloat` values, y grows downwards, "normalized" means relative to the rect |
| `ICKeyPathFromSelectors` | signature unknown: logs once, returns `NULL` |
| Switches (`ICInternalSettings*`, `ICDebugModeEnabled`, `ICUseCoreDataCoreSpotlightIntegration`) | `NO`, except as below |
| `ICMutableBool`, `ICSelectorDelayer`, `ICNoCopyDictionary` | inferred from the name. GUESS: the selectors `boolValue`, `initWithTarget:selector:delay:`, `requestFire` |
| Other classes | empty `NSObject` subclasses. GUESS: the superclass |
| Swift `uniqued`, `range(byTrimmingCharactersIn:in:)`, `description` | signature read from the mangled name; behaviour from the name and public API |
| `CallTranscriptionModelAvailability`, `callTranscriptionModel` | case `NGASR` from the mangled name. GUESS: the second case `unavailable`, which the getter returns |

GUESS: these are data or functions by the form of the name only: `ICAttachmentNameMaxLength` (data), `TSDRectUnit`, `ICDebugModeEnabled`, `ICUseCoreDataCoreSpotlightIntegration` (functions).

`ICInternalSettingsShouldPreserveImportedCallRecordingData` returns `YES`: `NO` could let the caller discard user data.

## Values we chose

- Every `NSString` constant (all `k*` names, `*Key`, `*Notification`, `ICSharingServiceName*`, `ICACAccountPropertyDidChooseToMigrate`, `ICMigrationStateChange*`) is its own name.
- `ICNotesAppBundleIdentifier` is `com.apple.Notes`, the public bundle identifier of Notes.
- `ICAttachmentNameMaxLength` is 255, the usual file name limit.
- `ICIndexState` has one case, `ICIndexStateUnknown = 0`. The other cases are not known.
