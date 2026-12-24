#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import Byte
    import Cardinal
    import IETF_RFC_5322
    import IETF_RFC_9110
    import IETF_RFC_9111
    import Testing

    extension Allocations {
        static let ageText: [Byte] = [Byte](utf8: "120")
        static let controlText: [Byte] = [Byte](utf8: "max-age=3600, no-store, public")
        static let expiresDate = IETF.RFC.`9111`.Cache.Expires(date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))
        static let expiresText: [Byte] = [Byte](utf8: "Sun, 06 Nov 1994 08:49:37 GMT")
        static let codedControl: IETF.RFC.`9111`.Cache.Control = {
            var control = IETF.RFC.`9111`.Cache.Control()
            control.maxAge = 3600
            control.noStore = true
            return control
        }()

        @Test
        func `IETF.RFC.9110.Cache.Age.Coder.init() makes a coder`() {
            Self.record("IETF.RFC.`9111`.Cache.Age.Coder.init()", expected: 0) {
                Benchmark.consume(IETF.RFC.`9111`.Cache.Age.Coder<ArraySlice<Byte>, [Byte]>())
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Age.coder makes a coder`() {
            Self.record("IETF.RFC.`9111`.Cache.Age.coder", expected: 0) { Benchmark.consume(IETF.RFC.`9111`.Cache.Age.coder) }
        }

        @Test
        func `IETF.RFC.9110.Cache.Age.Coder.parse(_:) reads the seconds`() {
            Self.record("IETF.RFC.`9111`.Cache.Age.Coder.parse(_:)", expected: 0) {
                var input = Self.ageText[...]
                do throws(IETF.RFC.`9111`.Cache.Age.Error) { Benchmark.consume(try IETF.RFC.`9111`.Cache.Age.coder.parse(&input)) } catch {}
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Age.Coder.serialize(_:into:) writes the seconds`() {
            // CEILING: the buffer is one array.
            Self.record("IETF.RFC.`9111`.Cache.Age.Coder.serialize(_:into:)", expected: 1) {
                var buffer: [Byte] = []
                do throws(IETF.RFC.`9111`.Cache.Age.Error) { try IETF.RFC.`9111`.Cache.Age.coder.serialize(120, into: &buffer) } catch {}
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Control.Coder.init() makes a coder`() {
            Self.record("IETF.RFC.`9111`.Cache.Control.Coder.init()", expected: 0) {
                Benchmark.consume(IETF.RFC.`9111`.Cache.Control.Coder<ArraySlice<Byte>, [Byte]>())
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Control.coder makes a coder`() {
            Self.record("IETF.RFC.`9111`.Cache.Control.coder", expected: 0) { Benchmark.consume(IETF.RFC.`9111`.Cache.Control.coder) }
        }

        @Test
        func `IETF.RFC.9110.Cache.Control.Coder.parse(_:) reads the directives`() {
            // CEILING: the line becomes a string and IETF RFC 9110's Field.Value.directives splits it into strings, each name lowercased.
            Self.record("IETF.RFC.`9111`.Cache.Control.Coder.parse(_:)", expected: 92) {
                var input = Self.controlText[...]
                Benchmark.consume(IETF.RFC.`9111`.Cache.Control.coder.parse(&input))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Control.Coder.serialize(_:into:) writes the directives`() {
            // CEILING: each directive is a string, joined into one, then copied into the buffer.
            Self.record("IETF.RFC.`9111`.Cache.Control.Coder.serialize(_:into:)", expected: 5) {
                var buffer: [Byte] = []
                IETF.RFC.`9111`.Cache.Control.coder.serialize(Self.codedControl, into: &buffer)
                Benchmark.consume(buffer)
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Expires.Coder.init(now:) makes a coder`() {
            Self.record("IETF.RFC.`9111`.Cache.Expires.Coder.init(now:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`9111`.Cache.Expires.Coder<ArraySlice<Byte>, [Byte]>(now: Self.expiresDate.date))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Expires.coder(now:) makes a coder`() {
            Self.record("IETF.RFC.`9111`.Cache.Expires.coder(now:)", expected: 0) { Benchmark.consume(IETF.RFC.`9111`.Cache.Expires.coder(now: Self.expiresDate.date)) }
        }

        @Test
        func `IETF.RFC.9110.Cache.Expires.Coder.parse(_:) reads an IMF-fixdate`() {
            // CEILING: IETF RFC 5322's DateTime(ascii:) and Calendar.Gregorian.Moment of rule-codes/calendar.
            Self.record("IETF.RFC.`9111`.Cache.Expires.Coder.parse(_:)", expected: 298) {
                var input = Self.expiresText[...]
                do throws(IETF.RFC.`9111`.Cache.Expires.Error) { Benchmark.consume(try IETF.RFC.`9111`.Cache.Expires.coder(now: Self.expiresDate.date).parse(&input)) } catch {}
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Expires.Coder.serialize(_:into:) writes an IMF-fixdate`() {
            // CEILING: IETF RFC 5322's DateTime description reads its calendar fields from rule-codes/calendar.
            Self.record("IETF.RFC.`9111`.Cache.Expires.Coder.serialize(_:into:)", expected: 516) {
                var buffer: [Byte] = []
                do throws(IETF.RFC.`9111`.Cache.Expires.Error) { try IETF.RFC.`9111`.Cache.Expires.coder(now: Self.expiresDate.date).serialize(Self.expiresDate, into: &buffer) } catch {}
                Benchmark.consume(buffer)
            }
        }
    }
#endif
