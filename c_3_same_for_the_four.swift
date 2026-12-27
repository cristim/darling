import AppIntents
struct S: _IntentValue, PersistentlyIdentifiable, TypeDisplayRepresentable, Sendable {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "zz"
    static var defaultResolverSpecification: some ResolverSpecification { EmptyResolverSpecification<S>() }
}
