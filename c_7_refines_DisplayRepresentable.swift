import AppIntents
func g<T: DisplayRepresentable>(_: T.Type) {}
func f<T: _SystemIntentValue>(_: T.Type) { g(T.self) }
