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

        @Test
        func `An expiration round-trips through IMF-fixdate`() throws {
            let expires = RFC9111.Cache.Expires(date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 784_111_777))

            var bytes: [Byte] = []
            try RFC9111.Cache.Expires.coder.serialize(expires, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == "Sun, 06 Nov 1994 08:49:37 GMT")

            var input = bytes[...]
            #expect(try RFC9111.Cache.Expires.coder.parse(&input) == expires)
        }

        @Test
        func `A malformed date is refused`() {
            var input = [Byte](utf8: "2024-11-16")[...]

            #expect(throws: RFC9111.Cache.Expires.Error.invalidDate("2024-11-16")) {
                try RFC9111.Cache.Expires.coder.parse(&input)
            }
        }

        @Test
        func `An empty value is refused`() {
            var input = [Byte](utf8: "")[...]

            #expect(throws: RFC9111.Cache.Expires.Error.empty) {
                try RFC9111.Cache.Expires.coder.parse(&input)
            }
        }
    }
#endif
