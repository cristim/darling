import AppIntents
func g<T: AppValue>(_: T.Type) {}
func f<T: _SystemIntentValue>(_: T.Type) { g(T.self) }
