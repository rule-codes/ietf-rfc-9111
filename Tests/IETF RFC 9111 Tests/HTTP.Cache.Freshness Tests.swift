import Cardinal
import IETF_RFC_5322
import IETF_RFC_9110
import IETF_RFC_9111
import Testing

@Suite
struct `RFC9111.Cache.Freshness Tests` {

    static let date = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_445_412_480)

    @Test
    func `max-age gives the freshness lifetime`() {
        var control = RFC9111.Cache.Control()
        control.maxAge = 3600

        #expect(
            RFC9111.Cache.Freshness.lifetime(
                control: control,
                expires: nil,
                date: Self.date
            ) == 3600
        )
    }

    @Test
    func `s-maxage overrides max-age for a shared cache`() {
        var control = RFC9111.Cache.Control()
        control.maxAge = 60
        control.sMaxage = 600

        #expect(
            RFC9111.Cache.Freshness.lifetime(
                control: control,
                expires: nil,
                date: Self.date,
                cache: .shared
            ) == 600
        )

        #expect(
            RFC9111.Cache.Freshness.lifetime(
                control: control,
                expires: nil,
                date: Self.date
            ) == 60
        )
    }

    @Test
    func `Expires is the lifetime when no directive applies`() {
        let expires = RFC9111.Cache.Expires(
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: Self.date.secondsSinceEpoch + 120)
        )

        #expect(
            RFC9111.Cache.Freshness.lifetime(
                control: nil,
                expires: expires,
                date: Self.date
            ) == 120
        )
    }

    @Test
    func `Heuristics take a tenth of the time since last modification`() {
        let lastModified = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: Self.date.secondsSinceEpoch - 1000)

        #expect(
            RFC9111.Cache.Freshness.lifetime(
                control: nil,
                expires: nil,
                date: Self.date,
                lastModified: lastModified,
                heuristics: .allowed
            ) == 100
        )
    }

    @Test
    func `Without any indicator the lifetime is zero`() {
        #expect(
            RFC9111.Cache.Freshness.lifetime(
                control: nil,
                expires: nil,
                date: Self.date
            ) == 0
        )
    }

    @Test
    func `Age adds the carried age to the time resident in the cache`() {
        let responseTime = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: Self.date.secondsSinceEpoch + 10)
        let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: Self.date.secondsSinceEpoch + 100)

        #expect(
            RFC9111.Cache.Freshness.age(
                carried: RFC9111.Cache.Age(seconds: 5),
                date: Self.date,
                now: now,
                requestTime: Self.date,
                responseTime: responseTime
            ) == 105
        )
    }

    @Test
    func `A response younger than its lifetime is fresh`() {
        var control = RFC9111.Cache.Control()
        control.maxAge = 3600

        #expect(
            RFC9111.Cache.Freshness.isFresh(
                control: control,
                expires: nil,
                carried: nil,
                date: Self.date,
                now: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: Self.date.secondsSinceEpoch + 60),
                responseTime: Self.date
            )
        )
    }

    @Test
    func `A stale date exists only for a positive lifetime`() throws {
        var control = RFC9111.Cache.Control()
        control.maxAge = 60

        #expect(
            try RFC9111.Cache.Freshness.staleDate(
                control: control,
                expires: nil,
                date: Self.date,
                responseTime: Self.date
            ) == IETF.RFC.`5322`.DateTime(secondsSinceEpoch: Self.date.secondsSinceEpoch + 60)
        )

        #expect(
            try RFC9111.Cache.Freshness.staleDate(
                control: nil,
                expires: nil,
                date: Self.date,
                responseTime: Self.date
            ) == nil
        )
    }

    @Test
    func `A stale date past the last date there is overflows`() throws {
        var control = RFC9111.Cache.Control()
        control.maxAge = 60
        let last = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .max - 60)

        #expect(
            try RFC9111.Cache.Freshness.staleDate(control: control, expires: nil, date: nil, responseTime: last)
                == IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .max)
        )
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.overflow) {
            try RFC9111.Cache.Freshness.staleDate(
                control: control,
                expires: nil,
                date: nil,
                responseTime: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .max - 59)
            )
        }

        control.maxAge = .max
        #expect(throws: IETF.RFC.`5322`.DateTime.Error.overflow) {
            try RFC9111.Cache.Freshness.staleDate(control: control, expires: nil, date: nil, responseTime: Self.date)
        }
    }

    @Test
    func `The furthest dates apart still give a lifetime and an age`() {
        let first = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .min)
        let last = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: .max)
        let span = 0x1p64

        #expect(
            RFC9111.Cache.Freshness.lifetime(control: nil, expires: RFC9111.Cache.Expires(date: last), date: first)
                == span
        )
        #expect(
            RFC9111.Cache.Freshness.age(carried: nil, date: first, now: last, requestTime: first, responseTime: last)
                == span
        )
    }

    @Test
    func `Directives without a max-age leave the lifetime to Expires`() {
        var control = RFC9111.Cache.Control()
        control.isPublic = true

        #expect(
            RFC9111.Cache.Freshness.lifetime(
                control: control,
                expires: RFC9111.Cache.Expires(date: Self.date(120)),
                date: Self.date
            ) == 120
        )
    }

    @Test
    func `An Expires before the date gives no lifetime`() {
        let expires = RFC9111.Cache.Expires(date: Self.date(-1))

        #expect(RFC9111.Cache.Freshness.lifetime(control: nil, expires: expires, date: Self.date) == 0)
    }

    @Test
    func `A heuristic lifetime is at most a day and needs both dates`() {
        #expect(
            RFC9111.Cache.Freshness.heuristicLifetime(date: Self.date, lastModified: Self.date(-10_000_000)) == 86400
        )
        #expect(RFC9111.Cache.Freshness.heuristicLifetime(date: Self.date, lastModified: nil) == 0)
        #expect(RFC9111.Cache.Freshness.heuristicLifetime(date: nil, lastModified: Self.date) == 0)
    }

    @Test
    func `Without a date the age is the carried age`() {
        #expect(
            RFC9111.Cache.Freshness.age(carried: 5, date: nil, now: Self.date, responseTime: Self.date(-10)) == 5
        )
        #expect(RFC9111.Cache.Freshness.age(carried: nil, date: nil, now: Self.date) == 0)
    }

    @Test
    func `The apparent age counts when it is above the carried age`() {
        #expect(
            RFC9111.Cache.Freshness.age(
                carried: 5,
                date: Self.date,
                now: Self.date(100),
                requestTime: Self.date(38),
                responseTime: Self.date(40)
            ) == 100
        )
    }

    @Test
    func `A date after the response time counts as no apparent age`() {
        #expect(
            RFC9111.Cache.Freshness.age(
                carried: nil,
                date: Self.date(50),
                now: Self.date(100),
                responseTime: Self.date(40)
            ) == 60
        )
    }

    @Test
    func `A response as old as its lifetime is no longer fresh`() {
        var control = RFC9111.Cache.Control()
        control.maxAge = 60
        func isFresh(at now: IETF.RFC.`5322`.DateTime) -> Bool {
            RFC9111.Cache.Freshness.isFresh(
                control: control,
                expires: nil,
                carried: nil,
                date: Self.date,
                now: now,
                responseTime: Self.date
            )
        }

        #expect(isFresh(at: Self.date(59)))
        #expect(!isFresh(at: Self.date(60)))
    }

    static func date(_ offset: Int64) -> IETF.RFC.`5322`.DateTime {
        IETF.RFC.`5322`.DateTime(secondsSinceEpoch: date.secondsSinceEpoch + offset)
    }
}
