import Foundation

@available(macOS 12.0, *)
public struct MeasurementFormatUnitUsage<UnitType> : Codable, Hashable, Sendable where UnitType : Dimension {
    internal enum Kind : Int, Codable, Hashable, Sendable {
        case general
        case asProvided
        case road
        case workout
    }
    internal var kind: Kind

    internal init(kind: Kind) {
        self.kind = kind
    }

    /// Converts the unit to the one the locale prefers for the kind of measurement.
    public static var general: MeasurementFormatUnitUsage<UnitType> {
        return MeasurementFormatUnitUsage(kind: .general)
    }

    /// Keeps the unit of the measurement as it was given.
    public static var asProvided: MeasurementFormatUnitUsage<UnitType> {
        return MeasurementFormatUnitUsage(kind: .asProvided)
    }
}

// Like `.general`, these two do not convert: the measurement is formatted in its own unit.
@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension MeasurementFormatUnitUsage where UnitType == UnitLength {
    public static var road: MeasurementFormatUnitUsage<UnitLength> { MeasurementFormatUnitUsage(kind: .road) }
}

@available(macOS 12.0, iOS 15.0, tvOS 15.0, watchOS 8.0, *)
extension MeasurementFormatUnitUsage where UnitType == UnitEnergy {
    public static var workout: MeasurementFormatUnitUsage<UnitEnergy> { MeasurementFormatUnitUsage(kind: .workout) }
}

