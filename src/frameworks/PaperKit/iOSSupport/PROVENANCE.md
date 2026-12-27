# Mac Catalyst PaperKit provenance

| Fact | Rung | Source |
|---|---|---|
| Names and signatures of the types | 5 | Imports of the Journal executable |
| `TouchMode.selection` and `.drawing`, the empty `selectedMarkup` | 4 | Programs that use them compile and run on macOS 26.7.3 (Intel) |
| The delegate of the toolbar has two methods | - | Incomplete: the protocol of macOS requires more, seen when a class that has these two did not compile against it |
| When documents are equal; bounds, frame of the content, text; what a change moves; merging of copies | 4 | A program that uses the public API on macOS 26.7.3 (Intel) |
| Where a drawing is drawn, width of each ink, masks, black, white and red in the dark style | 4 | The same program, from the pixels |
| Other colors in the dark style | GUESS | The opposite lightness fits the measured ones |
| The screen uses the dark style too | GUESS | Not measured |
| First values of the editor and the toolbar, visible frame, calls to the editor's delegate for documents and frames | 4 | The same program |
| The toolbar calls its delegate only when the mode changes; setting `selectedMarkup` calls the delegate of the editor | GUESS | Not measured |
| First corner of a page that is larger than the view | GUESS | Not measured |
| Which content stays when both copies were moved | GUESS | The one that was moved more often |
| Texture of inks | - | Left out |
| Saved form of a document | Own code | Not the format of macOS, which is not documented |
| Version `A` | 5 | The install name in the imports of the executable |
| Version `1.0.0` | GUESS | Darling's default |
