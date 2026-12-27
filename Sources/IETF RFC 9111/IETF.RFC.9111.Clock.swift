import IETF_RFC_5322

extension IETF.RFC.`9111` {
    internal enum Clock {}
}

extension IETF.RFC.`9111`.Clock {

    internal static func seconds(
        _ later: IETF.RFC.`5322`.DateTime,
        since earlier: IETF.RFC.`5322`.DateTime
    ) -> Double {
        Double(later.secondsSinceEpoch - earlier.secondsSinceEpoch)
    }

    internal static func date(
        _ date: IETF.RFC.`5322`.DateTime,
        plus interval: Double
    ) -> IETF.RFC.`5322`.DateTime {
        IETF.RFC.`5322`.DateTime(secondsSinceEpoch: date.secondsSinceEpoch + Int64(interval))
    }
}
