public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache.Storage.Eligibility {

    /// Whether a request or response carries a field that storage depends on:
    /// Authorization on the request, Expires on the response (RFC 9111 section 3).
    public enum Presence: Sendable, Hashable {

        case present

        case absent
    }
}
