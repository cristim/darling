# AnnotationKit.framework Clean-Room Provenance

A minimal private framework: the annotation controller of a PDFKit document and its toolbar views. The control of
toolbar type 12 marks the text selected in a PDFView (highlight, underline, strikethrough) through PDFKit's public
annotation classes; no other tool does anything, and `AKAnnotation` is a stub.

| Fact | Rung | Source |
|---|---|---|
| The exported class and constant names | 5 | Import table of an application that links the framework (names only) |
| The selectors of `AKController` and `AKModelController` | 4, 5 | Messages received by a logging stand-in object of Darling's own |
| Method type encodings; the class of `modelController` and of its elements; one element per page; `currentPageIndex` follows the view | 4 | Values recorded through `-[PDFDocument akController]` on macOS 26.7.3, https://github.com/cristim/darling/actions/runs/51984602547 |
| A document has no controller before `+[PDFView EnableAnnotationKit]` or without a view; then the same one a second later, and still one after the view gave the document up | 4 | Recorded on macOS 26.7.3, https://github.com/cristim/darling/actions/runs/51979310697 |
| Toolbar views: classes, order, hidden state, which controls have a tool tip and an accessibility label, tags, target and action, segment widths, tracking mode, menu, which types answer `nil` or a new view | 4 | The same recording |
| Value of every string constant | GUESS | Its own name |
| `NSObject` as superclass of every class | GUESS | No source says otherwise |
| Frames | 4, deliberately different | Recorded (`{{0,0},{0,0}}`); Darling uses its own, because there are no images |
| Tool tips, accessibility labels and button titles | none | Darling's own wording |
| What a click does, one view per type and style | GUESS | Not recorded. Styles 1 to 3 were recorded for types 0 to 12 only |
| An application asks for `toolbarButtonItemOfType:12 style:0` once (in run 2, on the first of the two controllers it makes), and puts our control itself into its toolbar, with target, action, menu and entries still ours | 4, 5 | Row 33pl, 2027-01-01, run 2 (the request) and run 3 (the control): stock Preview on Darling with our own logging library |
| A choice from the menu sends the control's action too, after the entry's, with `selectedSegment` 1 | 4 | Row 33pl, 2027-01-01, run 3; Darling's NSSegmentedCell does it |
| The control's target is asked whether it responds to `validateMenuItem:` and `validateUserInterfaceItem:` (neither was sent: the answer was no). Darling's NSMenu sends the first | 4 | Row 33pl, 2027-01-01, run 3 |
| An annotation put into the page model changed nothing to be seen and did not mark the document as edited, so marks are not mirrored there | 4 | Row 33pl, 2027-01-01, run 3 |
| The control may come from another controller than the one of the document shown, so the view is looked up by window | inference | Two controllers were seen in run 2; no log shows which one has a document |
| The same words are not marked twice | GUESS | Darling's own |
| The menu's entries, their wording and the colours; the button repeats the last choice; nothing without a selection (no marking mode); the selection is cleared after marking | GUESS | Darling's own |
| One annotation per page, one quadrilateral per selected part of a line | choice | Darling's own; ISO 32000-1, 12.5.6.10 allows it. The order of the corners is one that Darling's PDFKit draws (`PDFAnnotationAppearance.m`) |
| The target ignores the control's action for the segment with the menu | public, GUESS | Apple's documentation of `NSSegmentedControl setMenu:forSegment:` says when the menu shows and that a segment with a menu and an action triggers on a click; it says nothing of the action after a choice |
| The transparent first button and the `NSButtonCell` of the plain control | GUESS | Only their place, class and values were recorded |
| Key-value observing of `currentPageIndex` | GUESS | Not recorded |
| `beginLogging:documentType:` and `setAuthor:` do nothing | GUESS | Darling has nothing for them to act on |
| `setAvailableHeadroom:` | 5 | The message an application sends the controller (stub log of a Darling run) |
| Its argument is a `CGFloat`; accepted, no effect | GUESS | As NSScreen's headroom values |

Of Preview, only the import table was read (names), and the log of our own library in the runs above; nothing was
disassembled, and no class dump or SDK header was read.
