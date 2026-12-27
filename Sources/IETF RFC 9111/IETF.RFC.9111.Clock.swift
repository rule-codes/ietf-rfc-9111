import IETF_RFC_5322

extension IETF.RFC.`9111` {
    internal enum Clock {}
}

extension IETF.RFC.`9111`.Clock {

    internal static func seconds(
        _ later: IETF.RFC.`5322`.DateTime,
        since earlier: IETF.RFC.`5322`.DateTime
    ) -> Double {
        Double(Int128(later.secondsSinceEpoch) - Int128(earlier.secondsSinceEpoch))
    }

    internal static func date(
        _ date: IETF.RFC.`5322`.DateTime,
        plus interval: Double
    ) throws(IETF.RFC.`5322`.DateTime.Error) -> IETF.RFC.`5322`.DateTime {
        guard let seconds = Int64(exactly: interval.rounded(.towardZero)) else { throw .overflow }
        return try IETF.RFC.`5322`.DateTime(secondsSinceEpoch: date.secondsSinceEpoch).addingSeconds(seconds)
    }
}
