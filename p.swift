//%% Plottable.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Plottable values: what a mark can be drawn from.

import Foundation
import SwiftUI

/// The form every plotted value is reduced to before it is placed on a scale.
enum Datum: Hashable {
    case number(Double)
    case date(Date)
    case category(String)

    var scalar: Double? {
        switch self {
        case .number(let v): return v
        case .date(let d): return d.timeIntervalSinceReferenceDate
        case .category: return nil
        }
    }

    var name: String {
        switch self {
        case .number(let v): return formatNumber(v)
        case .date(let d): return formatDate(d, step: 86400)
        case .category(let s): return s
        }
    }
}

func formatNumber(_ v: Double) -> String {
    if !v.isFinite { return "" }
    if v == v.rounded() && abs(v) < 1e12 { return groupDigits(String(Int(v))) }
    var s = String(format: "%.3f", v)
    while s.hasSuffix("0") { s.removeLast() }
    if s.hasSuffix(".") { s.removeLast() }
    return s
}

private func groupDigits(_ s: String) -> String {
    let negative = s.hasPrefix("-")
    let digits = negative ? String(s.dropFirst()) : s
    if digits.count <= 4 { return s }
    var out = ""
    for (i, c) in digits.enumerated() {
        if i > 0 && (digits.count - i) % 3 == 0 { out.append(",") }
        out.append(c)
    }
    return negative ? "-" + out : out
}

func formatDate(_ date: Date, step: Double) -> String {
    let f = DateFormatter()
    f.locale = Locale.current
    if step >= 360 * 86400 { f.dateFormat = "yyyy" }
    else if step >= 27 * 86400 { f.dateFormat = "MMM" }
    else if step >= 86400 { f.dateFormat = "MMM d" }
    else { f.dateFormat = "HH:mm" }
    return f.string(from: date)
}

public struct _PrimitivePlottableKind<Value> where Value: PrimitivePlottableProtocol {
    let encode: (Value) -> Datum
    let decode: (Datum) -> Value?
}

public protocol Plottable {
    associatedtype PrimitivePlottable: PrimitivePlottableProtocol
    var primitivePlottable: PrimitivePlottable { get }
    init?(primitivePlottable: PrimitivePlottable)
}

public protocol PrimitivePlottableProtocol: Plottable where Self == PrimitivePlottable {
    static var _primitivePlottableKind: _PrimitivePlottableKind<Self> { get }
}

extension PrimitivePlottableProtocol {
    public var primitivePlottable: Self { self }
    public init?(primitivePlottable: PrimitivePlottable) { self = primitivePlottable }
}

extension Plottable where Self: RawRepresentable, RawValue == String {
    public var primitivePlottable: String { rawValue }
    public init?(primitivePlottable: RawValue) { self.init(rawValue: primitivePlottable) }
}

func datum<P: Plottable>(_ value: P) -> Datum {
    P.PrimitivePlottable._primitivePlottableKind.encode(value.primitivePlottable)
}

func plottable<P: Plottable>(_ datum: Datum, as type: P.Type) -> P? {
    guard let primitive = P.PrimitivePlottable._primitivePlottableKind.decode(datum) else { return nil }
    return P(primitivePlottable: primitive)
}

extension Never: PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Never> {
        _PrimitivePlottableKind<Never>(encode: { value in switch value {} }, decode: { _ in nil })
    }
    public var primitivePlottable: Never { switch self {} }
    public init?(primitivePlottable: Never) { switch primitivePlottable {} }
    public typealias PrimitivePlottable = Never
}

extension Double: Plottable, PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Double> {
        _PrimitivePlottableKind<Double>(encode: { .number($0) }, decode: { $0.scalar })
    }
    public typealias PrimitivePlottable = Double
}

extension Float: PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Float> {
        _PrimitivePlottableKind<Float>(encode: { .number(Double($0)) }, decode: { $0.scalar.map { Float($0) } })
    }
    public typealias PrimitivePlottable = Float
}

extension String: Plottable, PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<String> {
        _PrimitivePlottableKind<String>(encode: { .category($0) }, decode: { $0.name })
    }
    public typealias PrimitivePlottable = String
}

extension Date: Plottable, PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Date> {
        _PrimitivePlottableKind<Date>(encode: { .date($0) }, decode: {
            if case .date(let d) = $0 { return d }
            return $0.scalar.map { Date(timeIntervalSinceReferenceDate: $0) }
        })
    }
    public typealias PrimitivePlottable = Date
}

extension Decimal: Plottable {
    public var primitivePlottable: Double { NSDecimalNumber(decimal: self).doubleValue }
    public init?(primitivePlottable: Double) { self.init(primitivePlottable) }
    public typealias PrimitivePlottable = Double
}

private func integerKind<T: FixedWidthInteger & PrimitivePlottableProtocol>(_: T.Type) -> _PrimitivePlottableKind<T> {
    _PrimitivePlottableKind<T>(encode: { .number(Double($0)) }, decode: { $0.scalar.flatMap { T(exactly: $0.rounded()) } })
}

extension Int: PrimitivePlottableProtocol {
    public var primitivePlottable: Int { self }
    public init?(primitivePlottable: Int) { self = primitivePlottable }
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Int> { integerKind(Int.self) }
    public typealias PrimitivePlottable = Int
}
extension Int8: PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Int8> { integerKind(Int8.self) }
    public typealias PrimitivePlottable = Int8
}
extension Int16: PrimitivePlottableProtocol {
    public var primitivePlottable: Int16 { self }
    public init?(primitivePlottable: Int16) { self = primitivePlottable }
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Int16> { integerKind(Int16.self) }
    public typealias PrimitivePlottable = Int16
}
extension Int32: PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Int32> { integerKind(Int32.self) }
    public typealias PrimitivePlottable = Int32
}
extension Int64: PrimitivePlottableProtocol {
    public var primitivePlottable: Int64 { self }
    public init?(primitivePlottable: Int64) { self = primitivePlottable }
    public static var _primitivePlottableKind: _PrimitivePlottableKind<Int64> { integerKind(Int64.self) }
    public typealias PrimitivePlottable = Int64
}
extension UInt: PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<UInt> { integerKind(UInt.self) }
    public typealias PrimitivePlottable = UInt
}
extension UInt8: PrimitivePlottableProtocol {
    public var primitivePlottable: UInt8 { self }
    public init?(primitivePlottable: UInt8) { self = primitivePlottable }
    public static var _primitivePlottableKind: _PrimitivePlottableKind<UInt8> { integerKind(UInt8.self) }
    public typealias PrimitivePlottable = UInt8
}
extension UInt16: PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<UInt16> { integerKind(UInt16.self) }
    public typealias PrimitivePlottable = UInt16
}
extension UInt32: PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<UInt32> { integerKind(UInt32.self) }
    public typealias PrimitivePlottable = UInt32
}
extension UInt64: PrimitivePlottableProtocol {
    public static var _primitivePlottableKind: _PrimitivePlottableKind<UInt64> { integerKind(UInt64.self) }
    public typealias PrimitivePlottable = UInt64
}

// MARK: - PlottableValue

public struct PlottableValue<Value> where Value: Plottable {
    var lower: Datum
    var upper: Datum?

    init(lower: Datum, upper: Datum? = nil) {
        self.lower = lower
        self.upper = upper
    }
}

extension PlottableValue {
    public static func value(_ labelKey: LocalizedStringKey, _ value: Value) -> PlottableValue<Value> {
        PlottableValue(lower: datum(value))
    }

    @_disfavoredOverload public static func value<S>(_ label: S, _ value: Value) -> PlottableValue<Value> where S: StringProtocol {
        PlottableValue(lower: datum(value))
    }

    public static func value(_ label: Text, _ value: Value) -> PlottableValue<Value> {
        PlottableValue(lower: datum(value))
    }
}

extension PlottableValue {
    public static func value(_ labelKey: LocalizedStringKey, _ range: Range<Value>) -> PlottableValue<Value> where Value: Comparable {
        PlottableValue(lower: datum(range.lowerBound), upper: datum(range.upperBound))
    }

    @_disfavoredOverload public static func value<S>(_ label: S, _ range: Range<Value>) -> PlottableValue<Value> where Value: Comparable, S: StringProtocol {
        PlottableValue(lower: datum(range.lowerBound), upper: datum(range.upperBound))
    }

    public static func value(_ label: Text, _ range: Range<Value>) -> PlottableValue<Value> where Value: Comparable {
        PlottableValue(lower: datum(range.lowerBound), upper: datum(range.upperBound))
    }
}

/// A date in a calendar unit stands for the whole unit: the mark covers it.
private func dateInterval(_ date: Date, unit: Calendar.Component, calendar: Calendar?) -> (Datum, Datum?) {
    guard let interval = (calendar ?? .autoupdatingCurrent).dateInterval(of: unit, for: date) else { return (.date(date), nil) }
    return (.date(interval.start), .date(interval.end))
}

extension PlottableValue {
    public static func value(_ labelKey: LocalizedStringKey, _ date: Date, unit: Calendar.Component, calendar: Calendar? = nil) -> PlottableValue<Value> where Value == Date {
        let i = dateInterval(date, unit: unit, calendar: calendar)
        return PlottableValue(lower: i.0, upper: i.1)
    }

    @_disfavoredOverload public static func value<S>(_ label: S, _ date: Date, unit: Calendar.Component, calendar: Calendar? = nil) -> PlottableValue<Value> where Value == Date, S: StringProtocol {
        let i = dateInterval(date, unit: unit, calendar: calendar)
        return PlottableValue(lower: i.0, upper: i.1)
    }

    public static func value(_ label: Text, _ date: Date, unit: Calendar.Component, calendar: Calendar? = nil) -> PlottableValue<Value> where Value == Date {
        let i = dateInterval(date, unit: unit, calendar: calendar)
        return PlottableValue(lower: i.0, upper: i.1)
    }
}
//%% Content.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Chart content: the protocol, the result builder and the modifiers. Content is turned into a flat list of marks, which the
// chart then places on its scales and draws.

import Foundation
import SwiftUI

public struct _ChartContentLayoutInputs {}
public struct _ChartContentRenderInputs {}
public struct _ChartContentRenderOutputs {}
public struct _ChartContentCollectInputs {}
public struct _ChartContentInputs {}
public struct _ChartContentOutputs {}
public struct _ChartContentCollectOutputs {
    var marks: [Mark]

    init(_ marks: [Mark] = []) { self.marks = marks }
}

@preconcurrency @MainActor public protocol ChartContent {
    associatedtype Body: ChartContent
    @ChartContentBuilder @preconcurrency @MainActor var body: Body { get }
    @preconcurrency @MainActor static func _layoutChartContent(_ content: Self, _ inputs: _ChartContentLayoutInputs)
    @preconcurrency @MainActor static func _renderChartContent(_ content: Self, _ inputs: _ChartContentRenderInputs) -> _ChartContentRenderOutputs
    @preconcurrency @MainActor static func _collectChartContent(content: Self, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs
    // Hooks into the view graph; this implementation draws from `_collectChartContent` and calls neither.
    nonisolated static func _makeChartContent(content: _GraphValue<Self>, inputs: _ChartContentInputs) -> _ChartContentOutputs
    nonisolated static func _chartContentCount(inputs: _ChartContentInputs) -> Int?
}

extension ChartContent {
    @preconcurrency @MainActor public static func _layoutChartContent(_ content: Self, _ inputs: _ChartContentLayoutInputs) {}
    @preconcurrency @MainActor public static func _renderChartContent(_ content: Self, _ inputs: _ChartContentRenderInputs) -> _ChartContentRenderOutputs {
        _ChartContentRenderOutputs()
    }
    @preconcurrency @MainActor public static func _collectChartContent(content: Self, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        if Body.self == Never.self { return _ChartContentCollectOutputs() }
        return Body._collectChartContent(content: content.body, inputs: inputs)
    }

    nonisolated public static func _makeChartContent(content: _GraphValue<Self>, inputs: _ChartContentInputs) -> _ChartContentOutputs {
        _ChartContentOutputs()
    }
    nonisolated public static func _chartContentCount(inputs: _ChartContentInputs) -> Int? { nil }

    @usableFromInline nonisolated internal static var conformanceToChartContent: UnsafeRawPointer {
        // An existential metatype is the type's metadata followed by the witness table.
        let existential: any ChartContent.Type = Self.self
        return unsafeBitCast(existential, to: (UnsafeRawPointer, UnsafeRawPointer).self).1
    }

    @MainActor var collectedMarks: [Mark] {
        Self._collectChartContent(content: self, inputs: _ChartContentCollectInputs()).marks
    }
}

extension Never: ChartContent {
    @preconcurrency @MainActor public static func _collectChartContent(content: Never, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        switch content {}
    }
}

/// The body of content that has no body of its own.
extension ChartContent where Body == Never {
    public var body: Never { fatalError("this chart content has no body") }
}

@MainActor private func marks<C: ChartContent>(of content: C) -> [Mark] {
    C._collectChartContent(content: content, inputs: _ChartContentCollectInputs()).marks
}

@MainActor private func marks(of content: any ChartContent) -> [Mark] {
    func open<C: ChartContent>(_ c: C) -> [Mark] { C._collectChartContent(content: c, inputs: _ChartContentCollectInputs()).marks }
    return open(content)
}

extension Optional: ChartContent where Wrapped: ChartContent {
    public var body: Never { fatalError("this chart content has no body") }
    public typealias Body = Never
    public static func _collectChartContent(content: Wrapped?, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        guard let wrapped = content else { return _ChartContentCollectOutputs() }
        return Wrapped._collectChartContent(content: wrapped, inputs: inputs)
    }
}

@frozen @usableFromInline internal struct BuilderEmpty {
    @inlinable internal init() {}
}

extension BuilderEmpty: ChartContent {
    @usableFromInline @MainActor internal var body: Never { fatalError("this chart content has no body") }
    @usableFromInline internal typealias Body = Never
    @usableFromInline static func _layoutChartContent(_: BuilderEmpty, _: _ChartContentLayoutInputs) {}
    @usableFromInline static func _renderChartContent(_: BuilderEmpty, _: _ChartContentRenderInputs) -> _ChartContentRenderOutputs {
        _ChartContentRenderOutputs()
    }
}

extension BuilderEmpty {
    @preconcurrency @MainActor public static func _collectChartContent(content: BuilderEmpty, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        _ChartContentCollectOutputs()
    }
}

@frozen public struct BuilderConditional<TrueContent, FalseContent> {
    @frozen @usableFromInline internal enum Storage {
        case trueContent(TrueContent)
        case falseContent(FalseContent)
    }

    @usableFromInline internal let storage: Storage

    @inlinable internal init(storage: Storage) {
        self.storage = storage
    }
}

extension BuilderConditional: ChartContent where TrueContent: ChartContent, FalseContent: ChartContent {
    public var body: Never { fatalError("this chart content has no body") }
    public typealias Body = Never
    public static func _collectChartContent(content: BuilderConditional<TrueContent, FalseContent>, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        switch content.storage {
        case .trueContent(let c): return TrueContent._collectChartContent(content: c, inputs: inputs)
        case .falseContent(let c): return FalseContent._collectChartContent(content: c, inputs: inputs)
        }
    }
}

@frozen @usableFromInline internal struct BuilderPair<T0, T1> {
    @usableFromInline internal let first: T0
    @usableFromInline internal let firstConformance: UnsafeRawPointer
    @usableFromInline internal let second: T1
    @usableFromInline internal let secondConformance: UnsafeRawPointer
}

extension BuilderPair: ChartContent where T0: ChartContent, T1: ChartContent {
    @inlinable nonisolated internal init(_ first: T0, _ second: T1) {
        self.first = first
        self.firstConformance = T0.conformanceToChartContent
        self.second = second
        self.secondConformance = T1.conformanceToChartContent
    }
    @usableFromInline internal var body: Never { fatalError("this chart content has no body") }
    @usableFromInline internal typealias Body = Never
}

extension BuilderPair where T0: ChartContent, T1: ChartContent {
    @usableFromInline @preconcurrency @MainActor internal static func _collectChartContent(content: BuilderPair<T0, T1>, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        _ChartContentCollectOutputs(marks(of: content.first) + marks(of: content.second))
    }
}

@frozen @usableFromInline internal struct BuilderTuple<each T> {
    @usableFromInline internal var elements: (repeat each T)

    @inlinable internal init(elements: (repeat each T)) {
        self.elements = elements
    }
}

extension BuilderTuple: ChartContent where repeat each T: ChartContent {
    @usableFromInline internal var body: Never { fatalError("this chart content has no body") }
    @usableFromInline internal typealias Body = Never
    @usableFromInline @preconcurrency @MainActor static func _collectChartContent(content: BuilderTuple<repeat each T>, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        var all: [Mark] = []
        repeat all += marks(of: each content.elements)
        return _ChartContentCollectOutputs(all)
    }
}

@frozen public struct AnyChartContent {
    @usableFromInline internal let storage: any ChartContent

    @inlinable public init(_ content: any ChartContent) {
        self.storage = content
    }

    @inlinable public init(erasing content: some ChartContent) {
        self.init(content)
    }

    public static func _layoutChartContent(_ content: AnyChartContent, _ inputs: _ChartContentLayoutInputs) {}
    public static func _renderChartContent(_ content: AnyChartContent, _ inputs: _ChartContentRenderInputs) -> _ChartContentRenderOutputs {
        _ChartContentRenderOutputs()
    }
    public typealias Body = Never
}

extension AnyChartContent: ChartContent {
    public static func _collectChartContent(content: AnyChartContent, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        _ChartContentCollectOutputs(marks(of: content.storage))
    }
}

@resultBuilder public struct ChartContentBuilder {
    public static func buildBlock() -> some ChartContent {
        BuilderEmpty()
    }

    public static func buildPartialBlock<Content: ChartContent>(first content: Content) -> Content {
        content
    }

    public static func buildPartialBlock<C0: ChartContent, C1: ChartContent>(accumulated: C0, next: C1) -> some ChartContent {
        BuilderPair(accumulated, next)
    }

    public static func buildBlock<Content: ChartContent>(_ content: Content) -> Content {
        content
    }

    public static func buildBlock<each Content: ChartContent>(_ content: repeat each Content) -> some ChartContent {
        BuilderTuple(elements: (repeat each content))
    }

    public static func buildOptional<Content: ChartContent>(_ content: Content?) -> Content? {
        content
    }

    public static func buildEither<C1: ChartContent, C2: ChartContent>(first: C1) -> BuilderConditional<C1, C2> {
        .init(storage: .trueContent(first))
    }

    public static func buildEither<C1: ChartContent, C2: ChartContent>(second: C2) -> BuilderConditional<C1, C2> {
        .init(storage: .falseContent(second))
    }

    public static func buildLimitedAvailability(_ content: some ChartContent) -> AnyChartContent {
        AnyChartContent(content)
    }

    public static func buildExpression<Content: ChartContent>(_ content: Content) -> Content {
        content
    }
}

// MARK: - ForEach

extension ForEach: ChartContent where Content: ChartContent {
    public var body: Never { fatalError("this chart content has no body") }
    public typealias Body = Never
    public static func _collectChartContent(content: ForEach<Data, ID, Content>, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        var all: [Mark] = []
        for element in content.data { all += marks(of: content.content(element)) }
        return _ChartContentCollectOutputs(all)
    }
}

extension ForEach where ID == Data.Element.ID, Content: ChartContent, Data.Element: Identifiable {
    public init(_ data: Data, @ChartContentBuilder content: @escaping (Data.Element) -> Content) {
        self.init(data, idGenerator: .keyPath(\Data.Element.id), content: content)
    }
}

extension ForEach where Content: ChartContent {
    public init(_ data: Data, id: KeyPath<Data.Element, ID>, @ChartContentBuilder content: @escaping (Data.Element) -> Content) {
        self.init(data, idGenerator: .keyPath(id), content: content)
    }
}

// MARK: - Modifiers

/// Content with a change applied to each of its marks.
struct ModifiedMarks<Content: ChartContent> {
    let content: Content
    let change: (inout Mark) -> Void
}

extension ModifiedMarks: ChartContent {
    var body: Never { fatalError("this chart content has no body") }

    static func _collectChartContent(content: ModifiedMarks<Content>, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        var all = marks(of: content.content)
        for i in all.indices { content.change(&all[i]) }
        return _ChartContentCollectOutputs(all)
    }
}

extension ChartContent {
    nonisolated func changing(_ change: @escaping (inout Mark) -> Void) -> ModifiedMarks<Self> {
        ModifiedMarks(content: self, change: change)
    }
}

extension ChartContent {
    nonisolated public func foregroundStyle<S>(_ style: S) -> some ChartContent where S: ShapeStyle {
        let erased = AnyShapeStyle(style)
        return changing { $0.style = erased; $0.styleKey = nil }
    }

    nonisolated public func foregroundStyle<D>(by value: PlottableValue<D>) -> some ChartContent where D: Plottable {
        changing { $0.styleKey = value.lower; $0.style = nil }
    }

    nonisolated public func opacity(_ value: Double) -> some ChartContent {
        changing { $0.opacity *= value }
    }

    nonisolated public func cornerRadius(_ radius: CGFloat, style: RoundedCornerStyle = .continuous) -> some ChartContent {
        changing { $0.cornerRadius = radius }
    }

    nonisolated public func interpolationMethod(_ method: InterpolationMethod) -> some ChartContent {
        changing { $0.interpolation = method }
    }

    nonisolated public func lineStyle(_ style: StrokeStyle) -> some ChartContent {
        changing { $0.lineStyle = style }
    }

    nonisolated public func lineStyle<D>(by value: PlottableValue<D>) -> some ChartContent where D: Plottable {
        changing { $0.lineStyleKey = value.lower.name; if $0.styleKey == nil && $0.series == nil { $0.series = value.lower.name } }
    }

    nonisolated public func position<P>(by value: PlottableValue<P>, axis: Axis? = nil, span: MarkDimension = .automatic) -> some ChartContent where P: Plottable {
        changing { $0.positionKey = value.lower.name }
    }

    nonisolated public func symbol<S>(_ symbol: S) -> some ChartContent where S: ChartSymbolShape {
        let erased = AnyChartSymbolShape(symbol)
        return changing { $0.symbol = erased; $0.showsSymbol = true }
    }

    nonisolated public func symbol<D>(by value: PlottableValue<D>) -> some ChartContent where D: Plottable {
        changing { $0.symbolKey = value.lower.name; $0.showsSymbol = true }
    }

    nonisolated public func symbol<V>(@ViewBuilder symbol: () -> V) -> some ChartContent where V: View {
        let view = AnyView(symbol())
        return changing { $0.symbolView = view; $0.showsSymbol = true }
    }

    nonisolated public func symbolSize(_ area: CGFloat) -> some ChartContent {
        changing { $0.symbolArea = area }
    }

    nonisolated public func symbolSize(_ size: CGSize) -> some ChartContent {
        changing { $0.symbolArea = size.width * size.height }
    }

    nonisolated public func offset(x: CGFloat = 0, y: CGFloat = 0) -> some ChartContent {
        changing { $0.offset.width += x; $0.offset.height += y }
    }

    nonisolated public func offset(_ value: CGSize) -> some ChartContent {
        changing { $0.offset.width += value.width; $0.offset.height += value.height }
    }

    nonisolated public func zIndex(_ value: Double) -> some ChartContent {
        changing { $0.zIndex = value }
    }

    nonisolated public func annotation<C>(position: AnnotationPosition = .automatic, alignment: Alignment = .center, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) -> some ChartContent where C: View {
        let view = AnyView(content())
        return changing { $0.annotations.append(Annotation(position: position, spacing: spacing, view: view)) }
    }

