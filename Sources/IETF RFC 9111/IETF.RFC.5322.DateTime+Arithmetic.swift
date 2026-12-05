import IETF_RFC_5322

extension IETF.RFC.`5322`.DateTime {

    internal func timeIntervalSince(_ other: IETF.RFC.`5322`.DateTime) -> Double {
        return Double(self.secondsSinceEpoch - other.secondsSinceEpoch)
    }

    internal func adding(_ interval: Double) -> IETF.RFC.`5322`.DateTime {
        return IETF.RFC.`5322`.DateTime(secondsSinceEpoch: self.secondsSinceEpoch + Int(interval))
    }
}
