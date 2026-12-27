import AppIntents
func g<T: CustomLocalizedStringResourceConvertible>(_: T.Type) {}
func f<T: _SystemIntentValue>(_: T.Type) { g(T.self) }
