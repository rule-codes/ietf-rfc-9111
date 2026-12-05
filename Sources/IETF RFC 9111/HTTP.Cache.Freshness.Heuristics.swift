public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache.Freshness {

    /// Whether a lifetime may be computed heuristically (RFC 9111 section 4.2.2)
    /// when the response gives no explicit expiration time.
    public enum Heuristics: Sendable, Hashable {

        case allowed

        case forbidden
    }
}
