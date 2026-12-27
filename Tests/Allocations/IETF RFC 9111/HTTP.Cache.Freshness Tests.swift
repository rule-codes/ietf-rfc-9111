#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Cardinal
    import IETF_RFC_5322
    import IETF_RFC_9110
    import IETF_RFC_9111
    import Testing

    extension Allocations {
        static let freshDate = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_445_412_480)
        static let freshNow = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_445_412_580)
        static let freshModified = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_445_402_480)
        static let freshExpires = IETF.RFC.`9111`.Cache.Expires(date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_445_416_080))
        static let laterExpires = IETF.RFC.`9111`.Cache.Expires(date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_445_419_680))

        @Test
        func `IETF.RFC.9110.Cache.Age.init(seconds:) keeps the seconds`() {
            Self.record("IETF.RFC.`9111`.Cache.Age.init(seconds:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`9111`.Cache.Age(seconds: Cardinal(120 as UInt)))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Expires.init(date:) keeps the date`() {
            Self.record("IETF.RFC.`9111`.Cache.Expires.init(date:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`9111`.Cache.Expires(date: Self.freshDate))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Expires.isExpired(at:) compares the dates`() {
            // CEILING: each date's secondsSinceEpoch reads Calendar.Gregorian.Moment.seconds of rule-codes/calendar.
            Self.record("IETF.RFC.`9111`.Cache.Expires.isExpired(at:)", expected: 204) {
                Benchmark.consume(Self.freshExpires.isExpired(at: Self.freshNow))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Expires.timeRemaining(from:) subtracts the dates`() {
            // CEILING: each date's secondsSinceEpoch reads Calendar.Gregorian.Moment.seconds of rule-codes/calendar.
            Self.record("IETF.RFC.`9111`.Cache.Expires.timeRemaining(from:)", expected: 204) {
                Benchmark.consume(Self.freshExpires.timeRemaining(from: Self.freshNow))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Expires.< compares the dates`() {
            // CEILING: each date's secondsSinceEpoch reads Calendar.Gregorian.Moment.seconds of rule-codes/calendar.
            Self.record("IETF.RFC.`9111`.Cache.Expires.<(_:_:)", expected: 204) {
                Benchmark.consume(Self.freshExpires < Self.laterExpires)
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Freshness.age adds the delays`() {
            // CEILING: six secondsSinceEpoch reads of Calendar.Gregorian.Moment.seconds (rule-codes/calendar).
            Self.record("IETF.RFC.`9111`.Cache.Freshness.age(carried:date:now:requestTime:responseTime:)", expected: 612) {
                Benchmark.consume(
                    IETF.RFC.`9111`.Cache.Freshness.age(carried: 5, date: Self.freshDate, now: Self.freshNow, requestTime: Self.freshDate, responseTime: Self.freshDate)
                )
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Freshness.heuristicLifetime takes a tenth`() {
            // CEILING: two secondsSinceEpoch reads of Calendar.Gregorian.Moment.seconds (rule-codes/calendar).
            Self.record("IETF.RFC.`9111`.Cache.Freshness.heuristicLifetime(date:lastModified:)", expected: 204) {
                Benchmark.consume(IETF.RFC.`9111`.Cache.Freshness.heuristicLifetime(date: Self.freshDate, lastModified: Self.freshModified))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Freshness.lifetime reads Expires`() {
            // CEILING: two secondsSinceEpoch reads of Calendar.Gregorian.Moment.seconds (rule-codes/calendar).
            Self.record("IETF.RFC.`9111`.Cache.Freshness.lifetime(control:expires:date:lastModified:cache:heuristics:)", expected: 204) {
                Benchmark.consume(
                    IETF.RFC.`9111`.Cache.Freshness.lifetime(control: nil, expires: Self.freshExpires, date: Self.freshDate, lastModified: nil, cache: .private, heuristics: .forbidden)
                )
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Freshness.isFresh compares age and lifetime`() {
            // CEILING: two secondsSinceEpoch reads of Calendar.Gregorian.Moment.seconds (rule-codes/calendar).
            Self.record("IETF.RFC.`9111`.Cache.Freshness.isFresh(control:expires:carried:date:lastModified:now:requestTime:responseTime:cache:heuristics:)", expected: 204) {
                Benchmark.consume(
                    IETF.RFC.`9111`.Cache.Freshness.isFresh(
                        control: nil,
                        expires: Self.freshExpires,
                        carried: nil,
                        date: Self.freshDate,
                        lastModified: nil,
                        now: Self.freshNow,
                        requestTime: nil,
                        responseTime: nil,
                        cache: .private,
                        heuristics: .forbidden
                    )
                )
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Freshness.staleDate adds the lifetime`() {
            // CEILING: secondsSinceEpoch reads and a new Moment of rule-codes/calendar.
            Self.record("IETF.RFC.`9111`.Cache.Freshness.staleDate(control:expires:date:lastModified:responseTime:cache:heuristics:)", expected: 460) {
                do throws(IETF.RFC.`5322`.DateTime.Error) {
                    Benchmark.consume(
                        try IETF.RFC.`9111`.Cache.Freshness.staleDate(
                            control: nil,
                            expires: Self.freshExpires,
                            date: Self.freshDate,
                            lastModified: nil,
                            responseTime: Self.freshDate,
                            cache: .private,
                            heuristics: .forbidden
                        )
                    )
                } catch {}
            }
        }
    }
#endif