    nonisolated public func accessibilityLabel<S>(_ label: S) -> some ChartContent where S: StringProtocol { changing { _ in } }
    nonisolated public func accessibilityLabel(_ labelKey: LocalizedStringKey) -> some ChartContent { changing { _ in } }
    nonisolated public func accessibilityLabel(_ label: Text) -> some ChartContent { changing { _ in } }
    nonisolated public func accessibilityValue<S>(_ value: S) -> some ChartContent where S: StringProtocol { changing { _ in } }
    nonisolated public func accessibilityValue(_ valueKey: LocalizedStringKey) -> some ChartContent { changing { _ in } }
    nonisolated public func accessibilityValue(_ valueDescription: Text) -> some ChartContent { changing { _ in } }
    nonisolated public func accessibilityHidden(_ hidden: Bool) -> some ChartContent { changing { _ in } }
    nonisolated public func accessibilityIdentifier(_ identifier: String) -> some ChartContent { changing { _ in } }
}

public struct AnnotationPosition: Equatable {
    let edge: Int

    public static let automatic = AnnotationPosition(edge: 0)
    public static let overlay = AnnotationPosition(edge: 1)
    public static let top = AnnotationPosition(edge: 2)
    public static let bottom = AnnotationPosition(edge: 3)
    public static let leading = AnnotationPosition(edge: 4)
    public static let trailing = AnnotationPosition(edge: 5)
    public static let topLeading = AnnotationPosition(edge: 6)
    public static let topTrailing = AnnotationPosition(edge: 7)
    public static let bottomLeading = AnnotationPosition(edge: 8)
    public static let bottomTrailing = AnnotationPosition(edge: 9)
}
//%% ContentEffects.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Modifiers of chart content that change how a mark is drawn after it is placed.

import Foundation
import SwiftUI

/// The marks of one `compositingLayer` call, which are drawn together and styled as one view.
final class MarkGroup {
    let apply: (AnyView) -> AnyView

    init(_ apply: @escaping (AnyView) -> AnyView) { self.apply = apply }
}

struct MarkShadow {
    var color: Color
    var radius: CGFloat
    var x: CGFloat
    var y: CGFloat
}

extension ChartContent {
    nonisolated public func offset(x: CGFloat = 0, yStart: CGFloat = 0, yEnd: CGFloat = 0) -> some ChartContent {
        changing { $0.offset.width += x; $0.startOffset += yStart; $0.endOffset += yEnd }
    }

    nonisolated public func shadow(color: Color = Color(.sRGBLinear, white: 0, opacity: 0.33), radius: CGFloat, x: CGFloat = 0, y: CGFloat = 0) -> some ChartContent {
        changing { $0.shadow = MarkShadow(color: color, radius: radius, x: x, y: y) }
    }

    nonisolated public func blendMode(_ blendMode: BlendMode) -> some ChartContent {
        changing { $0.blendMode = blendMode }
    }

    nonisolated public func mask<C>(@ChartContentBuilder content: () -> C) -> some ChartContent where C: ChartContent {
        let mask = content()
        return changing { mark in mark.mask = MainActor.assumeIsolated { mask.collectedMarks } }
    }

    nonisolated public func clipShape(_ shape: some Shape, style: FillStyle = FillStyle()) -> some ChartContent {
        changing { $0.clip = (path: { shape.path(in: $0) }, style: style) }
    }

    @preconcurrency @MainActor public func compositingLayer<V>(@ViewBuilder style: (PlaceholderContentView<Self>) -> V) -> some ChartContent where V: View {
        let modifier = PlaceholderContentView<Self>.withPlaceholderContent(result: style)
        let group = MarkGroup { AnyView($0.modifier(modifier)) }
        return changing { $0.groups.append(group) }
    }

    nonisolated public func alignsMarkStylesWithPlotArea(_ aligns: Bool = true) -> some ChartContent {
        changing { $0.alignsStyleWithPlot = aligns }
    }
}
//%% Overflow.swift
// Copyright (C) 2026 Lubos Dolezel
//
// How an annotation that would leave the chart or the plot is moved back.

import Foundation
import SwiftUI

/// Only what apps need to run is here: fitting to the plot, and leaving the annotation where it is.
public struct AnnotationOverflowResolution: Sendable {
    public struct Boundary: Sendable {
        public static var plot: Boundary { Boundary() }
    }

    public struct Strategy: Sendable {
        /// nil leaves the annotation where its position puts it.
        let boundary: Boundary?

        public static func fit(to boundary: Boundary) -> Strategy { Strategy(boundary: boundary) }
    }

    let x: Strategy
    let y: Strategy

    public init(x: Strategy, y: Strategy) {
        self.x = x
        self.y = y
    }

    /// QUIRK: an annotation above its bar is not moved by default (black-box observation on macOS 26.7.3 (tier 2),
    /// swiftui_gui_charts_marks).
    public static var automatic: AnnotationOverflowResolution { .init(x: Strategy(boundary: nil), y: Strategy(boundary: nil)) }
}

extension ChartContent {
    nonisolated public func annotation<C>(position: AnnotationPosition = .automatic, alignment: Alignment = .center, spacing: CGFloat? = nil, overflowResolution: AnnotationOverflowResolution, @ViewBuilder content: () -> C) -> some ChartContent where C: View {
        let view = AnyView(content())
        return changing { $0.annotations.append(Annotation(position: position, spacing: spacing, overflow: overflowResolution, view: view)) }
    }
}

/// The leading edge of something of the given length whose middle is wanted at `middle`, kept within `bounds` when fitted.
private func edge(_ middle: CGFloat, _ length: CGFloat, within bounds: ClosedRange<CGFloat>?) -> CGFloat {
    let start = middle - length / 2
    guard let bounds else { return start }
    return max(bounds.lowerBound, min(start, bounds.upperBound - length))
}

/// An annotation placed in the chart; its size is only known to the alignment guides.
struct PlacedAnnotation: View {
    let annotation: Annotation
    let center: CGPoint
    let plot: CGRect
    let size: CGSize

    var body: some View {
        let horizontal = annotation.overflow.x.boundary.map { _ in plot.minX...plot.maxX }
        let vertical = annotation.overflow.y.boundary.map { _ in plot.minY...plot.maxY }
        annotation.view.fixedSize()
            .alignmentGuide(.leading) { -edge(center.x, $0.width, within: horizontal) }
            .alignmentGuide(.top) { -edge(center.y, $0.height, within: vertical) }
            .frame(width: size.width, height: size.height, alignment: .topLeading)
    }
}
//%% Scrolling.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Scrolling: a scrollable chart shows a window of the x domain. Only a click-drag scrolls it, not a wheel or trackpad.

import Foundation
import SwiftUI

/// The `chartScrollPosition` binding: the value at the leading edge of the window.
/// GUESS: a binding that does not take the new value, such as `.constant`, holds the window where it says.
struct ScrollBinding {
    let read: @MainActor () -> Datum
    let write: @MainActor (Datum) -> Void
}

/// What the chart view keeps of a scroll, and hands to the drawing.
struct ScrollState {
    /// Where the window was left, when no binding says where it is.
    var position: Binding<Datum?>
    /// The leading edge when the current drag began.
    var dragOrigin: Binding<Double?>
}

/// The part of the domain that is shown: numbers and seconds, or a count of categories.
struct ScrollWindow {
    var leading: Double
    var span: Double
}

extension PositionScale {
    private func datum(at leading: Double) -> Datum? {
        switch kind {
        case .band(let values):
            return values.indices.contains(Int(leading.rounded())) ? values[Int(leading.rounded())] : nil
        case .continuous:
            return isDate ? .date(Date(timeIntervalSinceReferenceDate: leading)) : .number(leading)
        }
    }

    /// Narrows the scale to `length` of the domain from `start`, without leaving the domain.
    /// QUIRK: the visible domain applies only to a scrollable chart, and a position past the end shows the last window
    /// (black-box observation on macOS 26.7.3 (tier 2), swiftui_gui_charts_marks).
    /// GUESS: a scrollable chart with no visible domain shows all of it; macOS shows a part, of a length it chooses.
    mutating func show(_ length: Double, from start: Datum?) {
        guard length > 0 else { return }
        switch kind {
        case .band(let values):
            // Not Int(length) first: that traps for infinite and huge lengths.
            let count = length < Double(values.count) ? max(1, Int(length)) : values.count
            let index = start.flatMap { values.firstIndex(of: $0) } ?? 0
            let first = min(index, values.count - count)
            firstShown = CGFloat(first)
            shownCount = count
            window = ScrollWindow(leading: Double(first), span: Double(count))
        case .continuous(let lower, let upper, let transform):
            guard upper > lower else { return }
            let span = min(length, upper - lower)
            let leading = max(lower, min(start?.scalar ?? lower, upper - span))
            kind = .continuous(lower: leading, upper: leading + span, transform: transform)
            window = ScrollWindow(leading: leading, span: span)
            domain = lower...upper
        }
    }

    /// The value the window starts at after a drag of `translation` points from where it started at `origin`.
    func dragged(from origin: Double, by translation: CGFloat) -> Datum? {
        guard let window, length > 0 else { return nil }
        var leading = origin - Double(translation / length) * window.span
        switch kind {
        case .band(let values): leading = max(0, min(leading, Double(values.count) - window.span))
        case .continuous: if let domain { leading = max(domain.lowerBound, min(leading, domain.upperBound - window.span)) }
        }
        return datum(at: leading)
    }
}

extension View {
    public func chartScrollableAxes(_ axes: Axis.Set) -> some View {
        chart { $0.scrollableAxes = axes }
    }

    public func chartXVisibleDomain<P>(length: P) -> some View where P: Plottable, P: Numeric {
        let length = datum(length).scalar
        return chart { $0.visibleX = length }
    }

    public func chartScrollPosition<P>(x: Binding<P>) -> some View where P: Plottable {
        chart {
            $0.scrollX = ScrollBinding(read: { datum(x.wrappedValue) },
                                       write: { if let value = plottable($0, as: P.self) { x.wrappedValue = value } })
        }
    }
}
//%% Plots.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Plot, and the plot of a whole collection of rules.

import Foundation
import SwiftUI

public struct Plot<Content> where Content: ChartContent {
    let content: Content

    nonisolated public init(@ChartContentBuilder content: () -> Content) {
        self.content = content()
    }
}

extension Plot: ChartContent {
    public var body: Never { fatalError("this chart content has no body") }
    public typealias Body = Never
    public static func _collectChartContent(content: Plot<Content>, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        Content._collectChartContent(content: content.content, inputs: inputs)
    }
}
extension Plot: @unchecked Sendable {}

/// The property of each element of a collection that a mark is drawn from.
public struct PlottableProjection<DataElement, DataValue> where DataValue: Plottable {
    let path: KeyPath<DataElement, DataValue>

    public static func value(_ labelKey: LocalizedStringKey, _ value: KeyPath<DataElement, DataValue>) -> PlottableProjection<DataElement, DataValue> {
        PlottableProjection(path: value)
    }

    func datum(of element: DataElement) -> Datum { Charts.datum(element[keyPath: path]) }
}

public struct VectorizedRulePlotContent<Data> where Data: RandomAccessCollection {
    let data: Data
    let mark: (Data.Element) -> Mark
}

extension VectorizedRulePlotContent: ChartContent {
    public var body: Never { fatalError("this chart content has no body") }
    public typealias Body = Never
    public static func _collectChartContent(content: VectorizedRulePlotContent<Data>, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        _ChartContentCollectOutputs(content.data.map(content.mark))
    }
}
extension VectorizedRulePlotContent: @unchecked Sendable {}

public struct RulePlot<Content> {
    let content: Content
}

extension RulePlot: ChartContent where Content: ChartContent {
    public var body: Never { fatalError("this chart content has no body") }
    public typealias Body = Never
    public static func _collectChartContent(content: RulePlot<Content>, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs {
        Content._collectChartContent(content: content.content, inputs: inputs)
    }
}

extension RulePlot {
    nonisolated public init<Data, Y, X>(_ data: Data, x: PlottableProjection<Data.Element, X>, yStart: PlottableProjection<Data.Element, Y>,
                                        yEnd: PlottableProjection<Data.Element, Y>)
        where Content == VectorizedRulePlotContent<Data>, Data: RandomAccessCollection, Y: Plottable, X: Plottable {
        content = VectorizedRulePlotContent(data: data) { element in
            var mark = Mark(.rule)
            mark.x = x.datum(of: element)
            mark.y = yStart.datum(of: element)
            mark.yEnd = yEnd.datum(of: element)
            return mark
        }
    }
}
//%% Marks.swift
// Copyright (C) 2026 Lubos Dolezel
//
// The marks and the values that shape them.

import Foundation
import SwiftUI

struct Annotation {
    var position: AnnotationPosition
    var spacing: CGFloat?
    var overflow = AnnotationOverflowResolution.automatic
    var view: AnyView
}

/// One mark of a chart, before scales are applied.
struct Mark {
    enum Kind: Hashable { case bar, line, point, area, rule, rectangle, sector }

    var kind: Kind
    var x: Datum?
    var xEnd: Datum?
    var y: Datum?
    var yEnd: Datum?
    var angle: Double?
    /// Plot-relative bounds given in points; nil is the edge of the plot.
    var fixedXStart: CGFloat?
    var fixedXEnd: CGFloat?
    var fixedYStart: CGFloat?
    var fixedYEnd: CGFloat?
    var series: String?
    var width: MarkDimension = .automatic
    var height: MarkDimension = .automatic
    var stacking: MarkStackingMethod = .standard
    var style: AnyShapeStyle?
    var styleKey: Datum?
    var positionKey: String?
    var lineStyleKey: String?
    var lineStyle: StrokeStyle?
    var interpolation: InterpolationMethod = .linear
    var symbol: AnyChartSymbolShape?
    var symbolKey: String?
    var symbolView: AnyView?
    var showsSymbol = false
    var symbolArea: CGFloat?
    var cornerRadius: CGFloat = 0
    var opacity: Double = 1
    var offset = CGSize.zero
    var zIndex: Double = 0
    var annotations: [Annotation] = []
    var innerRadius: MarkDimension = .automatic
    var outerRadius: MarkDimension = .automatic
    var angularInset: CGFloat = 0
    var startOffset: CGFloat = 0
    var endOffset: CGFloat = 0
    var shadow: MarkShadow?
    var blendMode: BlendMode?
    var mask: [Mark]?
    var clip: (path: (CGRect) -> Path, style: FillStyle)?
    /// Innermost first.
    var groups: [MarkGroup] = []
    var alignsStyleWithPlot = false

    init(_ kind: Kind) { self.kind = kind }
}

/// Sets a value and, for a range or a date unit, its end.
private func assign<V>(_ value: PlottableValue<V>, _ lower: inout Datum?, _ upper: inout Datum?) {
    lower = value.lower
    upper = value.upper
}

private func seriesName<V>(_ value: PlottableValue<V>) -> String { value.lower.name }

private func leaf(_ mark: Mark) -> _ChartContentCollectOutputs { _ChartContentCollectOutputs([mark]) }

// MARK: - BarMark

public struct BarMark {
    var mark = Mark(.bar)

    public init<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>, width: MarkDimension = .automatic, height: MarkDimension = .automatic, stacking: MarkStackingMethod = .standard) where X: Plottable, Y: Plottable {
        assign(x, &mark.x, &mark.xEnd)
        assign(y, &mark.y, &mark.yEnd)
        mark.width = width; mark.height = height; mark.stacking = stacking
    }

    public init<X>(x: PlottableValue<X>, yStart: CGFloat? = nil, yEnd: CGFloat? = nil, width: MarkDimension = .automatic, stacking: MarkStackingMethod = .standard) where X: Plottable {
        assign(x, &mark.x, &mark.xEnd)
        mark.fixedYStart = yStart; mark.fixedYEnd = yEnd; mark.width = width; mark.stacking = stacking
    }

    public init<Y>(xStart: CGFloat? = nil, xEnd: CGFloat? = nil, y: PlottableValue<Y>, height: MarkDimension = .automatic, stacking: MarkStackingMethod = .standard) where Y: Plottable {
        assign(y, &mark.y, &mark.yEnd)
        mark.fixedXStart = xStart; mark.fixedXEnd = xEnd; mark.height = height; mark.stacking = stacking
    }

    public init<X, Y>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, y: PlottableValue<Y>, height: MarkDimension = .automatic) where X: Plottable, Y: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower
        assign(y, &mark.y, &mark.yEnd)
        mark.height = height; mark.stacking = .unstacked
    }

    public init<X>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, yStart: CGFloat? = nil, yEnd: CGFloat? = nil) where X: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower
        mark.fixedYStart = yStart; mark.fixedYEnd = yEnd; mark.stacking = .unstacked
    }

    public init<X, Y>(x: PlottableValue<X>, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>, width: MarkDimension = .automatic) where X: Plottable, Y: Plottable {
        assign(x, &mark.x, &mark.xEnd)
        mark.y = yStart.lower; mark.yEnd = yEnd.lower
        mark.width = width; mark.stacking = .unstacked
    }

    public init<Y>(xStart: CGFloat? = nil, xEnd: CGFloat? = nil, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>) where Y: Plottable {
        mark.y = yStart.lower; mark.yEnd = yEnd.lower
        mark.fixedXStart = xStart; mark.fixedXEnd = xEnd; mark.stacking = .unstacked
    }

    public typealias Body = Never
}

extension BarMark: ChartContent {
    public static func _collectChartContent(content: BarMark, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs { leaf(content.mark) }
}
extension BarMark: @unchecked Sendable {}

// MARK: - LineMark

public struct LineMark {
    var mark = Mark(.line)

    public init<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>) where X: Plottable, Y: Plottable {
        mark.x = x.lower; mark.y = y.lower
    }

    public init<X, Y, S>(x: PlottableValue<X>, y: PlottableValue<Y>, series: PlottableValue<S>) where X: Plottable, Y: Plottable, S: Plottable {
        mark.x = x.lower; mark.y = y.lower; mark.series = seriesName(series)
    }

    public typealias Body = Never
}

extension LineMark: ChartContent {
    public static func _collectChartContent(content: LineMark, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs { leaf(content.mark) }
}
extension LineMark: @unchecked Sendable {}

// MARK: - PointMark

public struct PointMark {
    var mark = Mark(.point)

    public init<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>) where X: Plottable, Y: Plottable {
        mark.x = x.lower; mark.y = y.lower
    }

    public init<X>(x: PlottableValue<X>, y: CGFloat? = nil) where X: Plottable {
        mark.x = x.lower; mark.fixedYStart = y
    }

    public init<Y>(x: CGFloat? = nil, y: PlottableValue<Y>) where Y: Plottable {
        mark.fixedXStart = x; mark.y = y.lower
    }

    public typealias Body = Never
}

extension PointMark: ChartContent {
    public static func _collectChartContent(content: PointMark, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs { leaf(content.mark) }
}
extension PointMark: @unchecked Sendable {}

// MARK: - AreaMark

public struct AreaMark {
    var mark = Mark(.area)

    public init<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>, stacking: MarkStackingMethod = .standard) where X: Plottable, Y: Plottable {
        mark.x = x.lower; mark.y = y.lower; mark.stacking = stacking
    }

    public init<X, Y>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, y: PlottableValue<Y>) where X: Plottable, Y: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower; mark.y = y.lower; mark.stacking = .unstacked
    }

    public init<X, Y>(x: PlottableValue<X>, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>) where X: Plottable, Y: Plottable {
        mark.x = x.lower; mark.y = yStart.lower; mark.yEnd = yEnd.lower; mark.stacking = .unstacked
    }

    public init<X, Y, S>(x: PlottableValue<X>, y: PlottableValue<Y>, series: PlottableValue<S>, stacking: MarkStackingMethod = .standard) where X: Plottable, Y: Plottable, S: Plottable {
        mark.x = x.lower; mark.y = y.lower; mark.series = seriesName(series); mark.stacking = stacking
    }

    public init<X, Y, S>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, y: PlottableValue<Y>, series: PlottableValue<S>) where X: Plottable, Y: Plottable, S: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower; mark.y = y.lower; mark.series = seriesName(series); mark.stacking = .unstacked
    }

    public init<X, Y, S>(x: PlottableValue<X>, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>, series: PlottableValue<S>) where X: Plottable, Y: Plottable, S: Plottable {
        mark.x = x.lower; mark.y = yStart.lower; mark.yEnd = yEnd.lower; mark.series = seriesName(series); mark.stacking = .unstacked
    }

    public typealias Body = Never
}

extension AreaMark: ChartContent {
    public static func _collectChartContent(content: AreaMark, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs { leaf(content.mark) }
}
extension AreaMark: @unchecked Sendable {}

// MARK: - RectangleMark

public struct RectangleMark {
    var mark = Mark(.rectangle)

    public init<X, Y>(x: PlottableValue<X>, y: PlottableValue<Y>, width: MarkDimension = .automatic, height: MarkDimension = .automatic) where X: Plottable, Y: Plottable {
        assign(x, &mark.x, &mark.xEnd)
        assign(y, &mark.y, &mark.yEnd)
        mark.width = width; mark.height = height
    }

    public init<X>(x: PlottableValue<X>, yStart: CGFloat? = nil, yEnd: CGFloat? = nil, width: MarkDimension = .automatic) where X: Plottable {
        assign(x, &mark.x, &mark.xEnd)
        mark.fixedYStart = yStart; mark.fixedYEnd = yEnd; mark.width = width
    }

    public init<Y>(xStart: CGFloat? = nil, xEnd: CGFloat? = nil, y: PlottableValue<Y>, height: MarkDimension = .automatic) where Y: Plottable {
        assign(y, &mark.y, &mark.yEnd)
        mark.fixedXStart = xStart; mark.fixedXEnd = xEnd; mark.height = height
    }

    public init<X, Y>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, y: PlottableValue<Y>, height: MarkDimension = .automatic) where X: Plottable, Y: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower
        assign(y, &mark.y, &mark.yEnd)
        mark.height = height
    }

    public init<X>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, yStart: CGFloat? = nil, yEnd: CGFloat? = nil) where X: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower
        mark.fixedYStart = yStart; mark.fixedYEnd = yEnd
    }

    public init<X, Y>(x: PlottableValue<X>, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>, width: MarkDimension = .automatic) where X: Plottable, Y: Plottable {
        assign(x, &mark.x, &mark.xEnd)
        mark.y = yStart.lower; mark.yEnd = yEnd.lower; mark.width = width
    }

    public init<Y>(xStart: CGFloat? = nil, xEnd: CGFloat? = nil, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>) where Y: Plottable {
        mark.y = yStart.lower; mark.yEnd = yEnd.lower
        mark.fixedXStart = xStart; mark.fixedXEnd = xEnd
    }

    public init<X, Y>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>) where X: Plottable, Y: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower; mark.y = yStart.lower; mark.yEnd = yEnd.lower
    }

    public init(xStart: CGFloat? = nil, xEnd: CGFloat? = nil, yStart: CGFloat? = nil, yEnd: CGFloat? = nil) {
        mark.fixedXStart = xStart; mark.fixedXEnd = xEnd; mark.fixedYStart = yStart; mark.fixedYEnd = yEnd
    }

    public typealias Body = Never
}

extension RectangleMark: ChartContent {
    public static func _collectChartContent(content: RectangleMark, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs { leaf(content.mark) }
}
extension RectangleMark: @unchecked Sendable {}

// MARK: - RuleMark

public struct RuleMark {
    var mark = Mark(.rule)

