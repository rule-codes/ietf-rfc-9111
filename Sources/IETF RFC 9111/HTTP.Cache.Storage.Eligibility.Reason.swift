public import IETF_RFC_9110

extension IETF.RFC.`9111`.Cache.Storage.Eligibility {

    @frozen public enum Reason: Equatable {
        case methodNotUnderstood(IETF.RFC.`9110`.Method)
        case statusNotFinal(IETF.RFC.`9110`.Status)
        case noStoreDirective
        case privateDirectiveInSharedCache
        case authorizedRequestWithoutSharingPermission
        case noCacheabilityIndicator
    }
}

extension IETF.RFC.`9111`.Cache.Storage.Eligibility.Reason: Swift.Hashable {}
