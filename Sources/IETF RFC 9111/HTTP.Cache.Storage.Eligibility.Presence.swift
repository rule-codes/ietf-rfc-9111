public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache.Storage.Eligibility {

    @frozen public enum Presence: Sendable, Hashable {

        case present

        case absent
    }
}
