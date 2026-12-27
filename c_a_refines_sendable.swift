import AppIntents
import GeoToolbox
func g<T: Sendable>(_: T.Type) {}
func f<T: _SystemIntentValue>(_: T.Type) { g(T.self) }
