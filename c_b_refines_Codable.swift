import AppIntents
func g<T: Codable>(_: T.Type) {}
func f<T: _SystemIntentValue>(_: T.Type) { g(T.self) }
