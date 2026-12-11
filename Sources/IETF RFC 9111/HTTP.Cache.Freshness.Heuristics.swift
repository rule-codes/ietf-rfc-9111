public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache.Freshness {

    @frozen public enum Heuristics: Sendable, Hashable {

        case allowed

        case forbidden
    }
}
