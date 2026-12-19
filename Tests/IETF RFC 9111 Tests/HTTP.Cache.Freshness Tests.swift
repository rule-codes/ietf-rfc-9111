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
    func `A stale date exists only for a positive lifetime`() {
        var control = RFC9111.Cache.Control()
        control.maxAge = 60

        #expect(
            RFC9111.Cache.Freshness.staleDate(
                control: control,
                expires: nil,
                date: Self.date,
                responseTime: Self.date
            ) == IETF.RFC.`5322`.DateTime(secondsSinceEpoch: Self.date.secondsSinceEpoch + 60)
        )

        #expect(
            RFC9111.Cache.Freshness.staleDate(
                control: nil,
                expires: nil,
                date: Self.date,
                responseTime: Self.date
            ) == nil
        )
    }
}
