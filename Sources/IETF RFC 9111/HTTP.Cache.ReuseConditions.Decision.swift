public import IETF_RFC_9110

extension IETF.RFC.`9111`.Cache.ReuseConditions {

    @frozen public enum Decision: Equatable {

        case canReuse(fresh: Bool)

        case canReuseStaleWhileRevalidating

        case mustValidate(reason: Reason)
    }
}

extension IETF.RFC.`9111`.Cache.ReuseConditions.Decision {
    public var allowsReuse: Bool {
        switch self {
        case .canReuse, .canReuseStaleWhileRevalidating:
            return true

        case .mustValidate:
            return false
        }
    }

    public var requiresValidation: Bool {
        switch self {
        case .mustValidate, .canReuseStaleWhileRevalidating:
            return true

        case .canReuse:
            return false
        }
    }
}

extension IETF.RFC.`9111`.Cache.ReuseConditions.Decision: Swift.Hashable {}
