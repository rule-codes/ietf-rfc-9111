public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache.Storage.Eligibility {

    @frozen public enum Result: Equatable {
        case eligible
        case ineligible(reason: Reason)
    }
}

extension IETF.RFC.`9110`.Cache.Storage.Eligibility.Result {
    public var isEligible: Bool {
        if case .eligible = self {
            return true
        }
        return false
    }
}
