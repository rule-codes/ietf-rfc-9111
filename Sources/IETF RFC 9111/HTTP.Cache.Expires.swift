public import IETF_RFC_5322
import IETF_RFC_9110

extension IETF.RFC.`9111`.Cache {

    @frozen public struct Expires: Sendable, Equatable, Hashable {

        public let date: IETF.RFC.`5322`.DateTime

        public init(date: IETF.RFC.`5322`.DateTime) {
            self.date = date
        }
    }
}

extension IETF.RFC.`9111`.Cache.Expires {

    public func isExpired(at now: IETF.RFC.`5322`.DateTime) -> Bool {
        date.secondsSinceEpoch < now.secondsSinceEpoch
    }

    public func timeRemaining(from now: IETF.RFC.`5322`.DateTime) -> Double {
        IETF.RFC.`9111`.Clock.seconds(date, since: now)
    }
}

extension IETF.RFC.`9111`.Cache.Expires: Comparable {
    public static func < (lhs: IETF.RFC.`9111`.Cache.Expires, rhs: IETF.RFC.`9111`.Cache.Expires) -> Bool {
        lhs.date.secondsSinceEpoch < rhs.date.secondsSinceEpoch
    }
}
