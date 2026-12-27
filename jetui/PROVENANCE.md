# Where JetUI's names and behaviour come from

Apple publishes nothing about this private framework. No Apple binary was disassembled, dumped or listed.

## Names
From the import table of the macOS App Store application: mangled Swift names and C symbol names. Types,
signatures and argument labels are read from those names.

## Measured on a hosted Mac, by asking the runtime about names we already held
- Run 52181769277: which protocols are class-bound (only `JetTraitEnvironment` of the ones declared here,
  without a witness table, hence `@objc`), that no type declared here is generic, `JUMeasurements` is 32 bytes.

## Declarations that no imported name lists (forced by the signatures)
`JetTraitEnvironment` and its `traitCollection`, `CustomTextStyle`, `CustomLayout.Layout`'s constraint, the cases
of the two stack `Alignment` enums, `DisjointStack.EdgePosition.unanchored`, `JUUserInterfaceSizeClass`, the
properties and constructors of `JUTraitCollection`, the field names and order of `JUMeasurements`.

## INFERRED (our choices, not measured)
- `JUMeasurements` is a size, then first and last baseline, both measured from the top.
- Frames have their origin at the top left.
- `topMargin(from:)` and `bottomMargin(from:)` give the space that puts a baseline at the dimension's distance
  from the edge; the "estimated" forms take the baseline from the font. Stack edges aligned to a baseline, the
  first-baseline placement and `VerticalStackLayout` use the same rule.
- The default rounding rule is upwards. Content size is Large and the storefront is the current locale.
- Children without height (stacks) or width (rows) take no spacing.
- `AspectRatio.horizontalFraction` is horizontal / vertical, `verticalFraction` the inverse.
- `Pin` puts the first child right after the second, centred on it vertically.
- Raw values of the option sets, the value of `JUMeasuringSizeExpanded`, and the `UICTContentSizeCategory`
  strings (the names UIKit uses) for the content size constants.

## Test
`tests/jetui_layout.swift` lays out boxes against this module and checks the frames.
