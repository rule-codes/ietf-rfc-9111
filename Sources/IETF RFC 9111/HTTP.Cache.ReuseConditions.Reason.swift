public import IETF_RFC_9110

extension IETF.RFC.`9111`.Cache.ReuseConditions {

    @frozen public enum Reason: Sendable, Equatable {
        case requestNoCacheDirective
        case responseNoCacheDirective
        case exceedsRequestMaxAge
        case insufficientRemainingFreshness
        case mustRevalidateDirective
        case proxyRevalidateDirective
        case exceedsMaxStale
        case staleWithoutPermission
    }
}
