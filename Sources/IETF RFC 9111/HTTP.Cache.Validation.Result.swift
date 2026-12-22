public import IETF_RFC_9110

extension IETF.RFC.`9111`.Cache.Validation {

    @frozen public enum Result<Content> {

        case interim(response: IETF.RFC.`9110`.Message.Response<Content>)

        case notModified(updatedResponse: IETF.RFC.`9110`.Message.Response<Content>)

        case modified(newResponse: IETF.RFC.`9110`.Message.Response<Content>)

        case serverError(canServeStale: Bool)

        case clientError(errorResponse: IETF.RFC.`9110`.Message.Response<Content>)
    }
}

extension IETF.RFC.`9111`.Cache.Validation.Result: Equatable where Content: Equatable {}

extension IETF.RFC.`9111`.Cache.Validation.Result {

    public var canUseStoredResponse: Bool {
        switch self {
        case .notModified, .serverError(canServeStale: true):
            return true

        case .interim, .modified, .clientError, .serverError(canServeStale: false):
            return false
        }
    }
}

extension IETF.RFC.`9111`.Cache.Validation.Result: Swift.Sendable where Content: Swift.Sendable {}
extension IETF.RFC.`9111`.Cache.Validation.Result: Swift.Hashable where Content: Swift.Hashable {}
