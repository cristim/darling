import AppIntents
import GeoToolbox
func g<T: _IntentValue>(_: T.Type) {}
func f<T: _SystemIntentValue>(_: T.Type) { g(T.self) }
