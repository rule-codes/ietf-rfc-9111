import Cardinal
public import IETF_RFC_5322
public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache {

    @frozen public enum Freshness {}
}

extension IETF.RFC.`9110`.Cache.Freshness {

    public static func lifetime(
        control: IETF.RFC.`9110`.Cache.Control?,
        expires: IETF.RFC.`9110`.Cache.Expires?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime? = nil,
        cache: IETF.RFC.`9110`.Cache.Kind = .private,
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
            return max(0, expires.date.timeIntervalSince(date))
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

        return min(date.timeIntervalSince(lastModified) * 0.1, 86400)
    }

    public static func age(
        carried: IETF.RFC.`9110`.Cache.Age?,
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
            apparentAge = max(0, responseTime.timeIntervalSince(date))
        }

        var responseDelay: Double = 0
        if let requestTime, let responseTime {
            responseDelay = responseTime.timeIntervalSince(requestTime)
        }

        let correctedInitialAge = max(apparentAge, carriedAge + responseDelay)

        var residentTime: Double = 0
        if let responseTime {
            residentTime = now.timeIntervalSince(responseTime)
        }

        return correctedInitialAge + residentTime
    }

    public static func isFresh(
        control: IETF.RFC.`9110`.Cache.Control?,
        expires: IETF.RFC.`9110`.Cache.Expires?,
        carried: IETF.RFC.`9110`.Cache.Age?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime? = nil,
        now: IETF.RFC.`5322`.DateTime,
        requestTime: IETF.RFC.`5322`.DateTime? = nil,
        responseTime: IETF.RFC.`5322`.DateTime? = nil,
        cache: IETF.RFC.`9110`.Cache.Kind = .private,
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
        control: IETF.RFC.`9110`.Cache.Control?,
        expires: IETF.RFC.`9110`.Cache.Expires?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime? = nil,
        responseTime: IETF.RFC.`5322`.DateTime,
        cache: IETF.RFC.`9110`.Cache.Kind = .private,
        heuristics: Heuristics = .forbidden
    ) -> IETF.RFC.`5322`.DateTime? {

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

        return responseTime.adding(freshnessLifetime)
    }
}

extension IETF.RFC.`9110`.Cache.Freshness {

    @available(
        *,
        deprecated,
        message: "rewrite: IETF.RFC.`9110`.Cache.Freshness.lifetime(control: $0, expires: $1, date: $2, lastModified: $3, cache: $4, heuristics: $5 ? .allowed : .forbidden)"
    )
    public static func lifetime(
        control: IETF.RFC.`9110`.Cache.Control?,
        expires: IETF.RFC.`9110`.Cache.Expires?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime?,
        cache: IETF.RFC.`9110`.Cache.Kind,
        allowHeuristics: Bool
    ) -> Double {
        Self.lifetime(
            control: control,
            expires: expires,
            date: date,
            lastModified: lastModified,
            cache: cache,
            heuristics: allowHeuristics ? .allowed : .forbidden
        )
    }

    @available(
        *,
        deprecated,
        message:
            "rewrite: IETF.RFC.`9110`.Cache.Freshness.isFresh(control: $0, expires: $1, carried: $2, date: $3, lastModified: $4, now: $5, requestTime: $6, responseTime: $7, cache: $8, heuristics: $9 ? .allowed : .forbidden)"
    )
    public static func isFresh(
        control: IETF.RFC.`9110`.Cache.Control?,
        expires: IETF.RFC.`9110`.Cache.Expires?,
        carried: IETF.RFC.`9110`.Cache.Age?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime?,
        now: IETF.RFC.`5322`.DateTime,
        requestTime: IETF.RFC.`5322`.DateTime?,
        responseTime: IETF.RFC.`5322`.DateTime?,
        cache: IETF.RFC.`9110`.Cache.Kind,
        allowHeuristics: Bool
    ) -> Bool {
        Self.isFresh(
            control: control,
            expires: expires,
            carried: carried,
            date: date,
            lastModified: lastModified,
            now: now,
            requestTime: requestTime,
            responseTime: responseTime,
            cache: cache,
            heuristics: allowHeuristics ? .allowed : .forbidden
        )
    }

    @available(
        *,
        deprecated,
        message: "rewrite: IETF.RFC.`9110`.Cache.Freshness.staleDate(control: $0, expires: $1, date: $2, lastModified: $3, responseTime: $4, cache: $5, heuristics: $6 ? .allowed : .forbidden)"
    )
    public static func staleDate(
        control: IETF.RFC.`9110`.Cache.Control?,
        expires: IETF.RFC.`9110`.Cache.Expires?,
        date: IETF.RFC.`5322`.DateTime?,
        lastModified: IETF.RFC.`5322`.DateTime?,
        responseTime: IETF.RFC.`5322`.DateTime,
        cache: IETF.RFC.`9110`.Cache.Kind,
        allowHeuristics: Bool
    ) -> IETF.RFC.`5322`.DateTime? {
        Self.staleDate(
            control: control,
            expires: expires,
            date: date,
            lastModified: lastModified,
            responseTime: responseTime,
            cache: cache,
            heuristics: allowHeuristics ? .allowed : .forbidden
        )
    }
}
