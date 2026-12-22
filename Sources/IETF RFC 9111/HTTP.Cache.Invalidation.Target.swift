public import IETF_RFC_3986
public import IETF_RFC_9110

extension IETF.RFC.`9111`.Cache.Invalidation {

    @frozen public enum Target: Equatable {

        case requestTarget(IETF.RFC.`9110`.Target)

        case location(IETF.RFC.`3986`.URI)

        case contentLocation(IETF.RFC.`3986`.URI)
    }
}

extension IETF.RFC.`9111`.Cache.Invalidation.Target {

    public var isMandatory: Bool {
        if case .requestTarget = self {
            return true
        }
        return false
    }
}

extension IETF.RFC.`9111`.Cache.Invalidation.Target: Swift.Hashable {}
