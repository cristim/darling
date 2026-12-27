import AppIntents
func g<T: InstanceDisplayRepresentable>(_: T.Type) {}
func f<T: _SystemIntentValue>(_: T.Type) { g(T.self) }
