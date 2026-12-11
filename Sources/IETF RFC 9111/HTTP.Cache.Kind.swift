public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache {

    @frozen public enum Kind: Sendable, Equatable, Hashable {

        case shared

        case `private`
    }
}
