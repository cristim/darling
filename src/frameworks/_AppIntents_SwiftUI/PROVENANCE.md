# Where the facts come from

No Apple binary, SDK header or Swift interface was read.

| What | Source |
| --- | --- |
| `View.appEntityIdentifier(_:)`, `View.appEntityIdentifier(forSelectionType:identifier:)` | Apple's public documentation. Their behavior has not been compared with Apple's: the SDK of macOS 26 does not have them ([run](https://github.com/cristim/darling/actions/runs/52050562404)). |
| `View.appEntity(_:state:)`, `View.appEntity(entityType:identifier:state:)`, `AppEntityVisualState` in AppIntents | Only their names and types, from the symbols that applications import. They are not public API. |

Marked GUESS in the source: what the names in the last row do beyond their types, and the versions they are available
from. Also a guess is the identifier in `Info.plist`.

The modifiers return the view as it is: Darling has no Siri and no Apple Intelligence that would ask for the entity.
