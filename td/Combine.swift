import Foundation
public protocol TopLevelEncoder { associatedtype Output; func encode<T: Encodable>(_ value: T) throws -> Output }
public protocol TopLevelDecoder { associatedtype Input; func decode<T: Decodable>(_ type: T.Type, from: Input) throws -> T }
extension JSONEncoder: TopLevelEncoder {}
extension JSONDecoder: TopLevelDecoder {}
