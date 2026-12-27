import AppIntents
struct S: AppValue {
    static let typeDisplayRepresentation: TypeDisplayRepresentation = "zz"
    static var defaultResolverSpecification: some ResolverSpecification { EmptyResolverSpecification<S>() }
}