    public init<Y>(xStart: CGFloat? = nil, xEnd: CGFloat? = nil, y: PlottableValue<Y>) where Y: Plottable {
        mark.y = y.lower; mark.fixedXStart = xStart; mark.fixedXEnd = xEnd
    }

    public init<X, Y>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, y: PlottableValue<Y>) where X: Plottable, Y: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower; mark.y = y.lower
    }

    public init<X>(xStart: PlottableValue<X>, xEnd: PlottableValue<X>, y: CGFloat? = nil) where X: Plottable {
        mark.x = xStart.lower; mark.xEnd = xEnd.lower; mark.fixedYStart = y
    }

    public init<X>(x: PlottableValue<X>, yStart: CGFloat? = nil, yEnd: CGFloat? = nil) where X: Plottable {
        mark.x = x.lower; mark.fixedYStart = yStart; mark.fixedYEnd = yEnd
    }

    public init<X, Y>(x: PlottableValue<X>, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>) where X: Plottable, Y: Plottable {
        mark.x = x.lower; mark.y = yStart.lower; mark.yEnd = yEnd.lower
    }

    public init<Y>(x: CGFloat? = nil, yStart: PlottableValue<Y>, yEnd: PlottableValue<Y>) where Y: Plottable {
        mark.fixedXStart = x; mark.y = yStart.lower; mark.yEnd = yEnd.lower
    }

    public typealias Body = Never
}

extension RuleMark: ChartContent {
    public static func _collectChartContent(content: RuleMark, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs { leaf(content.mark) }
}
extension RuleMark: @unchecked Sendable {}

// MARK: - SectorMark

public struct SectorMark {
    var mark = Mark(.sector)

    public init(angle: PlottableValue<some Plottable>, innerRadius: MarkDimension = .automatic, outerRadius: MarkDimension = .automatic, angularInset: CGFloat? = nil) {
        mark.angle = angle.lower.scalar ?? 0
        mark.innerRadius = innerRadius; mark.outerRadius = outerRadius; mark.angularInset = angularInset ?? 0
    }

    public typealias Body = Never
}

extension SectorMark: ChartContent {
    public static func _collectChartContent(content: SectorMark, inputs: _ChartContentCollectInputs) -> _ChartContentCollectOutputs { leaf(content.mark) }
}
extension SectorMark: @unchecked Sendable {}

// MARK: - Shaping values

@frozen public struct MarkStackingMethod: Equatable {
    @usableFromInline internal let storage: Storage

    @frozen @usableFromInline internal enum Storage: Hashable {
        case standard
        case normalized
        case center
        case unstacked
    }

    @inlinable internal init(_ storage: Storage) {
        self.storage = storage
    }

    @inlinable public static var standard: MarkStackingMethod { .init(.standard) }
    @inlinable public static var normalized: MarkStackingMethod { .init(.normalized) }
    @inlinable public static var center: MarkStackingMethod { .init(.center) }
    @inlinable public static var unstacked: MarkStackingMethod { .init(.unstacked) }
}

extension MarkStackingMethod: CustomStringConvertible {
    public var description: String { String(describing: storage) }
}
extension MarkStackingMethod: Sendable {}
extension MarkStackingMethod.Storage: Sendable {}

@frozen public struct MarkDimension: ExpressibleByFloatLiteral, ExpressibleByIntegerLiteral {
    public typealias IntegerLiteralType = Int
    public typealias FloatLiteralType = Double

    @usableFromInline internal let storage: Storage

    @frozen @usableFromInline internal enum Storage {
        case automatic
        case fixed(CGFloat)
        case ratio(CGFloat)
        case inset(CGFloat)
    }

    @inlinable internal init(_ storage: Storage) {
        self.storage = storage
    }

    @inlinable public static var automatic: MarkDimension { .init(.automatic) }
    @inlinable public static func ratio(_ value: CGFloat) -> MarkDimension { .init(.ratio(value)) }
    @inlinable public static func inset(_ value: CGFloat) -> MarkDimension { .init(.inset(value)) }
    @inlinable public static func fixed(_ value: CGFloat) -> MarkDimension { .init(.fixed(value)) }
    @inlinable public init(floatLiteral value: Double) { self = .fixed(CGFloat(value)) }
    @inlinable public init(integerLiteral value: Int) { self = .fixed(CGFloat(value)) }

    /// The size within a slot of the given length; `ratio` is what `automatic` means there.
    func resolve(in slot: CGFloat, automatic: CGFloat) -> CGFloat {
        switch storage {
        case .automatic: return slot * automatic
        case .fixed(let v): return v
        case .ratio(let v): return slot * v
        case .inset(let v): return max(0, slot - 2 * v)
        }
    }
}

extension MarkDimension: CustomStringConvertible {
    public var description: String { String(describing: storage) }
}
extension MarkDimension: Sendable {}
extension MarkDimension.Storage: Sendable {}

@frozen public struct InterpolationMethod {
    @usableFromInline internal let storage: Storage

    @frozen @usableFromInline internal enum Storage {
        case linear
        case cardinal(tension: CGFloat)
        case catmullRom(alpha: CGFloat)
        case step(transition: CGFloat)
        case monotone
    }

    @inlinable internal init(_ storage: Storage) {
        self.storage = storage
    }

    @inlinable public static var linear: InterpolationMethod { .init(.linear) }
    @inlinable public static var cardinal: InterpolationMethod { .init(.cardinal(tension: 0)) }
    @inlinable public static func cardinal(tension: CGFloat) -> InterpolationMethod { .init(.cardinal(tension: tension)) }
    @inlinable public static var catmullRom: InterpolationMethod { .init(.catmullRom(alpha: 0.5)) }
    @inlinable public static func catmullRom(alpha: CGFloat) -> InterpolationMethod { .init(.catmullRom(alpha: alpha)) }
    @inlinable public static var monotone: InterpolationMethod { .init(.monotone) }
    @inlinable public static var stepStart: InterpolationMethod { .init(.step(transition: 0)) }
    @inlinable public static var stepCenter: InterpolationMethod { .init(.step(transition: 0.5)) }
    @inlinable public static var stepEnd: InterpolationMethod { .init(.step(transition: 1)) }
}

extension InterpolationMethod: CustomStringConvertible {
    public var description: String { String(describing: storage) }
}
extension InterpolationMethod: Sendable {}
extension InterpolationMethod.Storage: Sendable {}

// MARK: - Symbols

public protocol ChartSymbolShape: Shape {
    var perceptualUnitRect: CGRect { get }
}

@frozen public struct AnyChartSymbolShape: ChartSymbolShape {
    internal let storage: any ChartSymbolShape

    public init(_ content: any ChartSymbolShape) {
        self.storage = content
    }

    public func path(in rect: CGRect) -> Path { storage.path(in: rect) }
    public var perceptualUnitRect: CGRect { storage.perceptualUnitRect }
    public typealias AnimatableData = EmptyAnimatableData
}

extension Circle: @retroactive ChartSymbolShape {
    public var perceptualUnitRect: CGRect { CGRect(x: 0, y: 0, width: 1, height: 1) }
}

public struct BasicChartSymbolShape: ChartSymbolShape {
    let kind: Int

    public func path(in rect: CGRect) -> Path {
        var p = Path()
        let c = CGPoint(x: rect.midX, y: rect.midY)
        let r = min(rect.width, rect.height) / 2
        func polygon(_ points: [CGPoint]) { p.addLines(points); p.closeSubpath() }
        func regular(_ n: Int) {
            polygon((0..<n).map { i in
                let a = -CGFloat.pi / 2 + CGFloat(i) * 2 * .pi / CGFloat(n)
                return CGPoint(x: c.x + r * cos(a), y: c.y + r * sin(a))
            })
        }
        func arms(_ angles: [CGFloat]) {
            let t = r * 0.3
            for a in angles {
                let d = CGPoint(x: cos(a) * r, y: sin(a) * r)
                let n = CGPoint(x: -sin(a) * t, y: cos(a) * t)
                polygon([CGPoint(x: c.x - d.x + n.x, y: c.y - d.y + n.y), CGPoint(x: c.x + d.x + n.x, y: c.y + d.y + n.y),
                         CGPoint(x: c.x + d.x - n.x, y: c.y + d.y - n.y), CGPoint(x: c.x - d.x - n.x, y: c.y - d.y - n.y)])
            }
        }
        switch kind {
        case 1: p.addRect(CGRect(x: c.x - r * 0.886, y: c.y - r * 0.886, width: r * 1.772, height: r * 1.772))
        case 2: regular(3)
        case 3: regular(4)
        case 4: regular(5)
        case 5: arms([0, .pi / 2])
        case 6: arms([.pi / 4, 3 * .pi / 4])
        case 7: arms([.pi / 2, .pi / 6, -.pi / 6])
        default: p.addEllipse(in: CGRect(x: c.x - r, y: c.y - r, width: 2 * r, height: 2 * r))
        }
        return p
    }

    public var perceptualUnitRect: CGRect { CGRect(x: 0, y: 0, width: 1, height: 1) }
    public typealias AnimatableData = EmptyAnimatableData
}

/// The outline of a symbol, drawn inside the symbol's frame.
struct SymbolBorder: ChartSymbolShape {
    let symbol: BasicChartSymbolShape
    let lineWidth: CGFloat

    func path(in rect: CGRect) -> Path {
        symbol.path(in: rect.insetBy(dx: lineWidth / 2, dy: lineWidth / 2)).strokedPath(StrokeStyle(lineWidth: lineWidth))
    }

    var perceptualUnitRect: CGRect { symbol.perceptualUnitRect }
    typealias AnimatableData = EmptyAnimatableData
}

extension BasicChartSymbolShape {
    public func strokeBorder(lineWidth: CGFloat) -> some ChartSymbolShape { SymbolBorder(symbol: self, lineWidth: lineWidth) }
}

extension ChartSymbolShape where Self == BasicChartSymbolShape {
    public static var circle: BasicChartSymbolShape { .init(kind: 0) }
    public static var square: BasicChartSymbolShape { .init(kind: 1) }
    public static var triangle: BasicChartSymbolShape { .init(kind: 2) }
    public static var diamond: BasicChartSymbolShape { .init(kind: 3) }
    public static var pentagon: BasicChartSymbolShape { .init(kind: 4) }
    public static var plus: BasicChartSymbolShape { .init(kind: 5) }
    public static var cross: BasicChartSymbolShape { .init(kind: 6) }
    public static var asterisk: BasicChartSymbolShape { .init(kind: 7) }
}
//%% Axes.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Axes: which values are marked, and what is drawn at each.

import Foundation
import SwiftUI

/// What one axis mark draws at one value.
struct AxisItem {
    enum Kind {
        case gridLine
        case tick(length: CGFloat?)
        /// nil content is the formatted value.
        case label(AnyView?, text: String?)
    }

    var kind: Kind
    var stroke: StrokeStyle?
    var style: AnyShapeStyle?
    var font: Font?
    var offset = CGSize.zero
    var centered: Bool?
}

/// A request for axis marks, as `AxisMarks` describes them.
struct AxisSpec {
    var position: AxisMarkPosition
    var values: AxisMarkValues
    var items: @MainActor (AxisValue) -> [AxisItem]
    /// The `compositingLayer` styles around the marks, innermost first.
    var layers: [(AnyView) -> AnyView] = []
}

public struct _AxisContentInputs {}
public struct _AxisContentOutputs {
    var specs: [AxisSpec]

    init(_ specs: [AxisSpec] = []) { self.specs = specs }
}
public struct _AxisMarkCollectInputs {
    var value: AxisValue
}
public struct _AxisMarkCollectOutputs {
    var items: [AxisItem]

