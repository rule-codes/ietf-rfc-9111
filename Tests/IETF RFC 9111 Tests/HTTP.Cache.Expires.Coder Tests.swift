#if Coder
    import Byte
    import Coder
    import Cursor
    import IETF_RFC_5322
    import IETF_RFC_9110
    import IETF_RFC_9111
    import Testing

    @Suite
    struct `RFC9111.Cache.Expires.Coder Tests` {

        static let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_798_000_000)

        @Test
        func `An expiration round-trips through IMF-fixdate`() throws {
            let expires = RFC9111.Cache.Expires(date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))

            var bytes: [Byte] = []
            try RFC9111.Cache.Expires.coder(now: Self.now).serialize(expires, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == "Sun, 06 Nov 1994 08:49:37 GMT")

            var input = bytes[...]
            #expect(try RFC9111.Cache.Expires.coder(now: Self.now).parse(&input) == expires)
        }

        @Test
        func `An RFC 850 date is read against the moment given`() throws {
            var input = [Byte](utf8: "Sunday, 06-Nov-94 08:49:37 GMT")[...]

            #expect(try RFC9111.Cache.Expires.coder(now: Self.now).parse(&input).date.secondsSinceEpoch == 784_111_777)
        }

        @Test
        func `A malformed date is refused`() {
            var input = [Byte](utf8: "2024-11-16")[...]

            #expect(throws: RFC9111.Cache.Expires.Error.invalidDate("2024-11-16")) {
                try RFC9111.Cache.Expires.coder(now: Self.now).parse(&input)
            }
        }

        @Test
        func `An empty value is refused`() {
            var input = [Byte](utf8: "")[...]

            #expect(throws: RFC9111.Cache.Expires.Error.empty) {
                try RFC9111.Cache.Expires.coder(now: Self.now).parse(&input)
            }
        }

        @Test
        func `Blanks around the date are passed over, and the line ends the value`() throws {
            var input = [Byte](utf8: " \t Sun, 06 Nov 1994 08:49:37 GMT\t \r\nAge: 1")[...]

            #expect(try RFC9111.Cache.Expires.coder(now: Self.now).parse(&input).date.secondsSinceEpoch == 784_111_777)
            #expect(input.first?.bitPattern == 0x0D)
        }
    }
#endif
