import Cardinal
public import IETF_RFC_5322
import IETF_RFC_9110

extension IETF.RFC.`9111`.Cache {

    public enum Freshness {}
}

extension IETF.RFC.`9111`.Cache.Freshness {

    public static func lifetime(
        control: IETF.RFC.`9111`.Cache.Control?,
        expires: IETF.RFC.`9111`.Cache.Expires?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime? = nil,
        cache: IETF.RFC.`9111`.Cache.Kind = .private,
        heuristics: Heuristics = .forbidden
    ) -> Double {

        if let control {
            if cache == .shared, let sMaxage = control.sMaxage {
                return Double(sMaxage)
            }

            if let maxAge = control.maxAge {
                return Double(maxAge)
            }
        }

        if let expires, let date {
            return max(0, IETF.RFC.`9111`.Clock.seconds(expires.date, since: date))
        }

        if heuristics == .allowed {
            return Self.heuristicLifetime(date: date, lastModified: lastModified)
        }

        return 0
    }

    public static func heuristicLifetime(
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime?
    ) -> Double {
        guard let date, let lastModified else {
            return 0
        }

        return min(IETF.RFC.`9111`.Clock.seconds(date, since: lastModified) * 0.1, 86400)
    }

    public static func age(
        carried: IETF.RFC.`9111`.Cache.Age?,
        date: IETF.RFC.`5322`.DateTime?,
        now: IETF.RFC.`5322`.DateTime,
        requestTime: IETF.RFC.`5322`.DateTime? = nil,
        responseTime: IETF.RFC.`5322`.DateTime? = nil
    ) -> Double {

        let carriedAge = carried.map { Double(Int(clamping: $0.seconds)) } ?? 0

        guard let date else {
            return carriedAge
        }

        var apparentAge: Double = 0
        if let responseTime {
            apparentAge = max(0, IETF.RFC.`9111`.Clock.seconds(responseTime, since: date))
        }

        var responseDelay: Double = 0
        if let requestTime, let responseTime {
            responseDelay = IETF.RFC.`9111`.Clock.seconds(responseTime, since: requestTime)
        }

        let correctedInitialAge = max(apparentAge, carriedAge + responseDelay)

        var residentTime: Double = 0
        if let responseTime {
            residentTime = IETF.RFC.`9111`.Clock.seconds(now, since: responseTime)
        }

        return correctedInitialAge + residentTime
    }

    public static func isFresh(
        control: IETF.RFC.`9111`.Cache.Control?,
        expires: IETF.RFC.`9111`.Cache.Expires?,
        carried: IETF.RFC.`9111`.Cache.Age?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime? = nil,
        now: IETF.RFC.`5322`.DateTime,
        requestTime: IETF.RFC.`5322`.DateTime? = nil,
        responseTime: IETF.RFC.`5322`.DateTime? = nil,
        cache: IETF.RFC.`9111`.Cache.Kind = .private,
        heuristics: Heuristics = .forbidden
    ) -> Bool {

        let elapsed = Self.age(
            carried: carried,
            date: date,
            now: now,
            requestTime: requestTime,
            responseTime: responseTime
        )

        let freshnessLifetime = Self.lifetime(
            control: control,
            expires: expires,
            date: date,
            lastModified: lastModified,
            cache: cache,
            heuristics: heuristics
        )

        return elapsed < freshnessLifetime
    }

    public static func staleDate(
        control: IETF.RFC.`9111`.Cache.Control?,
        expires: IETF.RFC.`9111`.Cache.Expires?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime? = nil,
        responseTime: IETF.RFC.`5322`.DateTime,
        cache: IETF.RFC.`9111`.Cache.Kind = .private,
        heuristics: Heuristics = .forbidden
    ) throws(IETF.RFC.`5322`.DateTime.Error) -> IETF.RFC.`5322`.DateTime? {

        let freshnessLifetime = Self.lifetime(
            control: control,
            expires: expires,
            date: date,
            lastModified: lastModified,
            cache: cache,
            heuristics: heuristics
        )

        guard freshnessLifetime > 0 else {
            return nil
        }

        return try IETF.RFC.`9111`.Clock.date(responseTime, plus: freshnessLifetime)
    }
}