    init(_ items: [AxisItem] = []) { self.items = items }
}
public struct _AxisMarkLayoutInputs {}
public struct _AxisMarkRenderInputs {}
public struct _AxisMarkRenderOutputs {}

public protocol AxisContent {
    static func _makeAxisContent(_ content: Self, _ inputs: _AxisContentInputs) -> _AxisContentOutputs
}

public protocol AxisMark {
    static func _layoutAxisMark(_ content: Self, _ inputs: _AxisMarkLayoutInputs)
    static func _renderAxisMark(_ content: Self, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs
    static func _collectAxisMark(_ content: Self, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs
}

extension AxisContent {
    static var conformanceToAxisContentPointer: UnsafeRawPointer {
        let existential: any AxisContent.Type = Self.self
        return unsafeBitCast(existential, to: (UnsafeRawPointer, UnsafeRawPointer).self).1
    }

    @usableFromInline internal static var conformanceToAxisContent: UnsafeRawPointer { conformanceToAxisContentPointer }

    var axisSpecs: [AxisSpec] { Self._makeAxisContent(self, _AxisContentInputs()).specs }
}

extension AxisMark {
    @usableFromInline internal static var conformanceToAxisMark: UnsafeRawPointer {
        let existential: any AxisMark.Type = Self.self
        return unsafeBitCast(existential, to: (UnsafeRawPointer, UnsafeRawPointer).self).1
    }

    func axisItems(_ inputs: _AxisMarkCollectInputs) -> [AxisItem] { Self._collectAxisMark(self, inputs).items }
}

private func items(of mark: any AxisMark, _ inputs: _AxisMarkCollectInputs) -> [AxisItem] {
    func open<M: AxisMark>(_ m: M) -> [AxisItem] { m.axisItems(inputs) }
    return open(mark)
}

private func specs(of content: any AxisContent) -> [AxisSpec] {
    func open<C: AxisContent>(_ c: C) -> [AxisSpec] { c.axisSpecs }
    return open(content)
}

extension Never: AxisContent {
    public static func _makeAxisContent(_ content: Never, _ inputs: _AxisContentInputs) -> _AxisContentOutputs { switch content {} }
}

extension Never: AxisMark {
    public static func _layoutAxisMark(_ content: Never, _ inputs: _AxisMarkLayoutInputs) {}
    public static func _renderAxisMark(_ content: Never, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { switch content {} }
    public static func _collectAxisMark(_ content: Never, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs { switch content {} }
}

// MARK: - Containers

@frozen public struct AnyAxisContent: AxisContent {
    @usableFromInline internal let storage: any AxisContent

    @inlinable public init(_ content: any AxisContent) {
        storage = content
    }

    @inlinable public init(erasing content: some AxisContent) {
        self.init(content)
    }

    public static func _makeAxisContent(_ content: AnyAxisContent, _ inputs: _AxisContentInputs) -> _AxisContentOutputs {
        _AxisContentOutputs(specs(of: content.storage))
    }
}

@frozen public struct AnyAxisMark: AxisMark {
    @usableFromInline internal let storage: any AxisMark

    @inlinable public init(_ content: any AxisMark) {
        storage = content
    }

    @inlinable public init(erasing content: some AxisMark) {
        self.init(content)
    }

    public static func _layoutAxisMark(_ content: AnyAxisMark, _ inputs: _AxisMarkLayoutInputs) {}
    public static func _renderAxisMark(_ content: AnyAxisMark, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    public static func _collectAxisMark(_ content: AnyAxisMark, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        _AxisMarkCollectOutputs(items(of: content.storage, inputs))
    }
}

extension Optional: AxisContent where Wrapped: AxisContent {
    public static func _makeAxisContent(_ content: Wrapped?, _ inputs: _AxisContentInputs) -> _AxisContentOutputs {
        content.map { Wrapped._makeAxisContent($0, inputs) } ?? _AxisContentOutputs()
    }
}

extension Optional: AxisMark where Wrapped: AxisMark {
    public static func _layoutAxisMark(_ content: Wrapped?, _ inputs: _AxisMarkLayoutInputs) {}
    public static func _renderAxisMark(_ content: Wrapped?, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    public static func _collectAxisMark(_ content: Wrapped?, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        content.map { Wrapped._collectAxisMark($0, inputs) } ?? _AxisMarkCollectOutputs()
    }
}

extension BuilderEmpty: AxisContent {
    @usableFromInline static func _makeAxisContent(_: BuilderEmpty, _: _AxisContentInputs) -> _AxisContentOutputs { _AxisContentOutputs() }
}

extension BuilderEmpty: AxisMark {
    @usableFromInline static func _layoutAxisMark(_: BuilderEmpty, _: _AxisMarkLayoutInputs) {}
    @usableFromInline static func _renderAxisMark(_: BuilderEmpty, _: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    @usableFromInline static func _collectAxisMark(_: BuilderEmpty, _: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs { _AxisMarkCollectOutputs() }
}

extension BuilderConditional: AxisContent where TrueContent: AxisContent, FalseContent: AxisContent {
    public static func _makeAxisContent(_ content: BuilderConditional<TrueContent, FalseContent>, _ inputs: _AxisContentInputs) -> _AxisContentOutputs {
        switch content.storage {
        case .trueContent(let c): return TrueContent._makeAxisContent(c, inputs)
        case .falseContent(let c): return FalseContent._makeAxisContent(c, inputs)
        }
    }
}

extension BuilderConditional: AxisMark where TrueContent: AxisMark, FalseContent: AxisMark {
    public static func _layoutAxisMark(_ content: BuilderConditional<TrueContent, FalseContent>, _ inputs: _AxisMarkLayoutInputs) {}
    public static func _renderAxisMark(_ content: BuilderConditional<TrueContent, FalseContent>, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    public static func _collectAxisMark(_ content: BuilderConditional<TrueContent, FalseContent>, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        switch content.storage {
        case .trueContent(let c): return TrueContent._collectAxisMark(c, inputs)
        case .falseContent(let c): return FalseContent._collectAxisMark(c, inputs)
        }
    }
}

extension BuilderPair: AxisContent where T0: AxisContent, T1: AxisContent {
    @inlinable internal init(_ first: T0, _ second: T1) {
        self.first = first
        self.firstConformance = T0.conformanceToAxisContent
        self.second = second
        self.secondConformance = T1.conformanceToAxisContent
    }
    @usableFromInline internal static func _makeAxisContent(_ content: BuilderPair<T0, T1>, _ inputs: _AxisContentInputs) -> _AxisContentOutputs {
        _AxisContentOutputs(content.first.axisSpecs + content.second.axisSpecs)
    }
}

extension BuilderPair: AxisMark where T0: AxisMark, T1: AxisMark {
    @inlinable internal init(_ first: T0, _ second: T1) {
        self.first = first
        self.firstConformance = T0.conformanceToAxisMark
        self.second = second
        self.secondConformance = T1.conformanceToAxisMark
    }
    @usableFromInline internal static func _layoutAxisMark(_ content: BuilderPair<T0, T1>, _ inputs: _AxisMarkLayoutInputs) {}
    @usableFromInline internal static func _renderAxisMark(_ content: BuilderPair<T0, T1>, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    @usableFromInline internal static func _collectAxisMark(_ content: BuilderPair<T0, T1>, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        _AxisMarkCollectOutputs(content.first.axisItems(inputs) + content.second.axisItems(inputs))
    }
}

extension BuilderTuple: AxisContent where repeat each T: AxisContent {
    @usableFromInline internal static func _makeAxisContent(_ content: BuilderTuple<repeat each T>, _ inputs: _AxisContentInputs) -> _AxisContentOutputs {
        var all: [AxisSpec] = []
        repeat all += (each content.elements).axisSpecs
        return _AxisContentOutputs(all)
    }
}

extension BuilderTuple: AxisMark where repeat each T: AxisMark {
    @usableFromInline internal static func _layoutAxisMark(_ content: BuilderTuple<repeat each T>, _ inputs: _AxisMarkLayoutInputs) {}
    @usableFromInline internal static func _renderAxisMark(_ content: BuilderTuple<repeat each T>, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    @usableFromInline internal static func _collectAxisMark(_ content: BuilderTuple<repeat each T>, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        var all: [AxisItem] = []
        repeat all += (each content.elements).axisItems(inputs)
        return _AxisMarkCollectOutputs(all)
    }
}

@resultBuilder public struct AxisContentBuilder {
    public static func buildBlock() -> some AxisContent { BuilderEmpty() }
    public static func buildBlock<Content: AxisContent>(_ content: Content) -> Content { content }
    public static func buildPartialBlock<Content: AxisContent>(first content: Content) -> Content { content }
    public static func buildPartialBlock<C0: AxisContent, C1: AxisContent>(accumulated: C0, next: C1) -> some AxisContent {
        BuilderPair(accumulated, next)
    }
    public static func buildBlock<each Content: AxisContent>(_ content: repeat each Content) -> some AxisContent {
        BuilderTuple(elements: (repeat each content))
    }
    public static func buildOptional<Content: AxisContent>(_ content: Content?) -> Content? { content }
    public static func buildEither<C1: AxisContent, C2: AxisContent>(first: C1) -> BuilderConditional<C1, C2> { .init(storage: .trueContent(first)) }
    public static func buildEither<C1: AxisContent, C2: AxisContent>(second: C2) -> BuilderConditional<C1, C2> { .init(storage: .falseContent(second)) }
    public static func buildLimitedAvailability(_ content: some AxisContent) -> AnyAxisContent { AnyAxisContent(content) }
    public static func buildExpression<Content: AxisContent>(_ content: Content) -> Content { content }
}

@resultBuilder public struct AxisMarkBuilder {
    public static func buildBlock() -> some AxisMark { BuilderEmpty() }
    public static func buildBlock<Content: AxisMark>(_ content: Content) -> Content { content }
    public static func buildPartialBlock<Content: AxisMark>(first content: Content) -> Content { content }
    public static func buildPartialBlock<C0: AxisMark, C1: AxisMark>(accumulated: C0, next: C1) -> some AxisMark {
        BuilderPair(accumulated, next)
    }
    public static func buildBlock<each Content: AxisMark>(_ content: repeat each Content) -> some AxisMark {
        BuilderTuple(elements: (repeat each content))
    }
    public static func buildOptional<Content: AxisMark>(_ content: Content?) -> Content? { content }
    public static func buildEither<C1: AxisMark, C2: AxisMark>(first: C1) -> BuilderConditional<C1, C2> { .init(storage: .trueContent(first)) }
    public static func buildEither<C1: AxisMark, C2: AxisMark>(second: C2) -> BuilderConditional<C1, C2> { .init(storage: .falseContent(second)) }
    public static func buildLimitedAvailability(_ content: some AxisMark) -> AnyAxisMark { AnyAxisMark(content) }
    public static func buildExpression<Content: AxisMark>(_ content: Content) -> Content { content }
}

// MARK: - Modifiers

struct ModifiedAxisMark<Content: AxisMark>: AxisMark {
    let content: Content
    let change: (inout AxisItem) -> Void

    static func _layoutAxisMark(_ content: Self, _ inputs: _AxisMarkLayoutInputs) {}
    static func _renderAxisMark(_ content: Self, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    static func _collectAxisMark(_ content: Self, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        var all = content.content.axisItems(inputs)
        for i in all.indices { content.change(&all[i]) }
        return _AxisMarkCollectOutputs(all)
    }
}

extension AxisMark {
    public func font(_ font: Font?) -> some AxisMark {
        ModifiedAxisMark(content: self) { $0.font = font }
    }

    public func foregroundStyle<S>(_ style: S) -> some AxisMark where S: ShapeStyle {
        let erased = AnyShapeStyle(style)
        return ModifiedAxisMark(content: self) { $0.style = erased }
    }

    public func offset(x: CGFloat = 0, y: CGFloat = 0) -> some AxisMark {
        ModifiedAxisMark(content: self) { $0.offset.width += x; $0.offset.height += y }
    }

    public func offset(_ value: CGSize) -> some AxisMark {
        ModifiedAxisMark(content: self) { $0.offset.width += value.width; $0.offset.height += value.height }
    }
}

// MARK: - AxisValue and the options of AxisMarks

public struct AxisValue: Sendable {
    let datum: Datum
    public let index: Int
    public let count: Int

    public func `as`<P>(_ type: P.Type) -> P? where P: Plottable {
        plottable(datum, as: type)
    }
}

public struct AxisMarkPreset: CustomStringConvertible {
    let name: String
    public static var automatic: AxisMarkPreset { .init(name: "automatic") }
    public static var extended: AxisMarkPreset { .init(name: "extended") }
    public static var aligned: AxisMarkPreset { .init(name: "aligned") }
    public static var inset: AxisMarkPreset { .init(name: "inset") }
    public var description: String { name }
}

public struct AxisMarkPosition: CustomStringConvertible {
    let name: String
    public static var automatic: AxisMarkPosition { .init(name: "automatic") }
    public static var leading: AxisMarkPosition { .init(name: "leading") }
    public static var trailing: AxisMarkPosition { .init(name: "trailing") }
    public static var top: AxisMarkPosition { .init(name: "top") }
    public static var bottom: AxisMarkPosition { .init(name: "bottom") }
    public var description: String { name }
}

public struct AxisMarkValues: CustomStringConvertible {
    enum Kind {
        case automatic(desiredCount: Int?)
        case values([Datum])
        case step(Double)
        case calendar(Calendar.Component, Int, Calendar)
    }
    var kind: Kind

    public static var automatic: AxisMarkValues { .init(kind: .automatic(desiredCount: nil)) }

    public static func automatic(desiredCount: Int? = nil, roundLowerBound: Bool? = nil, roundUpperBound: Bool? = nil) -> AxisMarkValues {
        .init(kind: .automatic(desiredCount: desiredCount))
    }

    public static func automatic<P>(minimumStride: P, desiredCount: Int? = nil, roundLowerBound: Bool? = nil, roundUpperBound: Bool? = nil) -> AxisMarkValues where P: BinaryFloatingPoint {
        .init(kind: .automatic(desiredCount: desiredCount))
    }

    public static func stride(by component: Calendar.Component, count: Int = 1, roundLowerBound: Bool? = nil, roundUpperBound: Bool? = nil, calendar: Calendar? = nil) -> AxisMarkValues {
        .init(kind: .calendar(component, max(1, count), calendar ?? .autoupdatingCurrent))
    }

    public static func stride<P>(by stepSize: P, roundLowerBound: Bool? = nil, roundUpperBound: Bool? = nil) -> AxisMarkValues where P: BinaryFloatingPoint {
        .init(kind: .step(Double(stepSize)))
    }

    public var description: String { String(describing: kind) }
}

public struct AxisValueLabelOrientation: CustomStringConvertible {
    let name: String
    public static var automatic: AxisValueLabelOrientation { .init(name: "automatic") }
    public static var horizontal: AxisValueLabelOrientation { .init(name: "horizontal") }
    public static var vertical: AxisValueLabelOrientation { .init(name: "vertical") }
    public static var verticalReversed: AxisValueLabelOrientation { .init(name: "verticalReversed") }
    public var description: String { name }
}

public struct AxisValueLabelCollisionResolution: CustomStringConvertible {
    let name: String
    public static var automatic: AxisValueLabelCollisionResolution { .init(name: "automatic") }
    public static var greedy: AxisValueLabelCollisionResolution { .init(name: "greedy") }
    public static func greedy(priority: Double = 0, minimumSpacing: CGFloat? = nil) -> AxisValueLabelCollisionResolution { .init(name: "greedy") }
    public static var truncate: AxisValueLabelCollisionResolution { .init(name: "truncate") }
    public static var disabled: AxisValueLabelCollisionResolution { .init(name: "disabled") }
    public var description: String { name }
}

// MARK: - AxisMarks

public struct AxisMarks<Content>: AxisContent where Content: AxisMark {
    let position: AxisMarkPosition
    let values: AxisMarkValues
    let items: @MainActor (AxisValue) -> [AxisItem]

    init(position: AxisMarkPosition, values: AxisMarkValues, items: @escaping @MainActor (AxisValue) -> [AxisItem]) {
        self.position = position
        self.values = values
        self.items = items
    }

    public static func _makeAxisContent(_ content: AxisMarks<Content>, _ inputs: _AxisContentInputs) -> _AxisContentOutputs {
        _AxisContentOutputs([AxisSpec(position: content.position, values: content.values, items: content.items)])
    }
}

private func builtItems(_ content: some AxisMark, _ value: AxisValue) -> [AxisItem] {
    content.axisItems(_AxisMarkCollectInputs(value: value))
}

extension AxisMarks {
    public init(preset: AxisMarkPreset = .automatic, position: AxisMarkPosition = .automatic, values: AxisMarkValues = .automatic, @AxisMarkBuilder content: @escaping (AxisValue) -> Content) {
        self.init(position: position, values: values, items: { builtItems(content($0), $0) })
    }

    public init<Value>(preset: AxisMarkPreset = .automatic, position: AxisMarkPosition = .automatic, values: [Value], @AxisMarkBuilder content: @escaping (AxisValue) -> Content) where Value: Plottable {
        self.init(position: position, values: AxisMarkValues(kind: .values(values.map { datum($0) })), items: { builtItems(content($0), $0) })
    }

    public init(preset: AxisMarkPreset = .automatic, position: AxisMarkPosition = .automatic, values: AxisMarkValues = .automatic, @AxisMarkBuilder content: @escaping () -> Content) {
        self.init(position: position, values: values, items: { builtItems(content(), $0) })
    }

    public init<Value>(preset: AxisMarkPreset = .automatic, position: AxisMarkPosition = .automatic, values: [Value], @AxisMarkBuilder content: @escaping () -> Content) where Value: Plottable {
        self.init(position: position, values: AxisMarkValues(kind: .values(values.map { datum($0) })), items: { builtItems(content(), $0) })
    }
}

private func defaultItems(label: String?, stroke: StrokeStyle?) -> [AxisItem] {
    [AxisItem(kind: .gridLine, stroke: stroke), AxisItem(kind: .tick(length: nil), stroke: stroke), AxisItem(kind: .label(nil, text: label))]
}

extension AxisMarks {
    public init<Format>(format: Format, preset: AxisMarkPreset = .automatic, position: AxisMarkPosition = .automatic, values: AxisMarkValues = .automatic, stroke: StrokeStyle? = nil) where Content == Never, Format: FormatStyle, Format.FormatInput: Plottable, Format.FormatOutput == String {
        self.init(position: position, values: values, items: { value in
            defaultItems(label: value.as(Format.FormatInput.self).map { format.format($0) }, stroke: stroke)
        })
    }

    public init<Value, Format>(format: Format, preset: AxisMarkPreset = .automatic, position: AxisMarkPosition = .automatic, values: [Value], stroke: StrokeStyle? = nil) where Content == Never, Value: Plottable, Value == Format.FormatInput, Format: FormatStyle, Format.FormatOutput == String {
        self.init(position: position, values: AxisMarkValues(kind: .values(values.map { datum($0) })), items: { value in
            defaultItems(label: value.as(Value.self).map { format.format($0) }, stroke: stroke)
        })
    }

    public init(preset: AxisMarkPreset = .automatic, position: AxisMarkPosition = .automatic, values: AxisMarkValues = .automatic, stroke: StrokeStyle? = nil) where Content == Never {
        self.init(position: position, values: values, items: { _ in defaultItems(label: nil, stroke: stroke) })
    }

    public init<Value>(preset: AxisMarkPreset = .automatic, position: AxisMarkPosition = .automatic, values: [Value], stroke: StrokeStyle? = nil) where Content == Never, Value: Plottable {
        self.init(position: position, values: AxisMarkValues(kind: .values(values.map { datum($0) })), items: { _ in defaultItems(label: nil, stroke: stroke) })
    }
}

// MARK: - The axis marks

public struct AxisGridLine: AxisMark {
    let centered: Bool?
    let stroke: StrokeStyle?

    public init(centered: Bool? = nil, stroke: StrokeStyle? = nil) {
        self.centered = centered
        self.stroke = stroke
    }

    public static func _layoutAxisMark(_ content: AxisGridLine, _ inputs: _AxisMarkLayoutInputs) {}
    public static func _renderAxisMark(_ content: AxisGridLine, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    public static func _collectAxisMark(_ content: AxisGridLine, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        _AxisMarkCollectOutputs([AxisItem(kind: .gridLine, stroke: content.stroke, centered: content.centered)])
    }
}

public struct AxisTick: AxisMark {
    let centered: Bool?
    let length: CGFloat?
    let stroke: StrokeStyle?

    public init(centered: Bool? = nil, length: AxisTick.Length = .automatic, stroke: StrokeStyle? = nil) {
        self.centered = centered
        self.length = length.points
        self.stroke = stroke
    }

    public init(centered: Bool? = nil, length: CGFloat, stroke: StrokeStyle? = nil) {
        self.centered = centered
        self.length = length
        self.stroke = stroke
    }

    public static func _layoutAxisMark(_ content: AxisTick, _ inputs: _AxisMarkLayoutInputs) {}
    public static func _renderAxisMark(_ content: AxisTick, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    public static func _collectAxisMark(_ content: AxisTick, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        _AxisMarkCollectOutputs([AxisItem(kind: .tick(length: content.length), stroke: content.stroke, centered: content.centered)])
    }

    public struct Length: CustomStringConvertible {
        let name: String
        var points: CGFloat?
        public static var automatic: AxisTick.Length { .init(name: "automatic") }
        public static var label: AxisTick.Length { .init(name: "label", points: 14) }
        public static func label(extendPastBy: CGFloat = 0) -> AxisTick.Length { .init(name: "label", points: 14 + extendPastBy) }
        public static var longestLabel: AxisTick.Length { .init(name: "longestLabel", points: 14) }
        public static func longestLabel(extendPastBy: CGFloat = 0) -> AxisTick.Length { .init(name: "longestLabel", points: 14 + extendPastBy) }
        public var description: String { name }
    }
}

public struct AxisValueLabel<Content>: AxisMark where Content: View {
    /// nil when the label is the formatted value.
    let content: (@MainActor () -> AnyView)?
    let text: (@MainActor (AxisValue) -> String?)?
    let centered: Bool?

    init(content: (@MainActor () -> AnyView)?, text: (@MainActor (AxisValue) -> String?)?, centered: Bool?) {
        self.content = content
        self.text = text
        self.centered = centered
    }

    public static func _layoutAxisMark(_ content: AxisValueLabel<Content>, _ inputs: _AxisMarkLayoutInputs) {}
    public static func _renderAxisMark(_ content: AxisValueLabel<Content>, _ inputs: _AxisMarkRenderInputs) -> _AxisMarkRenderOutputs { _AxisMarkRenderOutputs() }
    public static func _collectAxisMark(_ content: AxisValueLabel<Content>, _ inputs: _AxisMarkCollectInputs) -> _AxisMarkCollectOutputs {
        let item = MainActor.assumeIsolated {
            AxisItem(kind: .label(content.content?(), text: content.text?(inputs.value)), centered: content.centered)
        }
        return _AxisMarkCollectOutputs([item])
    }
}

extension AxisValueLabel {
    public init(centered: Bool? = nil, anchor: UnitPoint? = nil, multiLabelAlignment: Alignment? = nil, collisionResolution: AxisValueLabelCollisionResolution = .automatic, offsetsMarks: Bool? = nil, orientation: AxisValueLabelOrientation = .automatic, horizontalSpacing: CGFloat? = nil, verticalSpacing: CGFloat? = nil) where Content == Never {
        self.init(content: nil, text: nil, centered: centered)
    }

    public init<Format>(format: Format, centered: Bool? = nil, anchor: UnitPoint? = nil, multiLabelAlignment: Alignment? = nil, collisionResolution: AxisValueLabelCollisionResolution = .automatic, offsetsMarks: Bool? = nil, orientation: AxisValueLabelOrientation = .automatic, horizontalSpacing: CGFloat? = nil, verticalSpacing: CGFloat? = nil) where Content == Never, Format: FormatStyle, Format.FormatInput: Plottable, Format.FormatOutput == String {
        self.init(content: nil, text: { value in value.as(Format.FormatInput.self).map { format.format($0) } }, centered: centered)
    }
}

extension AxisValueLabel {
    public init(centered: Bool? = nil, anchor: UnitPoint? = nil, multiLabelAlignment: Alignment? = nil, collisionResolution: AxisValueLabelCollisionResolution = .automatic, offsetsMarks: Bool? = nil, orientation: AxisValueLabelOrientation = .automatic, horizontalSpacing: CGFloat? = nil, verticalSpacing: CGFloat? = nil, @ViewBuilder content: () -> Content) {
        let view = AnyView(content())
        self.init(content: { view }, text: nil, centered: centered)
    }
}

extension AxisValueLabel {
    public init(_ titleKey: LocalizedStringKey, centered: Bool? = nil, anchor: UnitPoint? = nil, multiLabelAlignment: Alignment? = nil, collisionResolution: AxisValueLabelCollisionResolution = .automatic, offsetsMarks: Bool? = nil, orientation: AxisValueLabelOrientation = .automatic, horizontalSpacing: CGFloat? = nil, verticalSpacing: CGFloat? = nil) where Content == Text {
        let view = AnyView(Text(titleKey))
        self.init(content: { view }, text: nil, centered: centered)
    }

    @_disfavoredOverload public init<S>(_ title: S, centered: Bool? = nil, anchor: UnitPoint? = nil, multiLabelAlignment: Alignment? = nil, collisionResolution: AxisValueLabelCollisionResolution = .automatic, offsetsMarks: Bool? = nil, orientation: AxisValueLabelOrientation = .automatic, horizontalSpacing: CGFloat? = nil, verticalSpacing: CGFloat? = nil) where Content == Text, S: StringProtocol {
        let view = AnyView(Text(title))
        self.init(content: { view }, text: nil, centered: centered)
    }
}
//%% AxisStyle.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Modifiers that style a whole axis as one view.

import Foundation
import SwiftUI

/// The ticks and labels of one axis, as `chartXAxisStyle` and `chartYAxisStyle` get them.
@preconcurrency @MainActor public struct ChartAxisContent: View, Sendable {
    let view: AnyView

    public var body: some View { view }
}

struct LayeredAxisContent<Content: AxisContent>: AxisContent {
    let content: Content
    let layer: (AnyView) -> AnyView

    static func _makeAxisContent(_ content: Self, _ inputs: _AxisContentInputs) -> _AxisContentOutputs {
        var specs = content.content.axisSpecs
        for i in specs.indices { specs[i].layers.append(content.layer) }
        return _AxisContentOutputs(specs)
    }
}

extension AxisContent {
    @preconcurrency @MainActor public func compositingLayer<V>(@ViewBuilder style: (PlaceholderContentView<Self>) -> V) -> some AxisContent where V: View {
        let modifier = PlaceholderContentView<Self>.withPlaceholderContent(result: style)
        return LayeredAxisContent(content: self) { AnyView($0.modifier(modifier)) }
    }
}

extension View {
    public func chartXAxisStyle<Content>(@ViewBuilder content: @escaping (ChartAxisContent) -> Content) -> some View where Content: View {
        chart { $0.x.style = { AnyView(content($0)) } }
    }

    public func chartYAxisStyle<Content>(@ViewBuilder content: @escaping (ChartAxisContent) -> Content) -> some View where Content: View {
        chart { $0.y.style = { AnyView(content($0)) } }
    }
}
//%% Scales.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Scale domains, ranges and types, and the modifiers that set them.

import Foundation
import SwiftUI

enum DomainSpec {
    /// The categories, in order, or numbers and dates whose extent is the domain.
    case values([Datum])
    case automatic(includesZero: Bool?, reversed: Bool, modify: (([Datum]) -> [Datum])?)
}

public struct _ScaleDomainOutputs {
    let spec: DomainSpec
}

public protocol ScaleDomain {
    func _makeScaleDomain() -> _ScaleDomainOutputs
}

public struct _ScaleRangeOutputs<VisualValue> {
    let values: [VisualValue]
    let startPadding: CGFloat
    let endPadding: CGFloat

    init(values: [VisualValue], startPadding: CGFloat = 0, endPadding: CGFloat = 0) {
        self.values = values
        self.startPadding = startPadding
        self.endPadding = endPadding
    }
}

public protocol ScaleRange {
    associatedtype VisualValue
    func _makeScaleRange() -> _ScaleRangeOutputs<VisualValue>
}

public protocol PositionScaleRange: ScaleRange where VisualValue == CGFloat {}

extension ClosedRange: ScaleDomain where Bound: Plottable {
    public func _makeScaleDomain() -> _ScaleDomainOutputs {
        _ScaleDomainOutputs(spec: .values([datum(lowerBound), datum(upperBound)]))
    }
}

extension ClosedRange: ScaleRange where Bound: BinaryFloatingPoint {
    public typealias VisualValue = Bound
    public func _makeScaleRange() -> _ScaleRangeOutputs<VisualValue> {
        _ScaleRangeOutputs(values: [lowerBound, upperBound])
    }
}

extension ClosedRange: PositionScaleRange where Bound == CGFloat {}

extension Array: ScaleDomain where Element: Plottable {
    public func _makeScaleDomain() -> _ScaleDomainOutputs { _ScaleDomainOutputs(spec: .values(map { datum($0) })) }
}

extension Array: ScaleRange {
    public typealias VisualValue = Element
    public func _makeScaleRange() -> _ScaleRangeOutputs<VisualValue> { _ScaleRangeOutputs(values: self) }
}

extension Array: PositionScaleRange where Element == CGFloat {}

extension ArraySlice: ScaleDomain where Element: Plottable {
    public func _makeScaleDomain() -> _ScaleDomainOutputs { _ScaleDomainOutputs(spec: .values(map { datum($0) })) }
}

extension ArraySlice: ScaleRange {
    public typealias VisualValue = Element
    public func _makeScaleRange() -> _ScaleRangeOutputs<VisualValue> { _ScaleRangeOutputs(values: Array(self)) }
}

extension ArraySlice: PositionScaleRange where Element == CGFloat {}

extension Gradient: @retroactive ScaleRange {
    public typealias VisualValue = Color
    public func _makeScaleRange() -> _ScaleRangeOutputs<VisualValue> { _ScaleRangeOutputs(values: stops.map(\.color)) }
}

public struct AutomaticScaleDomain: ScaleDomain {
    let spec: DomainSpec
    public func _makeScaleDomain() -> _ScaleDomainOutputs { _ScaleDomainOutputs(spec: spec) }
}

extension ScaleDomain where Self == AutomaticScaleDomain {
    public static var automatic: AutomaticScaleDomain { .init(spec: .automatic(includesZero: nil, reversed: false, modify: nil)) }

    public static func automatic(includesZero: Bool? = nil, reversed: Bool? = nil) -> AutomaticScaleDomain {
        .init(spec: .automatic(includesZero: includesZero, reversed: reversed ?? false, modify: nil))
    }

    public static func automatic<DataValue>(includesZero: Bool? = nil, reversed: Bool? = nil, dataType: DataValue.Type, modifyInferredDomain: @escaping (inout [DataValue]) -> Void) -> AutomaticScaleDomain where DataValue: Plottable {
        .init(spec: .automatic(includesZero: includesZero, reversed: reversed ?? false, modify: { inferred in
            var values = inferred.compactMap { plottable($0, as: DataValue.self) }
            modifyInferredDomain(&values)
            return values.map { datum($0) }
        }))
    }
}

public struct PlotDimensionScaleRange: PositionScaleRange {
    let startPadding: CGFloat
    let endPadding: CGFloat

    public func _makeScaleRange() -> _ScaleRangeOutputs<CGFloat> {
        _ScaleRangeOutputs(values: [], startPadding: startPadding, endPadding: endPadding)
    }
    public typealias VisualValue = CGFloat
}

extension PositionScaleRange where Self == PlotDimensionScaleRange {
    public static var plotDimension: PlotDimensionScaleRange { .init(startPadding: 0, endPadding: 0) }
    public static func plotDimension(padding: CGFloat) -> PlotDimensionScaleRange { .init(startPadding: padding, endPadding: padding) }
    public static func plotDimension(startPadding: CGFloat = 0, endPadding: CGFloat = 0) -> PlotDimensionScaleRange {
        .init(startPadding: startPadding, endPadding: endPadding)
    }
}

public struct ScaleType {
    enum Kind {
        case linear, log, date, category
        case power(Double)
        case symmetricLog(Double)
    }
    let kind: Kind

    public static var linear: ScaleType { .init(kind: .linear) }
    public static var log: ScaleType { .init(kind: .log) }
    public static var date: ScaleType { .init(kind: .date) }
    public static var category: ScaleType { .init(kind: .category) }
}

extension ScaleType {
    public static func power(exponent: Double) -> ScaleType { .init(kind: .power(exponent)) }
    public static var squareRoot: ScaleType { .init(kind: .power(0.5)) }
    public static func symmetricLog(slopeAtZero: Double) -> ScaleType { .init(kind: .symmetricLog(slopeAtZero)) }
    public static var symmetricLog: ScaleType { .init(kind: .symmetricLog(1)) }
}
//%% Modifiers.swift
// Copyright (C) 2026 Lubos Dolezel
//
// The chart modifiers of View. They are written into the environment, where the chart reads them.

import Foundation
import SwiftUI

struct AxisConfiguration {
    var hidden = false
    /// nil: the default marks.
    var specs: [AxisSpec]?
    var title: AnyView?
    var domain: DomainSpec?
    var type: ScaleType?
    var startPadding: CGFloat = 0
    var endPadding: CGFloat = 0
    var style: (@MainActor (ChartAxisContent) -> AnyView)?
}

struct StyleScale {
    var domain: [Datum]?
    var range: [AnyShapeStyle]?
    var mapping: ((Datum) -> AnyShapeStyle?)?
}

struct ChartConfiguration {
    var x = AxisConfiguration()
    var y = AxisConfiguration()
    var styles = StyleScale()
    var scrollableAxes: Axis.Set = []
    var visibleX: Double?
    var scrollX: ScrollBinding?
    var legendHidden = false
    var legendContent: AnyView?
    var plotStyle: (@MainActor (ChartPlotContent) -> AnyView)?
    var overlays: [(Alignment, @MainActor (ChartProxy) -> AnyView)] = []
    var backgrounds: [(Alignment, @MainActor (ChartProxy) -> AnyView)] = []
}

/// A type by which an app chooses between chart implementations; there is one here.
public protocol AGChartsDecider {
    static var isEnabled: Bool { get }
}

private struct ChartConfigurationKey: EnvironmentKey {
    static var defaultValue: ChartConfiguration { ChartConfiguration() }
}

extension EnvironmentValues {
    var chartConfiguration: ChartConfiguration {
        get { self[ChartConfigurationKey.self] }
        set { self[ChartConfigurationKey.self] = newValue }
    }
}

extension View {
    func chart(_ change: @escaping (inout ChartConfiguration) -> Void) -> some View {
        transformEnvironment(\.chartConfiguration, transform: change)
    }

    public func attributeGraphBasedChart<Decider>(_ decider: Decider.Type) -> some View where Decider: AGChartsDecider {
        self
    }

    public func chartXAxis(_ visibility: Visibility) -> some View {
        chart { $0.x.hidden = visibility == .hidden }
    }

    public func chartYAxis(_ visibility: Visibility) -> some View {
        chart { $0.y.hidden = visibility == .hidden }
    }

    public func chartXAxis<Content>(@AxisContentBuilder content: () -> Content) -> some View where Content: AxisContent {
        let specs = content().axisSpecs
        return chart { $0.x.specs = specs; $0.x.hidden = false }
    }

    public func chartYAxis<Content>(@AxisContentBuilder content: () -> Content) -> some View where Content: AxisContent {
        let specs = content().axisSpecs
        return chart { $0.y.specs = specs; $0.y.hidden = false }
    }

    public func chartXAxisLabel<C>(position: AnnotationPosition = .automatic, alignment: Alignment? = nil, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) -> some View where C: View {
        let view = AnyView(content())
        return chart { $0.x.title = view }
    }

    public func chartXAxisLabel(_ labelKey: LocalizedStringKey, position: AnnotationPosition = .automatic, alignment: Alignment? = nil, spacing: CGFloat? = nil) -> some View {
        let view = AnyView(Text(labelKey))
        return chart { $0.x.title = view }
    }

    @_disfavoredOverload public func chartXAxisLabel<S>(_ label: S, position: AnnotationPosition = .automatic, alignment: Alignment? = nil, spacing: CGFloat? = nil) -> some View where S: StringProtocol {
        let view = AnyView(Text(label))
        return chart { $0.x.title = view }
    }

    public func chartYAxisLabel<C>(position: AnnotationPosition = .automatic, alignment: Alignment? = nil, spacing: CGFloat? = nil, @ViewBuilder content: () -> C) -> some View where C: View {
        let view = AnyView(content())
        return chart { $0.y.title = view }
    }

    public func chartYAxisLabel(_ labelKey: LocalizedStringKey, position: AnnotationPosition = .automatic, alignment: Alignment? = nil, spacing: CGFloat? = nil) -> some View {
        let view = AnyView(Text(labelKey))
        return chart { $0.y.title = view }
    }

    @_disfavoredOverload public func chartYAxisLabel<S>(_ label: S, position: AnnotationPosition = .automatic, alignment: Alignment? = nil, spacing: CGFloat? = nil) -> some View where S: StringProtocol {
        let view = AnyView(Text(label))
        return chart { $0.y.title = view }
    }

    public func chartLegend(_ visibility: Visibility) -> some View {
        chart { $0.legendHidden = visibility == .hidden }
    }

    public func chartLegend(position: AnnotationPosition = .automatic, alignment: Alignment? = nil, spacing: CGFloat? = nil) -> some View {
        chart { $0.legendHidden = false }
    }

    public func chartLegend<Content>(position: AnnotationPosition = .automatic, alignment: Alignment? = nil, spacing: CGFloat? = nil, @ViewBuilder content: () -> Content) -> some View where Content: View {
        let view = AnyView(content())
        return chart { $0.legendHidden = false; $0.legendContent = view }
    }

    public func chartPlotStyle<Content>(@ViewBuilder content: @escaping (ChartPlotContent) -> Content) -> some View where Content: View {
        chart { $0.plotStyle = { AnyView(content($0)) } }
    }

    public func chartOverlay<V>(alignment: Alignment = .center, @ViewBuilder content: @escaping (ChartProxy) -> V) -> some View where V: View {
        chart { $0.overlays.append((alignment, { AnyView(content($0)) })) }
    }

    public func chartBackground<V>(alignment: Alignment = .center, @ViewBuilder content: @escaping (ChartProxy) -> V) -> some View where V: View {
        chart { $0.backgrounds.append((alignment, { AnyView(content($0)) })) }
    }

    // MARK: Position scales

    public func chartXScale<Domain, Range>(domain: Domain, range: Range, type: ScaleType? = nil) -> some View where Domain: ScaleDomain, Range: PositionScaleRange {
        let d = domain._makeScaleDomain().spec
        let r = range._makeScaleRange()
        return chart { $0.x.domain = d; $0.x.type = type; $0.x.startPadding = r.startPadding; $0.x.endPadding = r.endPadding }
    }

    public func chartXScale<Domain>(domain: Domain, type: ScaleType? = nil) -> some View where Domain: ScaleDomain {
        let d = domain._makeScaleDomain().spec
        return chart { $0.x.domain = d; $0.x.type = type }
    }

    public func chartXScale<Range>(range: Range, type: ScaleType? = nil) -> some View where Range: PositionScaleRange {
        let r = range._makeScaleRange()
        return chart { $0.x.type = type; $0.x.startPadding = r.startPadding; $0.x.endPadding = r.endPadding }
    }

    public func chartXScale(type: ScaleType? = nil) -> some View {
        chart { $0.x.type = type }
    }

    public func chartYScale<Domain, Range>(domain: Domain, range: Range, type: ScaleType? = nil) -> some View where Domain: ScaleDomain, Range: PositionScaleRange {
        let d = domain._makeScaleDomain().spec
        let r = range._makeScaleRange()
        return chart { $0.y.domain = d; $0.y.type = type; $0.y.startPadding = r.startPadding; $0.y.endPadding = r.endPadding }
    }

    public func chartYScale<Domain>(domain: Domain, type: ScaleType? = nil) -> some View where Domain: ScaleDomain {
        let d = domain._makeScaleDomain().spec
        return chart { $0.y.domain = d; $0.y.type = type }
    }

    public func chartYScale<Range>(range: Range, type: ScaleType? = nil) -> some View where Range: PositionScaleRange {
        let r = range._makeScaleRange()
        return chart { $0.y.type = type; $0.y.startPadding = r.startPadding; $0.y.endPadding = r.endPadding }
    }

    public func chartYScale(type: ScaleType? = nil) -> some View {
        chart { $0.y.type = type }
    }

    // MARK: Foreground style scale

    public func chartForegroundStyleScale<Domain, Range>(domain: Domain, range: Range, type: ScaleType? = nil) -> some View where Domain: ScaleDomain, Range: ScaleRange, Range.VisualValue: ShapeStyle {
        let d = explicitValues(domain._makeScaleDomain().spec)
        let r = range._makeScaleRange().values.map { AnyShapeStyle($0) }
        return chart { $0.styles = StyleScale(domain: d, range: r) }
    }

    public func chartForegroundStyleScale<Domain>(domain: Domain, type: ScaleType? = nil) -> some View where Domain: ScaleDomain {
        let d = explicitValues(domain._makeScaleDomain().spec)
        return chart { $0.styles.domain = d }
    }

    public func chartForegroundStyleScale<Range>(range: Range, type: ScaleType? = nil) -> some View where Range: ScaleRange, Range.VisualValue: ShapeStyle {
        let r = range._makeScaleRange().values.map { AnyShapeStyle($0) }
        return chart { $0.styles.range = r }
    }

    public func chartForegroundStyleScale(type: ScaleType? = nil) -> some View {
        chart { _ in }
    }

    public func chartForegroundStyleScale<DataValue, S>(_ mapping: KeyValuePairs<DataValue, S>) -> some View where DataValue: Plottable, S: ShapeStyle {
        let d = mapping.map { datum($0.key) }
        let r = mapping.map { AnyShapeStyle($0.value) }
        return chart { $0.styles = StyleScale(domain: d, range: r) }
    }

    public func chartForegroundStyleScale<Domain, S>(domain: Domain, mapping: @escaping (Domain.Element) -> S) -> some View where Domain: Collection, S: ShapeStyle, Domain.Element: Plottable {
        let d = domain.map { datum($0) }
        return chart {
            $0.styles = StyleScale(domain: d, mapping: { value in
                plottable(value, as: Domain.Element.self).map { AnyShapeStyle(mapping($0)) }
            })
        }
    }

    public func chartForegroundStyleScale<DataValue, S>(mapping: @escaping (DataValue) -> S) -> some View where DataValue: Plottable, S: ShapeStyle {
        chart {
            $0.styles.mapping = { value in plottable(value, as: DataValue.self).map { AnyShapeStyle(mapping($0)) } }
        }
    }
}

private func explicitValues(_ spec: DomainSpec) -> [Datum]? {
    if case .values(let v) = spec { return v }
    return nil
}
//%% Chart.swift
// Copyright (C) 2026 Lubos Dolezel
//
// The Chart view and the proxy that overlays and backgrounds get.

import Foundation
import SwiftUI

@preconcurrency @MainActor public struct Chart<Content>: View where Content: ChartContent {
    let content: Content
    @Environment(\.chartConfiguration) private var configuration

    public init(@ChartContentBuilder content: () -> Content) {
        self.content = content()
    }

    public init<Data, C>(_ data: Data, @ChartContentBuilder content: @escaping (Data.Element) -> C) where Content == ForEach<Data, Data.Element.ID, C>, Data: RandomAccessCollection, C: ChartContent, Data.Element: Identifiable {
        self.content = ForEach(data, content: content)
    }

    public init<Data, ID, C>(_ data: Data, id: KeyPath<Data.Element, ID>, @ChartContentBuilder content: @escaping (Data.Element) -> C) where Content == ForEach<Data, ID, C>, Data: RandomAccessCollection, ID: Hashable, C: ChartContent {
        self.content = ForEach(data, id: id, content: content)
    }

    public var body: some View {
        ChartRenderer(marks: content.collectedMarks, configuration: configuration)
    }
}

extension Chart: @unchecked @preconcurrency Sendable {}

@preconcurrency @MainActor public struct ChartPlotContent: View {
    let view: AnyView

    public var body: some View { view }
}

public struct ChartProxy {
    let layout: ChartLayout

    /// The plot area in the coordinate space of the chart view, which overlays and backgrounds cover.
    public var plotAreaFrame: Anchor<CGRect> { Anchor(fixed: layout.plot) }
    public var plotFrame: Anchor<CGRect>? { plotAreaFrame }
    public var plotContainerFrame: Anchor<CGRect>? { plotAreaFrame }
    public var plotAreaSize: CGSize { layout.plot.size }
    public var plotSize: CGSize { layout.plot.size }

    public func yDomain<P>(dataType: P.Type) -> [P] where P: Plottable {
        guard let scale = layout.y else { return [] }
        switch scale.kind {
        case .band(let values):
            return values.compactMap { plottable($0, as: P.self) }
        case .continuous(let lower, let upper, _):
            return [lower, upper].compactMap {
                plottable(scale.isDate ? .date(Date(timeIntervalSinceReferenceDate: $0)) : .number($0), as: P.self)
            }
        }
    }

    public func position<P>(forX value: P) -> CGFloat? where P: Plottable {
        layout.x?.position(datum(value))
    }

    public func position<P>(forY value: P) -> CGFloat? where P: Plottable {
        layout.y?.position(datum(value))
    }

    public func position<X, Y>(for point: (x: X, y: Y)) -> CGPoint? where X: Plottable, Y: Plottable {
        guard let x = position(forX: point.x), let y = position(forY: point.y) else { return nil }
        return CGPoint(x: x, y: y)
    }

    public func positionRange<P>(forX value: P) -> ClosedRange<CGFloat>? where P: Plottable {
        layout.x?.range(datum(value))
    }

    public func positionRange<P>(forY value: P) -> ClosedRange<CGFloat>? where P: Plottable {
        layout.y?.range(datum(value))
    }

    public func value<P>(atX position: CGFloat, as: P.Type = P.self) -> P? where P: Plottable {
        layout.x?.value(at: position).flatMap { plottable($0, as: P.self) }
    }

    public func value<P>(atY position: CGFloat, as: P.Type = P.self) -> P? where P: Plottable {
        layout.y?.value(at: position).flatMap { plottable($0, as: P.self) }
    }

    public func value<X, Y>(at position: CGPoint, as: (X, Y).Type = (X, Y).self) -> (X, Y)? where X: Plottable, Y: Plottable {
        guard let x = value(atX: position.x, as: X.self), let y = value(atY: position.y, as: Y.self) else { return nil }
        return (x, y)
    }

    public func foregroundStyle<P>(for value: P) -> AnyShapeStyle? where P: Plottable {
        layout.style(for: datum(value).name)
    }
}
//%% Layout.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Scales and the geometry of a chart: what goes where for a given size.

import Foundation
import SwiftUI

/// Maps data values to points along one side of the plot area. Positions are plot coordinates: x grows to the right, y down.
struct PositionScale {
    enum Kind {
        case band([Datum])
        case continuous(lower: Double, upper: Double, transform: ScaleType.Kind)
    }

    var kind: Kind
    var length: CGFloat
    /// y scales of numbers grow upwards.
    var flipped: Bool
    var isDate = false
    var startPadding: CGFloat = 0
    var endPadding: CGFloat = 0
    /// Set on a scrolled scale; categories before `firstShown` lie left of the plot.
    var window: ScrollWindow?
    var domain: ClosedRange<Double>?
    var firstShown: CGFloat = 0
    var shownCount: Int?

    private var usable: CGFloat { max(0, length - startPadding - endPadding) }

    var bandWidth: CGFloat? {
        if case .band(let values) = kind { return usable / CGFloat(max(1, shownCount ?? values.count)) }
        return nil
    }

    private func transformed(_ v: Double, _ transform: ScaleType.Kind) -> Double {
        switch transform {
        case .log: return v > 0 ? Foundation.log10(v) : 0
        case .power(let e): return v < 0 ? -pow(-v, e) : pow(v, e)
        case .symmetricLog(let slope):
            return (v < 0 ? -1.0 : 1.0) * Foundation.log1p(abs(v) * slope)
        default: return v
        }
    }

    private func inverted(_ v: Double, _ transform: ScaleType.Kind) -> Double {
        switch transform {
        case .log: return pow(10, v)
        case .power(let e): return v < 0 ? -pow(-v, 1 / e) : pow(v, 1 / e)
        case .symmetricLog(let slope):
            return (v < 0 ? -1.0 : 1.0) * Foundation.expm1(abs(v)) / slope
        default: return v
        }
    }

    /// The position of a number or date on a continuous scale.
    func position(scalar: Double) -> CGFloat {
        guard case .continuous(let lower, let upper, let transform) = kind else { return 0 }
        let a = transformed(lower, transform), b = transformed(upper, transform)
        let f = b == a ? 0.5 : (transformed(scalar, transform) - a) / (b - a)
        let p = startPadding + CGFloat(f) * usable
        return flipped ? length - p : p
    }

    /// The middle of a value's place.
    func position(_ value: Datum) -> CGFloat? {
        switch kind {
        case .band(let values):
            guard let i = values.firstIndex(of: value), let width = bandWidth else { return nil }
            return startPadding + (CGFloat(i) - firstShown + 0.5) * width
        case .continuous:
            guard let v = value.scalar else { return nil }
            return position(scalar: v)
        }
    }

    func range(_ value: Datum) -> ClosedRange<CGFloat>? {
        guard let p = position(value) else { return nil }
        let half = (bandWidth ?? 0) / 2
        return (p - half)...(p + half)
    }

    func value(at position: CGFloat) -> Datum? {
        switch kind {
        case .band(let values):
            guard let width = bandWidth, width > 0 else { return nil }
            let i = Int(((position - startPadding) / width + firstShown).rounded(.down))
            return values.indices.contains(i) ? values[i] : nil
        case .continuous(let lower, let upper, let transform):
            guard usable > 0 else { return nil }
            let p = flipped ? length - position : position
            let f = Double((p - startPadding) / usable)
            let a = transformed(lower, transform), b = transformed(upper, transform)
            let v = inverted(a + f * (b - a), transform)
            return isDate ? .date(Date(timeIntervalSinceReferenceDate: v)) : .number(v)
        }
    }
}

struct Tick {
    var value: Datum
    var label: String
    var position: CGFloat
}

private func niceStep(_ raw: Double) -> Double {
    guard raw > 0, raw.isFinite else { return 1 }
    let magnitude = pow(10, floor(Foundation.log10(raw)))
    let normalized = raw / magnitude
    let nice: Double = normalized < 1.5 ? 1 : normalized < 3 ? 2 : normalized < 7 ? 5 : 10
    return nice * magnitude
}

/// Calendar steps for date axes, smallest first, with their length in seconds.
private let dateSteps: [(Calendar.Component, Int, Double)] = [
    (.second, 1, 1), (.second, 15, 15), (.minute, 1, 60), (.minute, 5, 300), (.minute, 15, 900), (.minute, 30, 1800),
    (.hour, 1, 3600), (.hour, 3, 10800), (.hour, 6, 21600), (.hour, 12, 43200), (.day, 1, 86400), (.day, 2, 172800),
    (.weekOfYear, 1, 604800), (.weekOfYear, 2, 1209600), (.month, 1, 2629800), (.month, 3, 7889400), (.month, 6, 15778800),
    (.year, 1, 31557600), (.year, 2, 63115200), (.year, 5, 157788000), (.year, 10, 315576000),
]

private func calendarDates(from lower: Double, to upper: Double, component: Calendar.Component, count: Int, calendar: Calendar) -> [Date] {
    let start = Date(timeIntervalSinceReferenceDate: lower)
    guard var date = calendar.dateInterval(of: component, for: start)?.start else { return [] }
    var result: [Date] = []
    while date.timeIntervalSinceReferenceDate <= upper && result.count < 500 {
        if date.timeIntervalSinceReferenceDate >= lower { result.append(date) }
        guard let next = calendar.date(byAdding: component, value: count, to: date), next > date else { break }
        date = next
    }
    return result
}

/// The values marked on an axis, and their labels.
func ticks(for scale: PositionScale, values: AxisMarkValues) -> [Tick] {
    func tick(_ value: Datum, _ label: String) -> Tick? {
        guard let position = scale.position(value) else { return nil }
        if scale.window != nil && (position < -0.5 || position > scale.length + 0.5) { return nil }
        return Tick(value: value, label: label, position: position)
    }
    if case .values(let list) = values.kind {
        return list.compactMap { tick($0, $0.name) }
    }
    switch scale.kind {
    case .band(let list):
        return list.compactMap { tick($0, $0.name) }
    case .continuous(let lower, let upper, let transform):
        var desired = max(2, Int(scale.length / 60))
        desired = min(desired, 6)
        if case .automatic(let count?) = values.kind { desired = max(1, count) }
        if scale.isDate {
            var component = Calendar.Component.day
            var count = 1
            var seconds = 86400.0
            var calendar = Calendar.autoupdatingCurrent
            if case .calendar(let c, let n, let cal) = values.kind {
                component = c; count = n; calendar = cal
                seconds = (dateSteps.first { $0.0 == c }?.2 ?? 86400) * Double(n)
            } else {
                let step = dateSteps.first { (upper - lower) / $0.2 <= Double(desired) } ?? dateSteps[dateSteps.count - 1]
                component = step.0; count = step.1; seconds = step.2
            }
            return calendarDates(from: lower, to: upper, component: component, count: count, calendar: calendar).compactMap {
                tick(.date($0), formatDate($0, step: seconds))
            }
        }
        if case .log = transform, lower > 0 {
            return stride(from: ceil(Foundation.log10(lower)), through: floor(Foundation.log10(upper)), by: 1).compactMap {
                let v = pow(10, $0)
                return tick(.number(v), formatNumber(v))
            }
        }
        var step = niceStep((upper - lower) / Double(desired))
        if case .step(let s) = values.kind, s > 0 { step = s }
        guard (upper - lower) / step < 500 else { return [] }
        var result: [Tick] = []
        var i = (lower / step).rounded(.up)
        while i * step <= upper + step * 1e-9 {
            let v = i * step == 0 ? 0 : i * step
            if let t = tick(.number(v), formatNumber(v)) { result.append(t) }
            i += 1
        }
        return result
    }
}

/// The values of one dimension of the marks, and what the scale has to hold.
struct DimensionData {
    var values: [Datum] = []
    /// Bars and areas grow from zero.
    var fromZero = false

    var isCategorical: Bool { values.contains { if case .category = $0 { return true }; return false } }
    var isDate: Bool { values.contains { if case .date = $0 { return true }; return false } }
}

func makeScale(_ data: DimensionData, _ configuration: AxisConfiguration, flipped: Bool, halfSlot: Double) -> PositionScale? {
    var reversed = false
    var includesZero = true
    var explicit: [Datum]?
    var modify: (([Datum]) -> [Datum])?
    switch configuration.domain {
    case .values(let v): explicit = v
    case .automatic(let zero, let r, let m):
        includesZero = zero ?? true
        reversed = r
        modify = m
    case nil: break
    }
    var values = explicit ?? data.values
    var kind = configuration.type?.kind
    let categorical = values.contains { if case .category = $0 { return true }; return false }
    let isDate = values.contains { if case .date = $0 { return true }; return false }
    if values.isEmpty { return nil }
    if categorical || kind.map({ if case .category = $0 { return true }; return false }) == true {
        var seen = Set<Datum>()
        var unique = values.filter { seen.insert($0).inserted }
        if let modify { unique = modify(unique) }
        if reversed { unique.reverse() }
        return PositionScale(kind: .band(unique), length: 0, flipped: false, startPadding: configuration.startPadding, endPadding: configuration.endPadding)
    }
    if let modify { values = modify(values) }
    let scalars = values.compactMap { $0.scalar }.filter { $0.isFinite }
    guard var lower = scalars.min(), var upper = scalars.max() else { return nil }
    if case .log = kind {
        lower = max(lower, .leastNormalMagnitude)
        upper = max(upper, lower * 10)
    }
    if explicit == nil {
        lower -= halfSlot
        upper += halfSlot
        if isDate {
            if halfSlot == 0 {
                let pad = upper > lower ? (upper - lower) * 0.03 : 43200
                lower -= pad
                upper += pad
            }
        } else if case .log = kind {
        } else {
            if (includesZero || data.fromZero) && lower > 0 { lower = 0 }
            if (includesZero || data.fromZero) && upper < 0 { upper = 0 }
            if upper == lower { upper = lower + 1 }
            let step = niceStep((upper - lower) / 5)
            lower = floor(lower / step + 1e-9) * step
            upper = ceil(upper / step - 1e-9) * step
        }
    }
    if upper == lower { upper = lower + 1 }
    if reversed { swap(&lower, &upper) }
    if kind == nil { kind = isDate ? .date : .linear }
    return PositionScale(kind: .continuous(lower: lower, upper: upper, transform: kind!), length: 0, flipped: flipped, isDate: isDate,
                         startPadding: configuration.startPadding, endPadding: configuration.endPadding)
}

/// The default series colours, in the order series are first seen.
let seriesColors: [Color] = [.blue, .green, .orange, .purple, .red, .cyan, .yellow]

struct LegendEntry: Identifiable {
    let id: Int
    let name: String
    let style: AnyShapeStyle
}

struct ChartLayout {
    var plot = CGRect.zero
    var x: PositionScale?
    var y: PositionScale?
    var legend: [LegendEntry] = []

    func style(for key: String) -> AnyShapeStyle? { legend.first { $0.name == key }?.style }
}
//%% Render.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Draws a chart: scales from the marks, then gridlines, marks, axis labels and the legend as SwiftUI shapes and texts.

import Foundation
import SwiftUI

struct PathShape: Shape {
    let shape: Path
    func path(in rect: CGRect) -> Path { shape }
}

struct ChartRenderer: View {
    let marks: [Mark]
    let configuration: ChartConfiguration
    @State private var position: Datum?
    @State private var dragOrigin: Double?

    var body: some View {
        GeometryReader { geometry in
            ChartDrawing(marks: marks, configuration: configuration, size: geometry.size,
                         scroll: ScrollState(position: $position, dragOrigin: $dragOrigin)).view
        }
        .frame(minWidth: 0, idealWidth: 200, minHeight: 0, idealHeight: 200)
    }
}

private struct Element: Identifiable {
    let id: Int
    let view: AnyView
}

private struct Layers: View {
    let elements: [Element]
    let size: CGSize

    var body: some View {
        ZStack(alignment: .topLeading) {
            SwiftUI.ForEach(elements) { $0.view }
        }
        .frame(width: size.width, height: size.height, alignment: .topLeading)
    }
}

private struct Canvasful {
    var elements: [Element] = []
    let size: CGSize

    mutating func add<V: View>(_ view: V) {
        elements.append(Element(id: elements.count, view: AnyView(view)))
    }

    /// Styles such as gradients span the whole canvas; otherwise they span the path that is filled.
    /// QUIRK: a rectangle mark's styles span the mark, not the plot, unless it asks (black-box observation on macOS
    /// 26.7.3 (tier 2), swiftui_gui_charts_marks). GUESS: the other mark types do the same.
    var stylesSpanCanvas = true

    mutating func fill(_ path: Path, _ style: AnyShapeStyle, opacity: Double = 1) {
        guard !path.isEmpty else { return }
        if stylesSpanCanvas {
            add(PathShape(shape: path).fill(style).frame(width: size.width, height: size.height).opacity(opacity))
            return
        }
        // Whole points, so that the path keeps its place.
        let box = path.boundingRect.integral
        add(PathShape(shape: path.offsetBy(dx: -box.minX, dy: -box.minY)).fill(style).frame(width: box.width, height: box.height)
            .position(x: box.midX, y: box.midY).frame(width: size.width, height: size.height).opacity(opacity))
    }

    mutating func stroke(_ path: Path, _ style: AnyShapeStyle, _ stroke: StrokeStyle, opacity: Double = 1) {
        fill(path.strokedPath(stroke), style, opacity: opacity)
    }

    /// What was drawn for one mark, with the effects that apply to the mark as a whole.
    func applying(_ mark: Mark, frame: CGRect, mask: Canvasful?) -> Canvasful {
        if mask == nil && mark.clip == nil && mark.shadow == nil && mark.blendMode == nil { return self }
        var view = AnyView(Layers(elements: elements, size: size))
        if let mask { view = AnyView(view.mask(Layers(elements: mask.elements, size: size))) }
        if let clip = mark.clip { view = AnyView(view.clipShape(PathShape(shape: clip.path(frame)), style: clip.style)) }
        if let shadow = mark.shadow { view = AnyView(view.shadow(color: shadow.color, radius: shadow.radius, x: shadow.x, y: shadow.y)) }
        if let mode = mark.blendMode { view = AnyView(view.blendMode(mode)) }
        var result = Canvasful(size: size)
        result.add(view)
        return result
    }

    /// Puts another canvas on top, as one view when there is something to apply to it.
    mutating func add(_ other: Canvasful, applying modifiers: [(AnyView) -> AnyView]) {
        if modifiers.isEmpty {
            for element in other.elements { add(element.view) }
        } else if !other.elements.isEmpty {
            add(modifiers.reduce(AnyView(Layers(elements: other.elements, size: other.size).compositingGroup())) { $1($0) })
        }
    }

    /// Puts the marks on top in order; neighbours of one group become one view.
    /// A group whose marks `zIndex` separates becomes several layers.
    mutating func add(_ drawn: [(Canvasful, ArraySlice<MarkGroup>)]) {
        var i = 0
        while i < drawn.count {
            guard let group = drawn[i].1.last else {
                for element in drawn[i].0.elements { add(element.view) }
                i += 1
                continue
            }
            var members: [(Canvasful, ArraySlice<MarkGroup>)] = []
            while i < drawn.count && drawn[i].1.last === group {
                members.append((drawn[i].0, drawn[i].1.dropLast()))
                i += 1
            }
            var inner = Canvasful(size: size)
            inner.add(members)
            add(group.apply(AnyView(Layers(elements: inner.elements, size: size).compositingGroup())))
        }
    }
}

/// An estimate of the width of a label in the axis font; there is no text measurement before layout.
private func textWidth(_ s: String) -> CGFloat { CGFloat(s.count) * 6 + 2 }

private let labelFont = Font.system(size: 10)
private let labelHeight: CGFloat = 14
private let gridStyle = AnyShapeStyle(Color.gray.opacity(0.3))
private let labelStyle = Color.gray

private struct Extent {
    var lower: CGFloat
    var upper: CGFloat
    var middle: CGFloat { (lower + upper) / 2 }
    var length: CGFloat { upper - lower }
}

/// Where a stacked bar or area starts and ends, in data units.
private struct Span {
    var base: Double
    var top: Double
}

@MainActor private struct ChartDrawing {
    var marks: [Mark]
    let configuration: ChartConfiguration
    let size: CGSize
    let scroll: ScrollState

    private var spans: [Int: Span] = [:]
    private var horizontal = false
    private var halfSlotX = 0.0
    private var halfSlotY = 0.0

    init(marks: [Mark], configuration: ChartConfiguration, size: CGSize, scroll: ScrollState) {
        self.scroll = scroll
        self.marks = marks
        self.configuration = configuration
        self.size = size
    }

    // MARK: Data

    private mutating func stack() {
        let bars = marks.filter { $0.kind == .bar || $0.kind == .area }
        let yCategorical = bars.contains { if case .category? = $0.y { return true }; return false }
        let xCategorical = bars.contains { if case .category? = $0.x { return true }; return false }
        horizontal = yCategorical && !xCategorical

        var positive: [String: Double] = [:]
        var negative: [String: Double] = [:]
        var totals: [String: Double] = [:]
        var keys: [Int: String] = [:]
        for (i, mark) in marks.enumerated() where mark.kind == .bar || mark.kind == .area {
            let along = horizontal ? mark.x : mark.y
            let end = horizontal ? mark.xEnd : mark.yEnd
            let across = horizontal ? mark.y : mark.x
            guard let value = along?.scalar, end == nil else { continue }
            guard mark.stacking != .unstacked else { continue }
            let key = "\(mark.kind)|\(String(describing: across))|\(mark.positionKey ?? "")"
            keys[i] = key
            totals[key, default: 0] += abs(value)
        }
        for (i, mark) in marks.enumerated() {
            guard let key = keys[i], let value = (horizontal ? mark.x : mark.y)?.scalar else { continue }
            let v = mark.stacking == .normalized ? (totals[key]! == 0 ? 0 : value / totals[key]!) : value
            let base = v < 0 ? negative[key, default: 0] : positive[key, default: 0]
            spans[i] = Span(base: base, top: base + v)
            if v < 0 { negative[key] = base + v } else { positive[key] = base + v }
        }
        for (i, mark) in marks.enumerated() where mark.stacking == .center {
            guard let key = keys[i], let span = spans[i] else { continue }
            let shift = totals[key]! / 2
            spans[i] = Span(base: span.base - shift, top: span.top - shift)
        }
    }

    private func dimension(_ horizontalAxis: Bool) -> DimensionData {
        var data = DimensionData()
        for (i, mark) in marks.enumerated() {
            let isValueAxis = horizontalAxis == horizontal
            if let span = spans[i], isValueAxis {
                data.values += [.number(span.base), .number(span.top)]
                data.fromZero = true
                continue
            }
            if let v = horizontalAxis ? mark.x : mark.y { data.values.append(v) }
            if let v = horizontalAxis ? mark.xEnd : mark.yEnd { data.values.append(v) }
            if (mark.kind == .bar || mark.kind == .area) && isValueAxis && (horizontalAxis ? mark.xEnd : mark.yEnd) == nil {
                data.fromZero = true
            }
        }
        return data
    }

    /// Half the distance between neighbouring bars on a continuous axis, so that the outer bars fit.
    private func halfSlot(_ horizontalAxis: Bool) -> Double {
        guard horizontalAxis != horizontal else { return 0 }
        let values = marks.compactMap { mark -> Double? in
            guard mark.kind == .bar || mark.kind == .rectangle else { return nil }
            guard (horizontalAxis ? mark.xEnd : mark.yEnd) == nil else { return nil }
            return (horizontalAxis ? mark.x : mark.y)?.scalar
        }
        let sorted = Set(values).sorted()
        guard let first = sorted.first else { return 0 }
        let gaps = zip(sorted.dropFirst(), sorted).map { $0 - $1 }
        return (gaps.min() ?? max(1, abs(first) * 0.1)) / 2
    }

    // MARK: Styles

    private func legendEntries() -> [LegendEntry] {
        var keys: [Datum] = configuration.styles.domain ?? []
        for mark in marks {
            if let key = mark.styleKey, !keys.contains(key) { keys.append(key) }
        }
        guard marks.contains(where: { $0.styleKey != nil }) else { return [] }
        return keys.enumerated().map { i, key in
            var style = configuration.styles.mapping?(key)
            if style == nil, let range = configuration.styles.range, !range.isEmpty { style = range[i % range.count] }
            return LegendEntry(id: i, name: key.name, style: style ?? AnyShapeStyle(seriesColors[i % seriesColors.count]))
        }
    }

    private func style(of mark: Mark, _ layout: ChartLayout) -> AnyShapeStyle {
        if let style = mark.style { return style }
        if let key = mark.styleKey, let style = layout.style(for: key.name) { return style }
        return AnyShapeStyle(Color.blue)
    }

    // MARK: Axes

    private func specs(_ axis: AxisConfiguration) -> [AxisSpec] {
        axis.specs ?? [AxisSpec(position: .automatic, values: .automatic, items: { _ in
            [AxisItem(kind: .gridLine), AxisItem(kind: .label(nil, text: nil))]
        })]
    }

    private func marked(_ scale: PositionScale, _ spec: AxisSpec) -> [(Tick, [AxisItem])] {
        let list = ticks(for: scale, values: spec.values)
        return list.enumerated().map { i, tick in (tick, spec.items(AxisValue(datum: tick.value, index: i, count: list.count))) }
    }

    private func labelWidth(_ scale: PositionScale, _ axis: AxisConfiguration) -> CGFloat {
        var width: CGFloat = 0
        for spec in specs(axis) {
            for (tick, items) in marked(scale, spec) {
                for item in items {
                    if case .label(let view, let text) = item.kind {
                        width = max(width, view != nil ? 32 : textWidth(text ?? tick.label))
                    }
                }
            }
        }
        return width
    }

    private func leading(_ axis: AxisConfiguration, _ side: String = "leading") -> Bool {
        specs(axis).contains { $0.position.name == side }
    }

    // MARK: Geometry

    private func extent(_ mark: Mark, horizontalAxis: Bool, scale: PositionScale?, length: CGFloat, groups: [String]) -> Extent {
        let start = horizontalAxis ? mark.fixedXStart : mark.fixedYStart
        let end = horizontalAxis ? mark.fixedXEnd : mark.fixedYEnd
        let value = horizontalAxis ? mark.x : mark.y
        let upper = horizontalAxis ? mark.xEnd : mark.yEnd
        let dimension = horizontalAxis ? mark.width : mark.height
        let automatic: CGFloat = mark.kind == .bar ? 0.8 : 1
        guard let value, let scale else { return Extent(lower: start ?? 0, upper: end ?? length) }
        if let upper, let a = scale.position(value), let b = scale.position(upper) {
            var result = Extent(lower: min(a, b), upper: max(a, b))
            // A date with a unit covers the unit, with the usual gap between neighbours.
            if case .date = value, mark.kind == .bar, horizontalAxis != horizontal {
                let width = dimension.resolve(in: result.length, automatic: automatic)
                result = Extent(lower: result.middle - width / 2, upper: result.middle + width / 2)
            }
            return result
        }
        guard var center = scale.position(value) else { return Extent(lower: 0, upper: 0) }
        var slot = scale.bandWidth ?? 0
        if slot == 0 {
            let half = horizontalAxis ? halfSlotX : halfSlotY
            if half > 0, let v = value.scalar { slot = abs(scale.position(scalar: v + half) - scale.position(scalar: v - half)) }
            if slot == 0 { slot = 10 }
        }
        var width = dimension.resolve(in: slot, automatic: automatic)
        if let key = mark.positionKey, let index = groups.firstIndex(of: key), horizontalAxis != horizontal {
            let each = width / CGFloat(groups.count)
            center += -width / 2 + each * (CGFloat(index) + 0.5)
            width = each
        }
        return Extent(lower: center - width / 2, upper: center + width / 2)
    }

    private func valueExtent(_ index: Int, _ mark: Mark, horizontalAxis: Bool, scale: PositionScale?, length: CGFloat) -> Extent {
        guard let scale else { return Extent(lower: 0, upper: length) }
        if let span = spans[index] {
            let a = scale.position(scalar: span.base), b = scale.position(scalar: span.top)
            return Extent(lower: min(a, b), upper: max(a, b))
        }
        let value = horizontalAxis ? mark.x : mark.y
        let end = horizontalAxis ? mark.xEnd : mark.yEnd
        guard let value, let a = scale.position(value) else { return Extent(lower: 0, upper: length) }
        let b: CGFloat
        if let end, let p = scale.position(end) {
            b = p
        } else if case .continuous(let lower, let upper, _) = scale.kind {
            b = scale.position(scalar: min(max(0, min(lower, upper)), max(lower, upper)))
        } else {
            b = horizontalAxis ? 0 : length
        }
        return Extent(lower: min(a, b), upper: max(a, b))
    }

    private func point(_ mark: Mark, _ layout: ChartLayout) -> CGPoint {
        let x = mark.x.flatMap { layout.x?.position($0) } ?? mark.fixedXStart ?? layout.plot.width / 2
        let y = mark.y.flatMap { layout.y?.position($0) } ?? mark.fixedYStart ?? layout.plot.height / 2
        return CGPoint(x: x + mark.offset.width, y: y + mark.offset.height)
    }

    /// QUIRK: `yStart` moves the upper edge on screen and `yEnd` the lower one, whatever the values are, and only marks
    /// that span a range have them (black-box observation on macOS 26.7.3 (tier 2), swiftui_gui_charts_marks).
    private func offsetEnds(_ ys: Extent, _ mark: Mark) -> Extent {
        guard mark.yEnd != nil || mark.fixedYStart != nil || mark.fixedYEnd != nil else { return ys }
        return Extent(lower: ys.lower + mark.startOffset, upper: ys.upper + mark.endOffset)
    }

    // MARK: Lines

    private func extend(_ path: inout Path, _ points: [CGPoint], _ method: InterpolationMethod) {
        guard points.count > 1 else { return }
        switch method.storage {
        case .linear:
            for p in points.dropFirst() { path.addLine(to: p) }
        case .step(let t):
            for (a, b) in zip(points, points.dropFirst()) {
                let x = a.x + (b.x - a.x) * t
                path.addLine(to: CGPoint(x: x, y: a.y))
                path.addLine(to: CGPoint(x: x, y: b.y))
                path.addLine(to: b)
            }
        case .cardinal, .catmullRom:
            var factor: CGFloat = 1.0 / 6
            if case .cardinal(let tension) = method.storage { factor = (1 - tension) / 6 }
            for i in 0..<(points.count - 1) {
                let p0 = points[max(0, i - 1)], p1 = points[i], p2 = points[i + 1], p3 = points[min(points.count - 1, i + 2)]
                path.addCurve(to: p2, control1: CGPoint(x: p1.x + (p2.x - p0.x) * factor, y: p1.y + (p2.y - p0.y) * factor),
                              control2: CGPoint(x: p2.x - (p3.x - p1.x) * factor, y: p2.y - (p3.y - p1.y) * factor))
            }
        case .monotone:
            // Fritsch-Carlson tangents: the curve never overshoots the data.
            let slopes = zip(points, points.dropFirst()).map { a, b in b.x == a.x ? 0 : (b.y - a.y) / (b.x - a.x) }
            var tangents = [CGFloat](repeating: 0, count: points.count)
            tangents[0] = slopes[0]
            tangents[points.count - 1] = slopes[slopes.count - 1]
            for i in 1..<(points.count - 1) {
                tangents[i] = slopes[i - 1] * slopes[i] <= 0 ? 0 : 2 / (1 / slopes[i - 1] + 1 / slopes[i])
            }
            for i in 0..<(points.count - 1) {
                let a = points[i], b = points[i + 1]
                let third = (b.x - a.x) / 3
                path.addCurve(to: b, control1: CGPoint(x: a.x + third, y: a.y + tangents[i] * third),
                              control2: CGPoint(x: b.x - third, y: b.y - tangents[i + 1] * third))
            }
        }
    }

    // MARK: Marks

    private func drawSymbol(_ mark: Mark, at center: CGPoint, _ layout: ChartLayout, symbols: [String], into canvas: inout Canvasful) -> CGRect {
        let side = (mark.symbolArea ?? 50).squareRoot()
        let rect = CGRect(x: center.x - side / 2, y: center.y - side / 2, width: side, height: side)
        if let view = mark.symbolView {
            canvas.add(view.position(x: center.x, y: center.y).frame(width: canvas.size.width, height: canvas.size.height))
            return rect
        }
        var shape = mark.symbol
        if shape == nil, let key = mark.symbolKey, let index = symbols.firstIndex(of: key) {
            let all: [BasicChartSymbolShape] = [.circle, .square, .triangle, .diamond, .pentagon, .plus, .cross, .asterisk]
            shape = AnyChartSymbolShape(all[index % all.count])
        }
        canvas.fill((shape ?? AnyChartSymbolShape(BasicChartSymbolShape.circle)).path(in: rect), style(of: mark, layout), opacity: mark.opacity)
        return rect
    }

    private func draw(_ layout: ChartLayout, into canvas: inout Canvasful) -> [(Annotation, CGRect)] {
        var annotations: [(Annotation, CGRect)] = []
        let width = layout.plot.width, height = layout.plot.height
        var groups: [String] = []
        var symbols: [String] = []
        for mark in marks {
            if let key = mark.positionKey, !groups.contains(key) { groups.append(key) }
            if let key = mark.symbolKey, !symbols.contains(key) { symbols.append(key) }
        }
        let order = marks.indices.sorted { marks[$0].zIndex != marks[$1].zIndex ? marks[$0].zIndex < marks[$1].zIndex : $0 < $1 }
        // Marks of one line or area are joined, whatever lies between them in the content.
        func seriesKey(_ m: Mark) -> String {
            "\(m.kind)|\(m.styleKey?.name ?? "")|\(m.series ?? "")|\(m.symbolKey ?? "")|\(m.positionKey ?? "")"
        }
        var series: [String: [Int]] = [:]
        for i in order where marks[i].kind == .line || marks[i].kind == .area {
            series[seriesKey(marks[i]), default: []].append(i)
        }
        let sectors = order.filter { marks[$0].kind == .sector }
        let total = sectors.reduce(0.0) { $0 + abs(marks[$1].angle ?? 0) }
        var turned = 0.0
        let lineKeys = order.compactMap { marks[$0].lineStyleKey }.reduce(into: [String]()) { if !$0.contains($1) { $0.append($1) } }

        var drawn: [(Canvasful, ArraySlice<MarkGroup>)] = []
        for i in order {
            let mark = marks[i]
            let move = CGAffineTransform(translationX: mark.offset.width, y: mark.offset.height)
            var bounds: CGRect?
            var layer = Canvasful(size: canvas.size)
            layer.stylesSpanCanvas = mark.alignsStyleWithPlot
            switch mark.kind {
            case .bar, .rectangle:
                let xs: Extent, ys: Extent
                if mark.kind == .bar && !horizontal {
                    xs = extent(mark, horizontalAxis: true, scale: layout.x, length: width, groups: groups)
                    ys = mark.y == nil ? Extent(lower: mark.fixedYStart ?? 0, upper: mark.fixedYEnd ?? height)
                        : valueExtent(i, mark, horizontalAxis: false, scale: layout.y, length: height)
                } else if mark.kind == .bar {
                    ys = extent(mark, horizontalAxis: false, scale: layout.y, length: height, groups: groups)
                    xs = mark.x == nil ? Extent(lower: mark.fixedXStart ?? 0, upper: mark.fixedXEnd ?? width)
                        : valueExtent(i, mark, horizontalAxis: true, scale: layout.x, length: width)
                } else {
                    xs = extent(mark, horizontalAxis: true, scale: layout.x, length: width, groups: groups)
                    ys = extent(mark, horizontalAxis: false, scale: layout.y, length: height, groups: groups)
                }
                let moved = offsetEnds(ys, mark)
                let rect = CGRect(x: xs.lower, y: moved.lower, width: max(0, xs.length), height: max(0, moved.length))
                let radius = min(mark.cornerRadius, rect.width / 2, rect.height / 2)
                let path = radius > 0 ? Path(roundedRect: rect, cornerRadius: radius) : Path(rect)
                layer.fill(path.applying(move), style(of: mark, layout), opacity: mark.opacity)
                bounds = rect.applying(move)
            case .rule:
                var path = Path()
                if mark.x != nil && mark.xEnd == nil {
                    let x = mark.x.flatMap { layout.x?.position($0) } ?? 0
                    let ys: Extent
                    if let y = mark.y, let end = mark.yEnd, let a = layout.y?.position(y), let b = layout.y?.position(end) {
                        ys = Extent(lower: min(a, b), upper: max(a, b))
                    } else {
                        ys = Extent(lower: mark.fixedYStart ?? 0, upper: mark.fixedYEnd ?? height)
                    }
                    let moved = offsetEnds(ys, mark)
                    path.move(to: CGPoint(x: x, y: moved.lower))
                    path.addLine(to: CGPoint(x: x, y: moved.upper))
                } else {
                    let y = mark.y.flatMap { layout.y?.position($0) } ?? mark.fixedYStart ?? height / 2
                    var xs = Extent(lower: mark.fixedXStart ?? 0, upper: mark.fixedXEnd ?? width)
                    if let x = mark.x, let end = mark.xEnd, let a = layout.x?.position(x), let b = layout.x?.position(end) {
                        xs = Extent(lower: min(a, b), upper: max(a, b))
                    }
                    path.move(to: CGPoint(x: xs.lower, y: y))
                    path.addLine(to: CGPoint(x: xs.upper, y: y))
                }
                path = path.applying(move)
                layer.stroke(path, style(of: mark, layout), mark.lineStyle ?? StrokeStyle(lineWidth: 1), opacity: mark.opacity)
                bounds = path.boundingRect
            case .point:
                bounds = drawSymbol(mark, at: point(mark, layout), layout, symbols: symbols, into: &layer)
            case .line:
                let key = seriesKey(mark)
                if series[key]?.first == i {
                    let points = series[key]!.map { point(marks[$0], layout) }
                    var path = Path()
                    path.move(to: points[0])
                    extend(&path, points, mark.interpolation)
                    var stroke = mark.lineStyle ?? StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round)
                    if mark.lineStyle == nil, let k = mark.lineStyleKey, let n = lineKeys.firstIndex(of: k), n > 0 {
                        stroke.dash = [[6, 3], [2, 2], [8, 3, 2, 3]][(n - 1) % 3]
                    }
                    layer.stroke(path, style(of: mark, layout), stroke, opacity: mark.opacity)
                }
                if mark.showsSymbol { _ = drawSymbol(mark, at: point(mark, layout), layout, symbols: symbols, into: &layer) }
                let p = point(mark, layout)
                bounds = CGRect(x: p.x, y: p.y, width: 0, height: 0)
            case .area:
                let key = seriesKey(mark)
                if series[key]?.first == i {
                    var upper: [CGPoint] = [], lower: [CGPoint] = []
                    for j in series[key]! {
                        let m = marks[j]
                        if let end = m.xEnd, let y = m.y, let a = m.x.flatMap({ layout.x?.position($0) }),
                           let b = layout.x?.position(end), let p = layout.y?.position(y) {
                            upper.append(CGPoint(x: b, y: p))
                            lower.append(CGPoint(x: a, y: p))
                            continue
                        }
                        let x = m.x.flatMap { layout.x?.position($0) } ?? 0
                        let ys = valueExtent(j, m, horizontalAxis: false, scale: layout.y, length: height)
                        var top = ys.lower, base = ys.upper
                        if let span = spans[j], let scale = layout.y {
                            top = scale.position(scalar: span.top)
                            base = scale.position(scalar: span.base)
                        } else if m.yEnd == nil, (m.y?.scalar ?? 0) < 0 {
                            (top, base) = (base, top)
                        }
                        upper.append(CGPoint(x: x, y: top))
                        lower.append(CGPoint(x: x, y: base))
                    }
                    var path = Path()
                    path.move(to: upper[0])
                    extend(&path, upper, mark.interpolation)
                    let back = Array(lower.reversed())
                    path.addLine(to: back[0])
                    extend(&path, back, mark.interpolation)
                    path.closeSubpath()
                    layer.fill(path.applying(move), style(of: mark, layout), opacity: mark.opacity)
                }
                let p = point(mark, layout)
                bounds = CGRect(x: p.x, y: p.y, width: 0, height: 0)
            case .sector:
                guard total > 0 else { break }
                let center = CGPoint(x: width / 2 + mark.offset.width, y: height / 2 + mark.offset.height)
                let radius = min(width, height) / 2
                let outer: CGFloat
                switch mark.outerRadius.storage {
                case .automatic: outer = radius
                case .fixed(let v): outer = v
                case .ratio(let v): outer = radius * v
                case .inset(let v): outer = max(0, radius - v)
                }
                let inner: CGFloat
                switch mark.innerRadius.storage {
                case .automatic: inner = 0
                case .fixed(let v): inner = v
                case .ratio(let v): inner = outer * v
                case .inset(let v): inner = max(0, outer - v)
                }
                let sweep = abs(mark.angle ?? 0) / total * 2 * .pi
                let gap = outer > 0 ? Double(mark.angularInset / outer) : 0
                let start = turned - .pi / 2 + gap / 2
                let end = max(start, turned - .pi / 2 + sweep - gap / 2)
                turned += sweep
                var path = Path()
                path.addArc(center: center, radius: outer, startAngle: .radians(start), endAngle: .radians(end), clockwise: false)
                if inner > 0 {
                    path.addArc(center: center, radius: inner, startAngle: .radians(end), endAngle: .radians(start), clockwise: true)
                } else if sweep < 2 * .pi - 1e-9 {
                    path.addLine(to: center)
                }
                path.closeSubpath()
                layer.fill(path, style(of: mark, layout), opacity: mark.opacity)
                let mid = (start + end) / 2
                let r = Double(inner + outer) / 2
                bounds = CGRect(x: center.x + CGFloat(r * cos(mid)), y: center.y + CGFloat(r * sin(mid)), width: 0, height: 0)
            }
            var mask: Canvasful?
            if let content = mark.mask {
                var masking = self
                masking.marks = content
                masking.spans = [:]
                masking.stack()
                var stencil = Canvasful(size: canvas.size)
                _ = masking.draw(layout, into: &stencil)
                mask = stencil
            }
            // A mark without an area of its own, a line for one, is clipped to the plot.
            let frame = bounds.flatMap { $0.isEmpty ? nil : $0 } ?? CGRect(origin: .zero, size: canvas.size)
            drawn.append((layer.applying(mark, frame: frame, mask: mask), mark.groups[...]))
            if let bounds {
                for a in mark.annotations { annotations.append((a, bounds)) }
            }
        }
        canvas.add(drawn)
        return annotations
    }

    // MARK: The whole chart

    var view: AnyView {
        var drawing = self
        return drawing.build()
    }

    private mutating func build() -> AnyView {
        stack()
        halfSlotX = halfSlot(true)
        halfSlotY = halfSlot(false)

        var layout = ChartLayout()
        layout.legend = legendEntries()
        var x = makeScale(dimension(true), configuration.x, flipped: false, halfSlot: halfSlotX)
        var y = makeScale(dimension(false), configuration.y, flipped: true, halfSlot: halfSlotY)

        let showX = x != nil && !configuration.x.hidden
        let showY = y != nil && !configuration.y.hidden

        let showLegend = !configuration.legendHidden && (configuration.legendContent != nil || !layout.legend.isEmpty)
        var legendPlaces: [CGPoint] = []
        var legendHeight: CGFloat = 0
        if showLegend {
            var cursor = CGPoint.zero
            for entry in layout.legend {
                let width = 12 + textWidth(entry.name) + 12
                if cursor.x > 0 && cursor.x + width > size.width { cursor = CGPoint(x: 0, y: cursor.y + labelHeight) }
                legendPlaces.append(cursor)
                cursor.x += width
            }
            legendHeight = cursor.y + labelHeight + 6
        }

        let top: CGFloat = configuration.y.title != nil ? 18 : (showY ? labelHeight / 2 : 0)
        let xTitle: CGFloat = configuration.x.title != nil ? 16 : 0
        let bottom = (showX ? labelHeight + 6 : 0) + xTitle + legendHeight
        let plotHeight = max(0, size.height - top - bottom)

        y?.length = plotHeight
        var left: CGFloat = 0, right: CGFloat = 0
        if showY, let scale = y {
            let width = labelWidth(scale, configuration.y)
            if width > 0 {
                if leading(configuration.y) { left = width + 6 } else { right = width + 6 }
            }
        }
        layout.plot = CGRect(x: left, y: top, width: max(0, size.width - left - right), height: plotHeight)
        x?.length = layout.plot.width
        if configuration.scrollableAxes.contains(.horizontal), let visible = configuration.visibleX {
            x?.show(visible, from: configuration.scrollX?.read() ?? scroll.position.wrappedValue)
        }
        layout.x = x
        layout.y = y

        let plot = layout.plot
        var plotCanvas = Canvasful(size: plot.size)
        var chart = Canvasful(size: size)
        var labels = Canvasful(size: size)

        let sectorsOnly = marks.allSatisfy { $0.kind == .sector }
        if !sectorsOnly {
            if showX, let scale = layout.x {
                var axisLabels = Canvasful(size: size)
                axis(scale, configuration.x, horizontalAxis: true, plot: plot, grid: &plotCanvas, labels: &axisLabels)
                let band = CGRect(x: 0, y: leading(configuration.x, "top") ? 0 : plot.maxY, width: size.width,
                                  height: leading(configuration.x, "top") ? plot.minY : labelHeight + 6)
                add(axisLabels, of: configuration.x, in: band, to: &labels)
            }
            if showY, let scale = layout.y {
                var axisLabels = Canvasful(size: size)
                axis(scale, configuration.y, horizontalAxis: false, plot: plot, grid: &plotCanvas, labels: &axisLabels)
                let band = CGRect(x: left > 0 ? 0 : plot.maxX, y: 0, width: left > 0 ? left : right, height: size.height)
                add(axisLabels, of: configuration.y, in: band, to: &labels)
            }
        }

        let proxy = ChartProxy(layout: layout)
        for (alignment, content) in configuration.backgrounds {
            chart.add(content(proxy).frame(width: size.width, height: size.height, alignment: alignment))
        }

        let annotations = draw(layout, into: &plotCanvas)
        var plotView = AnyView(Layers(elements: plotCanvas.elements, size: plot.size))
        if let scale = layout.x, scale.window != nil { plotView = AnyView(scrolling(plotView, scale)) }
        if let style = configuration.plotStyle { plotView = style(ChartPlotContent(view: plotView)) }
        chart.add(plotView.frame(width: plot.width, height: plot.height).position(x: plot.midX, y: plot.midY)
            .frame(width: size.width, height: size.height))

        for element in labels.elements { chart.add(element.view) }

        for (annotation, bounds) in annotations {
            if layout.x?.window != nil && (bounds.midX < 0 || bounds.midX > plot.width) { continue }
            let rect = bounds.offsetBy(dx: plot.minX, dy: plot.minY)
            let gap = annotation.spacing ?? 3
            var center = CGPoint(x: rect.midX, y: rect.midY)
            switch annotation.position {
            case .overlay: break
            case .bottom: center.y = rect.maxY + gap + labelHeight / 2
            case .leading: center.x = rect.minX - gap - 12
            case .trailing: center.x = rect.maxX + gap + 12
            case .topLeading: center = CGPoint(x: rect.minX, y: rect.minY - gap - labelHeight / 2)
            case .topTrailing: center = CGPoint(x: rect.maxX, y: rect.minY - gap - labelHeight / 2)
            case .bottomLeading: center = CGPoint(x: rect.minX, y: rect.maxY + gap + labelHeight / 2)
            case .bottomTrailing: center = CGPoint(x: rect.maxX, y: rect.maxY + gap + labelHeight / 2)
            default: center.y = rect.minY - gap - labelHeight / 2
            }
            chart.add(PlacedAnnotation(annotation: annotation, center: center, plot: plot, size: size).font(labelFont))
        }

        if let title = configuration.y.title {
            chart.add(title.font(labelFont).frame(width: size.width, height: 16, alignment: .leading)
                .position(x: size.width / 2, y: 8).frame(width: size.width, height: size.height))
        }
        if let title = configuration.x.title {
            chart.add(title.font(labelFont).fixedSize().position(x: plot.midX, y: size.height - legendHeight - 8)
                .frame(width: size.width, height: size.height))
        }

        if showLegend {
            let origin = CGPoint(x: plot.minX, y: size.height - legendHeight + 6)
            if let content = configuration.legendContent {
                chart.add(content.fixedSize().position(x: size.width / 2, y: origin.y + labelHeight / 2)
                    .frame(width: size.width, height: size.height))
            } else {
                for (entry, place) in zip(layout.legend, legendPlaces) {
                    let dot = CGRect(x: origin.x + place.x, y: origin.y + place.y + 3, width: 8, height: 8)
                    chart.fill(Path(ellipseIn: dot), entry.style)
                    let width = textWidth(entry.name)
                    chart.add(Text(entry.name).font(labelFont).foregroundColor(labelStyle).fixedSize()
                        .frame(width: width, alignment: .leading)
                        .position(x: dot.maxX + 4 + width / 2, y: dot.midY).frame(width: size.width, height: size.height))
                }
            }
        }

        for (alignment, content) in configuration.overlays {
            chart.add(content(proxy).frame(width: size.width, height: size.height, alignment: alignment))
        }
        return AnyView(Layers(elements: chart.elements, size: size))
    }

    /// Marks outside the window are cut off, and a drag moves the window.
    private func scrolling(_ plot: AnyView, _ scale: PositionScale) -> some View {
        let scroll = scroll
        let binding = configuration.scrollX
        return plot.clipped().contentShape(Rectangle()).gesture(DragGesture()
            .onChanged { drag in
                let origin = scroll.dragOrigin.wrappedValue ?? scale.window!.leading
                scroll.dragOrigin.wrappedValue = origin
                guard let start = scale.dragged(from: origin, by: drag.translation.width) else { return }
                scroll.position.wrappedValue = start
                binding?.write(start)
            }
            .onEnded { _ in scroll.dragOrigin.wrappedValue = nil })
    }

    /// The ticks and labels of an axis fill `band`; a style of the axis sees just that part of the chart.
    private func add(_ axisLabels: Canvasful, of axis: AxisConfiguration, in band: CGRect, to labels: inout Canvasful) {
        guard let style = axis.style else {
            for element in axisLabels.elements { labels.add(element.view) }
            return
        }
        let part = Layers(elements: axisLabels.elements, size: size).offset(x: -band.minX, y: -band.minY)
            .frame(width: band.width, height: band.height, alignment: .topLeading)
        labels.add(style(ChartAxisContent(view: AnyView(part))).position(x: band.midX, y: band.midY)
            .frame(width: size.width, height: size.height))
    }

    /// Gridlines go into the plot canvas, ticks and labels around it.
    private func axis(_ scale: PositionScale, _ axis: AxisConfiguration, horizontalAxis: Bool, plot: CGRect,
                      grid allGrid: inout Canvasful, labels allLabels: inout Canvasful) {
        for spec in specs(axis) {
            var grid = Canvasful(size: allGrid.size)
            var labels = Canvasful(size: allLabels.size)
            // The gridlines and the labels of a layered axis are styled as two views.
            defer {
                allGrid.add(grid, applying: spec.layers)
                allLabels.add(labels, applying: spec.layers)
            }
            let atStart = horizontalAxis ? spec.position.name == "top" : spec.position.name == "leading"
            var nextFree: CGFloat = -.infinity
            for (tick, items) in marked(scale, spec) {
                let p = tick.position
                for item in items {
                    let style = item.style
                    let centered = item.centered ?? false
                    // On a category axis the lines separate the categories unless they are asked to be centered.
                    let line = centered ? p : p - (scale.bandWidth ?? 0) / 2
                    switch item.kind {
                    case .gridLine:
                        var path = Path()
                        path.move(to: horizontalAxis ? CGPoint(x: line, y: 0) : CGPoint(x: 0, y: line))
                        path.addLine(to: horizontalAxis ? CGPoint(x: line, y: plot.height) : CGPoint(x: plot.width, y: line))
                        grid.stroke(path, style ?? gridStyle, item.stroke ?? StrokeStyle(lineWidth: 0.5))
                    case .tick(let length):
                        let size = length ?? 4
                        var path = Path()
                        if horizontalAxis {
                            let y = atStart ? plot.minY - size : plot.maxY
                            path.move(to: CGPoint(x: plot.minX + line, y: y))
                            path.addLine(to: CGPoint(x: plot.minX + line, y: y + size))
                        } else {
                            let x = atStart ? plot.minX - size : plot.maxX
                            path.move(to: CGPoint(x: x, y: plot.minY + line))
                            path.addLine(to: CGPoint(x: x + size, y: plot.minY + line))
                        }
                        labels.stroke(path, style ?? gridStyle, item.stroke ?? StrokeStyle(lineWidth: 1))
                    case .label(let view, let text):
                        let string = text ?? tick.label
                        let width = view != nil ? 32 : textWidth(string)
                        var center: CGPoint
                        if horizontalAxis {
                            var x = plot.minX + p
                            if view == nil { x = min(max(x, width / 2), labels.size.width - width / 2) }
                            // Labels that would run into each other are left out.
                            if x - width / 2 < nextFree { continue }
                            nextFree = x + width / 2 + 2
                            center = CGPoint(x: x, y: atStart ? plot.minY - 4 - labelHeight / 2 : plot.maxY + 4 + labelHeight / 2)
                        } else {
                            center = CGPoint(x: atStart ? plot.minX - 4 - width / 2 : plot.maxX + 4 + width / 2, y: plot.minY + p)
                        }
                        center.x += item.offset.width
                        center.y += item.offset.height
                        let font = item.font ?? labelFont
                        let foreground = style ?? AnyShapeStyle(labelStyle)
                        if let view {
                            labels.add(view.font(font).foregroundStyle(foreground).fixedSize().position(x: center.x, y: center.y)
                                .frame(width: labels.size.width, height: labels.size.height))
                        } else {
                            labels.add(Text(string).font(font).foregroundStyle(foreground).fixedSize()
                                .frame(width: width, alignment: horizontalAxis ? .center : (atStart ? .trailing : .leading))
                                .position(x: center.x, y: center.y)
                                .frame(width: labels.size.width, height: labels.size.height))
                        }
                    }
                }
            }
        }
    }
}
//%% Shim.swift
// Probe only: what our Charts takes from OpenSwiftUI and Apple's SwiftUI does not offer.
import SwiftUI

private struct ShimContentKey: EnvironmentKey { static var defaultValue: AnyView { AnyView(EmptyView()) } }
extension EnvironmentValues {
    var shimContent: AnyView { get { self[ShimContentKey.self] } set { self[ShimContentKey.self] = newValue } }
}
public struct PlaceholderContentView<Value>: View {
    @Environment(\.shimContent) var content
    public var body: some View { content }
}
public struct PlaceholderModifier<Value, V: View>: ViewModifier {
    let result: V
    public func body(content: Content) -> some View { result.environment(\.shimContent, AnyView(content)) }
}
extension PlaceholderContentView {
    static func withPlaceholderContent<V: View>(@ViewBuilder result: (PlaceholderContentView<Value>) -> V) -> PlaceholderModifier<Value, V> {
        PlaceholderModifier(result: result(.init()))
    }
}
public struct ForEach<Data: RandomAccessCollection, ID: Hashable, Content> {
    enum Generator { case keyPath(KeyPath<Data.Element, ID>) }
    let data: Data
    let content: (Data.Element) -> Content
    init(_ data: Data, idGenerator: Generator, content: @escaping (Data.Element) -> Content) {
        self.data = data
        self.content = content
    }
}
public struct Anchor<Value> {
    let value: Value
    init(fixed value: Value) { self.value = value }
}
extension GeometryProxy {
    public subscript(anchor: Anchor<CGRect>) -> CGRect { anchor.value }
}
//%% test.swift
// Copyright (C) 2026 Lubos Dolezel
//
// Charts.framework: every mark type draws at the place the scales give it, the plot area and positions of ChartProxy agree
// with what is drawn, and the default axes and legend appear. Needs a window server (X11 or Wayland); run by
// run_swiftui_gui.sh (CTest: openswiftui_gui).
import AppKit
import Charts
import SwiftUI

var failures = 0
func check(_ condition: Bool, _ label: String) {
    print(condition ? "ok:" : "FAIL:", label)
    if !condition { failures += 1 }
}
setvbuf(stdout, nil, _IONBF, 0)
let app = NSApplication.shared
app.setActivationPolicy(.regular)

func spin(_ seconds: Double) { RunLoop.main.run(until: Date(timeIntervalSinceNow: seconds)) }

let width = 300, height = 200

/// A rendering of a view, in coordinates whose origin is the top left corner.
struct Picture {
    var bytes: [UInt8]
    var flipped = false

    func color(_ x: Int, _ y: Int) -> (r: Int, g: Int, b: Int) {
        let row = flipped ? height - 1 - y : y
        let o = row * width * 4 + x * 4
        return (Int(bytes[o]), Int(bytes[o + 1]), Int(bytes[o + 2]))
    }
}

func render<V: View>(_ view: V) -> Picture {
    let hosting = NSHostingView(rootView: view.frame(width: CGFloat(width), height: CGFloat(height)).background(Color.white))
    let window = NSWindow(contentRect: NSRect(x: 100, y: 100, width: width, height: height), styleMask: [.titled], backing: .buffered, defer: false)
    window.isReleasedWhenClosed = false
    window.contentView = hosting
    window.makeKeyAndOrderFront(nil)
    spin(0.6)
    hosting.layoutSubtreeIfNeeded()
#if DARLING
    let image = NSBitmapImageRep(bitmapDataPlanes: nil, pixelsWide: numericCast(width), pixelsHigh: numericCast(height), bitsPerSample: 8,
        samplesPerPixel: 4, hasAlpha: true, isPlanar: false, colorSpaceName: "NSDeviceRGBColorSpace", bytesPerRow: numericCast(width * 4), bitsPerPixel: 32)!
    hosting.layer!.render(in: NSGraphicsContext(bitmapImageRep: image)!.cgContext)
    let data = image.bitmapData()!
    let picture = Picture(bytes: Array(UnsafeBufferPointer(start: data, count: width * height * 4)))
#else
    var bytes = [UInt8](repeating: 0, count: width * height * 4)
    bytes.withUnsafeMutableBytes { buffer in
        let context = CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                                space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
        hosting.layer!.render(in: context)
    }
    let picture = Picture(bytes: bytes)
#endif
    window.close()
    return picture
}

let red = Color(.sRGB, red: 1, green: 0, blue: 0)
let green = Color(.sRGB, red: 0, green: 1, blue: 0)
let blue = Color(.sRGB, red: 0, green: 0, blue: 1)

// Which way up the rendering is: a red square in the top left corner.
let marker = render(VStack(spacing: 0) { HStack(spacing: 0) { red.frame(width: 40, height: 40); Spacer() }; Spacer() })
var flip = false
if marker.color(10, 10).g > 100 { flip = true }

func picture<V: View>(_ view: V) -> Picture {
    var p = render(view)
    p.flipped = flip
    return p
}

func isRed(_ c: (r: Int, g: Int, b: Int)) -> Bool { c.r > 180 && c.g < 90 && c.b < 90 }
func isGreen(_ c: (r: Int, g: Int, b: Int)) -> Bool { c.g > 180 && c.r < 90 && c.b < 90 }
func isBlue(_ c: (r: Int, g: Int, b: Int)) -> Bool { c.b > 180 && c.r < 90 && c.g < 90 }
func isWhite(_ c: (r: Int, g: Int, b: Int)) -> Bool { c.r > 240 && c.g > 240 && c.b > 240 }

/// The chart fills the view: no axes, no legend.
func bare<V: View>(_ chart: V) -> some View {
    chart.chartXAxis(.hidden).chartYAxis(.hidden).chartLegend(.hidden)
}

func expect(_ p: Picture, _ x: Int, _ y: Int, _ test: ((r: Int, g: Int, b: Int)) -> Bool, _ what: String) {
    let c = p.color(x, y)
    check(test(c), "\(what) at (\(x), \(y)) \(c)")
}

do {
    struct Item: Identifiable { let id: String; let value: Double }
    let items = [Item(id: "A", value: 10), Item(id: "B", value: 5)]
    let p = picture(bare(Chart(items) { BarMark(x: .value("Name", $0.id), y: .value("Value", $0.value)).foregroundStyle(red) }
        .chartYScale(domain: 0...10)))
    expect(p, 75, 100, isRed, "BarMark: the first bar")
    expect(p, 75, 5, isRed, "BarMark: the first bar reaches the top")
    expect(p, 225, 150, isRed, "BarMark: the second bar is half as high")
    expect(p, 225, 50, isWhite, "BarMark: above the second bar")
    expect(p, 150, 150, isWhite, "BarMark: the gap between bars")
}
do {
    let p = picture(bare(Chart {
        BarMark(x: .value("Name", "A"), y: .value("Value", 5)).foregroundStyle(by: .value("Kind", "low"))
        BarMark(x: .value("Name", "A"), y: .value("Value", 5)).foregroundStyle(by: .value("Kind", "high"))
    }.chartForegroundStyleScale(["low": red, "high": green]).chartYScale(domain: 0...10)))
    expect(p, 150, 150, isRed, "BarMark stacking: the first series at the bottom")
    expect(p, 150, 50, isGreen, "BarMark stacking: the second series on top")
}
do {
    let p = picture(bare(Chart {
        BarMark(x: .value("Name", "A"), y: .value("Value", 10)).foregroundStyle(red).position(by: .value("Kind", "one"))
        BarMark(x: .value("Name", "A"), y: .value("Value", 5)).foregroundStyle(green).position(by: .value("Kind", "two"))
    }.chartYScale(domain: 0...10)))
    expect(p, 90, 50, isRed, "position(by:): the first bar is on the left")
    expect(p, 210, 150, isGreen, "position(by:): the second on the right")
    expect(p, 210, 50, isWhite, "position(by:): above the shorter bar")
}
do {
    let p = picture(bare(Chart {
        BarMark(x: .value("Value", 10), y: .value("Name", "A")).foregroundStyle(red)
        BarMark(x: .value("Value", 5), y: .value("Name", "B")).foregroundStyle(red)
    }.chartXScale(domain: 0...10)))
    expect(p, 250, 50, isRed, "horizontal bars: the first category on top")
    expect(p, 250, 150, isWhite, "horizontal bars: the shorter one")
    expect(p, 100, 150, isRed, "horizontal bars: the second")
}
do {
    let p = picture(bare(Chart {
        LineMark(x: .value("x", 0), y: .value("y", 0)).foregroundStyle(red)
        LineMark(x: .value("x", 10), y: .value("y", 10)).foregroundStyle(red)
    }).chartXScale(domain: 0...10).chartYScale(domain: 0...10))
    expect(p, 150, 100, isRed, "LineMark: the middle of the line")
    expect(p, 150, 40, isWhite, "LineMark: away from the line")
}
do {
    let p = picture(bare(Chart { PointMark(x: .value("x", 5), y: .value("y", 5)).symbolSize(900).foregroundStyle(red) })
        .chartXScale(domain: 0...10).chartYScale(domain: 0...10))
    expect(p, 150, 100, isRed, "PointMark: the point")
    expect(p, 150, 60, isWhite, "PointMark: nothing around it")
}
do {
    let p = picture(bare(Chart {
        AreaMark(x: .value("x", 0), y: .value("y", 5)).foregroundStyle(red)
        AreaMark(x: .value("x", 10), y: .value("y", 5)).foregroundStyle(red)
    }).chartXScale(domain: 0...10).chartYScale(domain: 0...10))
    expect(p, 150, 150, isRed, "AreaMark: below the line")
    expect(p, 150, 50, isWhite, "AreaMark: above the line")
}
do {
    let p = picture(bare(Chart { RuleMark(y: .value("y", 5)).lineStyle(StrokeStyle(lineWidth: 6)).foregroundStyle(red) })
        .chartYScale(domain: 0...10))
    expect(p, 20, 100, isRed, "RuleMark: a horizontal rule, left")
    expect(p, 280, 100, isRed, "RuleMark: right")
    expect(p, 150, 60, isWhite, "RuleMark: above the rule")
}
do {
    let p = picture(bare(Chart {
        RectangleMark(xStart: .value("x", 2), xEnd: .value("x", 8), yStart: .value("y", 2), yEnd: .value("y", 8)).foregroundStyle(red)
    }).chartXScale(domain: 0...10).chartYScale(domain: 0...10))
    expect(p, 150, 100, isRed, "RectangleMark: inside")
    expect(p, 30, 20, isWhite, "RectangleMark: outside")
}
do {
    let p = picture(bare(Chart {
        SectorMark(angle: .value("v", 1), innerRadius: .ratio(0.5)).foregroundStyle(red)
        SectorMark(angle: .value("v", 1), innerRadius: .ratio(0.5)).foregroundStyle(green)
    }))
    expect(p, 225, 100, isRed, "SectorMark: the first sector is the right half")
    expect(p, 75, 100, isGreen, "SectorMark: the second the left half")
    expect(p, 150, 100, isWhite, "SectorMark: the hole")
}
do {
    // Conditional and repeated content.
    let showSecond = false
    let p = picture(bare(Chart {
        ForEach(["A", "B"], id: \.self) { name in
            BarMark(x: .value("Name", name), y: .value("Value", 10)).foregroundStyle(name == "A" ? red : green)
        }
        if showSecond { RuleMark(y: .value("y", 5)).foregroundStyle(blue) }
    }.chartYScale(domain: 0...10)))
    expect(p, 75, 100, isRed, "ForEach content: the first")
    expect(p, 225, 100, isGreen, "ForEach content: the second")
}

// Interpolation, log and date scales and annotations; the expected places are those of macOS 26.7.3.
func steps(_ method: InterpolationMethod) -> Picture {
    picture(bare(Chart {
        ForEach([(0, 2), (5, 8), (10, 4)], id: \.0) { p in
            LineMark(x: .value("x", p.0), y: .value("y", p.1)).foregroundStyle(red).interpolationMethod(method)
        }
    }.chartXScale(domain: 0...10).chartYScale(domain: 0...10)))
}
do {
    let start = steps(.stepStart)
    expect(start, 75, 40, isRed, "stepStart: the next value holds from the previous point")
    expect(start, 225, 120, isRed, "stepStart: the second step")
    let center = steps(.stepCenter)
    expect(center, 30, 160, isRed, "stepCenter: the first value up to half way")
    expect(center, 150, 40, isRed, "stepCenter: the second around its point")
    expect(center, 270, 120, isRed, "stepCenter: the third from half way")
    let end = steps(.stepEnd)
    expect(end, 75, 160, isRed, "stepEnd: a value holds up to the next point")
    expect(end, 225, 40, isRed, "stepEnd: the second step")
    for (name, method) in [("catmullRom", InterpolationMethod.catmullRom), ("monotone", .monotone), ("cardinal", .cardinal)] {
        let p = steps(method)
        expect(p, 150, 40, isRed, "\(name): through the middle point")
        expect(p, 75, 100, isWhite, "\(name): a curve, not the straight segment")
    }
}
do {
    let p = picture(bare(Chart {
        ForEach([(1, 1), (2, 10), (3, 100), (4, 1000)], id: \.0) { p in
            PointMark(x: .value("x", p.0), y: .value("y", p.1)).symbolSize(100).foregroundStyle(red)
        }
    }.chartXScale(domain: 0...5).chartYScale(domain: 1...1000, type: .log)))
    expect(p, 120, 133, isRed, "log scale: 10 is a third up")
    expect(p, 180, 67, isRed, "log scale: 100 is two thirds up")
    expect(p, 180, 100, isWhite, "log scale: not on the linear place")
}
do {
    let day0 = Date(timeIntervalSinceReferenceDate: 0)
    func day(_ n: Int) -> Date { day0.addingTimeInterval(Double(n) * 86400) }
    let p = picture(bare(Chart {
        ForEach([2, 5, 8], id: \.self) { n in
            PointMark(x: .value("Day", day(n)), y: .value("y", 5)).symbolSize(100).foregroundStyle(red)
        }
    }.chartXScale(domain: day(0)...day(10)).chartYScale(domain: 0...10)))
    expect(p, 60, 100, isRed, "date scale: the second day")
    expect(p, 150, 100, isRed, "date scale: the fifth")
    expect(p, 240, 100, isRed, "date scale: the eighth")
}
do {
    let p = picture(bare(Chart {
        BarMark(x: .value("n", "A"), y: .value("y", 5)).foregroundStyle(red)
            .annotation(position: .top) { blue.frame(width: 20, height: 20) }
        BarMark(x: .value("n", "B"), y: .value("y", 8)).foregroundStyle(red)
            .annotation(position: .overlay) { blue.frame(width: 20, height: 20) }
    }.chartYScale(domain: 0...10)))
    expect(p, 75, 86, isBlue, "annotation above its bar")
    expect(p, 225, 120, isBlue, "annotation over its bar")
}

// The proxy: the plot area leaves room for the default axes, and positions and values invert each other.
var plotFrame = CGRect.zero
var positions: [CGFloat] = []
var values: [Double] = []
do {
    let p = picture(Chart {
        BarMark(x: .value("x", 1), y: .value("y", 4)).foregroundStyle(red)
        BarMark(x: .value("x", 2), y: .value("y", 8)).foregroundStyle(red)
    }.chartYScale(domain: 0...10).chartOverlay { proxy in
        GeometryReader { geometry -> Color in
            if let anchor = proxy.plotFrame {
                plotFrame = geometry[anchor]
                positions = [proxy.position(forX: 1) ?? -1, proxy.position(forY: 10) ?? -1, proxy.position(forY: 0) ?? -1]
                values = [proxy.value(atY: 0, as: Double.self) ?? -1]
            }
            return Color.clear
        }
    })
    check(plotFrame.width > 200 && plotFrame.width < 300 && plotFrame.height > 130 && plotFrame.height < 200,
          "the plot area leaves room for the axes \(plotFrame)")
    check(positions.count == 3 && abs(positions[1]) < 0.5 && abs(positions[2] - plotFrame.height) < 0.5,
          "positions span the plot \(positions)")
    check(values.first.map { abs($0 - 10) < 0.01 } ?? false, "value(atY: 0) is the top of the domain \(values)")
    if let x = positions.first {
        expect(p, Int(plotFrame.minX + x), Int(plotFrame.maxY) - 5, isRed, "a bar is where position(forX:) says")
    }
    var labelPixels = 0
    for y in Int(plotFrame.maxY) + 1..<height { for x in 0..<width where !isWhite(p.color(x, y)) { labelPixels += 1 } }
    check(labelPixels > 10, "x axis labels are drawn below the plot (\(labelPixels) pixels)")
    labelPixels = 0
    for y in 0..<Int(plotFrame.maxY) { for x in Int(plotFrame.maxX) + 2..<width where !isWhite(p.color(x, y)) { labelPixels += 1 } }
    check(labelPixels > 10, "y axis labels are drawn beside the plot (\(labelPixels) pixels)")
}

// Custom axis marks and a legend.
do {
    let p = picture(Chart {
        BarMark(x: .value("n", "A"), y: .value("y", 8)).foregroundStyle(by: .value("Kind", "one"))
    }.chartForegroundStyleScale(["one": red]).chartXAxis(.hidden)
        .chartYAxis { AxisMarks(position: .leading, values: [0, 5, 10]) { _ in
            AxisGridLine()
            AxisValueLabel()
        } })
    var legend = 0, left = 0
    for y in height - 20..<height { for x in 0..<width where isRed(p.color(x, y)) { legend += 1 } }
    for y in 0..<height - 30 { for x in 0..<14 where !isWhite(p.color(x, y)) { left += 1 } }
    check(legend > 20, "the legend shows the series colour (\(legend) pixels)")
    check(left > 5, "leading y axis labels are drawn (\(left) pixels)")
}

// The modifiers that change how marks look once placed.
do {
    var bar: BarMark { BarMark(x: .value("n", "A"), y: .value("y", 5)) }
    let p = picture(bare(Chart {
        BarMark(x: .value("n", "A"), yStart: .value("y", 0), yEnd: .value("y", 5)).foregroundStyle(red).offset(x: 0, yStart: -20, yEnd: -30)
    }.chartYScale(domain: 0...10)))
    expect(p, 150, 90, isRed, "offset(x:yStart:yEnd:): the upper edge moved up")
    expect(p, 150, 185, isWhite, "offset(x:yStart:yEnd:): the lower edge moved up")
    expect(p, 150, 70, isWhite, "offset(x:yStart:yEnd:): above the moved edge")
    let reversed = picture(bare(Chart {
        BarMark(x: .value("n", "A"), yStart: .value("y", 5), yEnd: .value("y", 0)).foregroundStyle(red).offset(x: 0, yStart: -20, yEnd: -30)
    }.chartYScale(domain: 0...10)))
    expect(reversed, 150, 90, isRed, "offset of a reversed range: yStart still moves the upper edge")
    expect(reversed, 150, 185, isWhite, "offset of a reversed range: yEnd the lower one")
    let value = picture(bare(Chart {
        BarMark(x: .value("n", "A"), y: .value("y", 5)).foregroundStyle(red).offset(x: 0, yStart: -20, yEnd: -30)
    }.chartYScale(domain: 0...10)))
    expect(value, 150, 103, isRed, "BarMark(x:y:) has no yStart: its top stays")
    expect(value, 150, 97, isWhite, "BarMark(x:y:): nothing above its top")
    expect(value, 150, 197, isRed, "BarMark(x:y:) has no yEnd: its foot stays")
    let masked = picture(bare(Chart {
        Plot { bar.foregroundStyle(red) }.mask { RectangleMark(yStart: .value("y", 0), yEnd: .value("y", 2)) }
    }.chartYScale(domain: 0...10)))
    expect(masked, 150, 180, isRed, "mask: kept where the mask is")
    expect(masked, 150, 130, isWhite, "mask: cut off elsewhere")
    let clipped = picture(bare(Chart {
        RectangleMark(xStart: .value("x", 0), xEnd: .value("x", 10), yStart: .value("y", 0), yEnd: .value("y", 5))
            .foregroundStyle(red).clipShape(Circle())
    }.chartXScale(domain: 0...10).chartYScale(domain: 0...10)))
    expect(clipped, 150, 150, isRed, "clipShape: inside the shape, which fills the mark")
    expect(clipped, 30, 110, isWhite, "clipShape: outside it")
    expect(clipped, 70, 150, isWhite, "clipShape: beside the circle")
    let layered = picture(bare(Chart {
        ForEach([0, 3], id: \.self) { x in
            RectangleMark(xStart: .value("x", x), xEnd: .value("x", x + 7), yStart: .value("y", 0), yEnd: .value("y", 5)).foregroundStyle(red)
        }.compositingLayer { $0.opacity(0.5) }
    }.chartXScale(domain: 0...10).chartYScale(domain: 0...10)))
    let one = layered.color(30, 150).g, both = layered.color(150, 150).g
    check(one > 90 && one < 170 && abs(one - both) < 10, "compositingLayer: the marks are faded as one (\(one), \(both))")
}

// Plot, RulePlot and a symbol's border.
do {
    struct Spread: Identifiable { let id: Int; let low: Int; let high: Int }
    let p = picture(bare(Chart {
        RulePlot([Spread(id: 5, low: 2, high: 8)], x: .value("x", \.id), yStart: .value("low", \.low), yEnd: .value("high", \.high))
            .foregroundStyle(red).lineStyle(StrokeStyle(lineWidth: 6))
    }.chartXScale(domain: 0...10).chartYScale(domain: 0...10)))
    expect(p, 150, 100, isRed, "RulePlot: the rule")
    expect(p, 150, 20, isWhite, "RulePlot: above its end")
    let ring = picture(bare(Chart {
        PointMark(x: .value("x", 5), y: .value("y", 5)).symbolSize(3600).symbol(BasicChartSymbolShape.square.strokeBorder(lineWidth: 8))
            .foregroundStyle(red)
    }).chartXScale(domain: 0...10).chartYScale(domain: 0...10))
    expect(ring, 150, 100, isWhite, "strokeBorder: the middle is empty")
    var border = 0
    for x in 150..<200 where isRed(ring.color(x, 100)) { border += 1 }
    check(border >= 4, "strokeBorder: the border is drawn (\(border) pixels)")
}

// A scrollable chart shows the window of the domain that starts at the bound position.
do {
    var position = 5
    let p = picture(bare(Chart {
        ForEach([1, 7], id: \.self) { x in PointMark(x: .value("x", x), y: .value("y", 5)).symbolSize(100).foregroundStyle(x < 5 ? red : blue) }
    }.chartXScale(domain: 0...10).chartYScale(domain: 0...10))
        .chartScrollableAxes(.horizontal).chartXVisibleDomain(length: 5)
        .chartScrollPosition(x: Binding(get: { position }, set: { position = $0 })))
    expect(p, 120, 100, isBlue, "chartScrollPosition: 7 is two fifths into the window from 5")
    var left = 0
    for x in 0..<width where isRed(p.color(x, 100)) { left += 1 }
    check(left == 0, "a value left of the window is not drawn (\(left) pixels)")
    let points = bare(Chart {
        ForEach([1, 7], id: \.self) { x in PointMark(x: .value("x", x), y: .value("y", 5)).symbolSize(100).foregroundStyle(x < 5 ? red : blue) }
    }.chartXScale(domain: 0...10).chartYScale(domain: 0...10))
    expect(picture(points.chartXVisibleDomain(length: 5)), 210, 100, isBlue, "a chart that does not scroll shows the whole domain")
    expect(picture(points.chartScrollableAxes(.horizontal).chartXVisibleDomain(length: 5).chartScrollPosition(x: .constant(9))),
           120, 100, isBlue, "a position past the end shows the last window")
}

// The domain of the y scale, and an annotation kept inside the plot.
do {
    var domain: [Double] = []
    _ = picture(Chart { BarMark(x: .value("x", "a"), y: .value("y", 7)) }.chartYScale(domain: 2...20).chartOverlay { proxy in
        Color.clear.onAppear { domain = proxy.yDomain(dataType: Double.self) }
    })
    check(domain == [2, 20], "ChartProxy.yDomain \(domain)")
    let p = picture(bare(Chart {
        BarMark(x: .value("n", "A"), y: .value("y", 10)).foregroundStyle(red)
            .annotation(position: .top, overflowResolution: .init(x: .fit(to: .plot), y: .fit(to: .plot))) { blue.frame(width: 20, height: 20) }
    }.chartYScale(domain: 0...10)))
    expect(p, 150, 10, isBlue, "overflowResolution fit: the annotation stays inside")
    let free = picture(bare(Chart {
        BarMark(x: .value("n", "A"), y: .value("y", 10)).foregroundStyle(red)
            .annotation(position: .top, overflowResolution: .automatic) { blue.frame(width: 20, height: 20) }
    }.chartYScale(domain: 0...10)).frame(width: 200, height: 100))
    expect(free, 150, 40, isBlue, "automatic overflow resolution leaves the annotation above the chart")
}

// An axis style wraps the whole axis.
do {
    let p = picture(Chart { BarMark(x: .value("n", "A"), y: .value("y", 5)).foregroundStyle(red) }
        .chartYAxis(.hidden).chartXAxisStyle { $0.opacity(0) })
    var ink = 0
    for y in height - 12..<height { for x in 0..<width where !isWhite(p.color(x, y)) && !isRed(p.color(x, y)) { ink += 1 } }
    check(ink == 0, "chartXAxisStyle: the labels are faded out (\(ink) pixels)")
    // macOS draws nothing behind the axis content, so the visible case is a style that leaves it as it is.
    let chart = Chart { BarMark(x: .value("n", "A"), y: .value("y", 5)).foregroundStyle(red) }
    let x = picture(chart.chartYAxis(.hidden).chartXAxisStyle { $0.opacity(1) })
    var labels = 0
    for y in height - 12..<height { for column in 0..<width where !isWhite(x.color(column, y)) && !isRed(x.color(column, y)) { labels += 1 } }
    check(labels > 10, "chartXAxisStyle: the styled axis is drawn (\(labels) pixels)")
    func beside(_ p: Picture) -> Int {
        var count = 0
        for row in 0..<height { for column in width - 10..<width where !isWhite(p.color(column, row)) && !isRed(p.color(column, row)) { count += 1 } }
        return count
    }
    let y = beside(picture(chart.chartXAxis(.hidden).chartYAxisStyle { $0.opacity(1) }))
    check(y > 10, "chartYAxisStyle: the styled axis is drawn (\(y) pixels)")
    let faded = beside(picture(chart.chartXAxis(.hidden).chartYAxisStyle { $0.opacity(0) }))
    check(faded == 0, "chartYAxisStyle: the labels are faded out (\(faded) pixels)")
}

// What a mark's styles span, and fills at fractional or non-finite places.
do {
    let gradient = LinearGradient(gradient: Gradient(colors: [red, blue]), startPoint: .top, endPoint: .bottom)
    var half: RectangleMark {
        RectangleMark(xStart: .value("x", 0), xEnd: .value("x", 10), yStart: .value("y", 0), yEnd: .value("y", 5))
    }
    func drawn<C: ChartContent>(_ content: C) -> Picture {
        picture(bare(Chart { content }.chartXScale(domain: 0...10).chartYScale(domain: 0...10)))
    }
    let own = drawn(half.foregroundStyle(gradient)).color(150, 110)
    check(own.r > 190 && own.b < 100, "a gradient spans the mark \(own)")
    let plot = drawn(half.foregroundStyle(gradient).alignsMarkStylesWithPlotArea()).color(150, 110)
    check(plot.r > 90 && plot.r < 170 && plot.b > 130 && plot.b < 210, "alignsMarkStylesWithPlotArea: it spans the plot \(plot)")
    let shadow = drawn(RectangleMark(xStart: .value("x", 2), xEnd: .value("x", 5), yStart: .value("y", 0), yEnd: .value("y", 5))
        .foregroundStyle(red).shadow(color: blue, radius: 0, x: 60))
    expect(shadow, 180, 150, isBlue, "shadow: beside the mark")

    // 3 of 0...7 is at 128.57 points.
    let joined = picture(bare(Chart {
        RectangleMark(xStart: .value("x", 0), xEnd: .value("x", 3), yStart: .value("y", 0), yEnd: .value("y", 10)).foregroundStyle(red)
        RectangleMark(xStart: .value("x", 3), xEnd: .value("x", 7), yStart: .value("y", 0), yEnd: .value("y", 10)).foregroundStyle(red)
    }.chartXScale(domain: 0...7).chartYScale(domain: 0...10)))
    for x in 127...130 { expect(joined, x, 100, isRed, "adjacent rectangles: no seam") }
    let missing = picture(bare(Chart {
        BarMark(x: .value("n", "A"), y: .value("y", 5)).foregroundStyle(red)
        BarMark(x: .value("n", "B"), y: .value("y", Double.nan)).foregroundStyle(red)
    }.chartYScale(domain: 0...10)))
    expect(missing, 75, 150, isRed, "a NaN value elsewhere leaves a bar as it is")
}

// Not covered: compositingLayer of axis content.

// Apple's SDK does not offer ChartContent.blendMode to programs, so only our Charts is checked.
#if DARLING || OWN_CHARTS
do {
    let view = bare(Chart {
        RectangleMark(xStart: .value("x", 0), xEnd: .value("x", 7), yStart: .value("y", 0), yEnd: .value("y", 10)).foregroundStyle(blue)
        RectangleMark(xStart: .value("x", 3), xEnd: .value("x", 10), yStart: .value("y", 0), yEnd: .value("y", 10)).foregroundStyle(red)
            .blendMode(.multiply)
    }.chartXScale(domain: 0...10).chartYScale(domain: 0...10))
#if DARLING
    let p = picture(view)
#else
    // CALayer.render leaves blend modes out on macOS.
    let bytes = MainActor.assumeIsolated {
        let renderer = ImageRenderer(content: view.frame(width: CGFloat(width), height: CGFloat(height)).background(Color.white))
        var bytes = [UInt8](repeating: 0, count: width * height * 4)
        bytes.withUnsafeMutableBytes { buffer in
            CGContext(data: buffer.baseAddress, width: width, height: height, bitsPerComponent: 8, bytesPerRow: width * 4,
                      space: CGColorSpaceCreateDeviceRGB(), bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue)!
                .draw(renderer.cgImage!, in: CGRect(x: 0, y: 0, width: width, height: height))
        }
        return bytes
    }
    let p = Picture(bytes: bytes)
#endif
    let both = p.color(150, 100)
    check(both.r < 90 && both.b < 90, "blendMode(.multiply): red over blue is dark \(both)")
    expect(p, 250, 100, isRed, "blendMode: the mark alone keeps its colour")
}
#endif

print(failures == 0 ? "PASS: swiftui_gui_charts_marks" : "FAIL: swiftui_gui_charts_marks (\(failures))")
exit(failures == 0 ? 0 : 1)
//%% build.sh
# Builds our Charts as a static module named Charts that shadows the SDK's, then the test against it.
cd s
src=$(ls *.swift | grep -v '^test.swift$')
build() {
    mkdir -p $1 && cp $src $1/ && (cd $1 && [ -z "$2" ] || sed -i '' "$2" Render.swift) &&
    (cd $1 && swiftc -swift-version 5 -parse-as-library -emit-library -static -emit-module -module-name Charts *.swift -o libCharts.a -emit-module-path Charts.swiftmodule) &&
    swiftc -swift-version 5 -D OWN_CHARTS -I $1 test.swift -L $1 -lCharts -o $1/p
}
build base "" && cp base/p ../p || exit 1
echo "ours: symbols only our sources have $(nm base/p | grep -c 'PlacedAnnotation\|ChartRenderer'), Apple Charts linked $(otool -L base/p | grep -c '/Charts.framework')"
