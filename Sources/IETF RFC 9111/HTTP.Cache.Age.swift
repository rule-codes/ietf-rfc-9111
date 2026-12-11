public import Cardinal
public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache {

    @frozen public struct Age: Sendable, Equatable, Hashable {

        public let seconds: Cardinal

        public init(seconds: Cardinal) {
            self.seconds = seconds
        }
    }
}

extension IETF.RFC.`9110`.Cache.Age: ExpressibleByIntegerLiteral {
    public init(integerLiteral value: UInt) {
        self.init(seconds: Cardinal(value))
    }
}

extension IETF.RFC.`9110`.Cache.Age: Comparable {
    public static func < (lhs: IETF.RFC.`9110`.Cache.Age, rhs: IETF.RFC.`9110`.Cache.Age) -> Bool {
        lhs.seconds < rhs.seconds
    }
}
