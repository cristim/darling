# Where the facts come from

No Apple binary, SDK header or Swift interface was read.

| What | Source |
| --- | --- |
| The types, initializers and modifiers | Apple's public documentation, and the names that applications import |
| Which settings of `MKMapView` a style, a mode, a limit, a position, a marker or an annotation stands for, and what a map does when its state changes | macOS 26.7.3: a program that shows a `Map` in a window and reads the public properties of the `MKMapView` inside. The same program gives the same lines with these sources in place of Apple's framework. |
| `MapStylePicker` (Mac Catalyst) | Only its names, from the symbols that applications import. It is not documented. |

Marked GUESS in the source: the room at the sides of automatic framing, the size of the area around a map item, the look of
shapes without a style, that a shape is above the roads by default, that a style other than a color looks like the default,
and all of `MapStylePicker` but its names.
