import AppIntents
struct S: _SystemIntentValue {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "zz"
    static var defaultResolverSpecification: some ResolverSpecification { EmptyResolverSpecification<S>() }
}
