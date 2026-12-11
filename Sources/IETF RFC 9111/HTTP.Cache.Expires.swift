public import IETF_RFC_5322
public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache {

    @frozen public struct Expires: Sendable, Equatable, Hashable {

        public let date: IETF.RFC.`5322`.DateTime

        public init(date: IETF.RFC.`5322`.DateTime) {
            self.date = date
        }
    }
}

extension IETF.RFC.`9110`.Cache.Expires {

    public func isExpired(at now: IETF.RFC.`5322`.DateTime) -> Bool {
        date.secondsSinceEpoch < now.secondsSinceEpoch
    }

    public func timeRemaining(from now: IETF.RFC.`5322`.DateTime) -> Double {
        date.timeIntervalSince(now)
    }
}

extension IETF.RFC.`9110`.Cache.Expires: Comparable {
    public static func < (lhs: IETF.RFC.`9110`.Cache.Expires, rhs: IETF.RFC.`9110`.Cache.Expires) -> Bool {
        lhs.date.secondsSinceEpoch < rhs.date.secondsSinceEpoch
    }
}
