@frozen public struct Frozen {
    public let v: UInt32
    public var twice: UInt { UInt(v) * 2 }
    public static var one: Frozen { Frozen(v: 0x11223344) }
}
public struct Resilient {
    public let v: UInt32
    public static var one: Resilient { Resilient(v: 0x55667788) }
}
