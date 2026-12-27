#if Coder
    import Byte
    import Coder
    import Cursor
    import IETF_RFC_9110
    import IETF_RFC_9111
    import Testing

    @Suite
    struct `RFC9111.Cache.Control.Coder Tests` {

        @Test
        func `Directives round-trip through bytes`() throws {
            var control = RFC9111.Cache.Control()
            control.maxAge = 3600
            control.noStore = true
            control.isPublic = true

            var bytes: [Byte] = []
            RFC9111.Cache.Control.coder.serialize(control, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == "max-age=3600, no-store, public")

            var input = bytes[...]
            #expect(RFC9111.Cache.Control.coder.parse(&input) == control)
        }

        @Test
        func `A valueless directive parses as present`() {
            var input = [Byte](utf8: "no-cache, max-stale")[...]
            let control = RFC9111.Cache.Control.coder.parse(&input)

            #expect(control.noCache)
            #expect(control.maxStale == .some(nil))
        }

        @Test
        func `A quoted private directive carries field names`() {
            var input = [Byte](utf8: "private=\"set-cookie, authorization\"")[...]
            let control = RFC9111.Cache.Control.coder.parse(&input)

            #expect(control.private == .some(["set-cookie", "authorization"]))
        }

        @Test
        func `An unknown directive is ignored`() {
            var input = [Byte](utf8: "max-age=60, surrogate-control=none")[...]
            let control = RFC9111.Cache.Control.coder.parse(&input)

            #expect(control.maxAge == 60)
        }

        @Test
        func `Every directive has its exact form and is read back`() {
            var control = RFC9111.Cache.Control()
            control.maxAge = 1
            control.maxStale = .some(.some(2))
            control.minFresh = 3
            control.noCache = true
            control.noStore = true
            control.noTransform = true
            control.onlyIfCached = true
            control.mustRevalidate = true
            control.mustUnderstand = true
            control.private = .some(["set-cookie", "age"])
            control.proxyRevalidate = true
            control.isPublic = true
            control.sMaxage = 4
            control.immutable = true
            control.staleWhileRevalidate = 5
            control.staleIfError = 6

            var bytes: [Byte] = []
            RFC9111.Cache.Control.coder.serialize(control, into: &bytes)
            #expect(
                String(decoding: bytes, as: UTF8.self)
                    == "max-age=1, max-stale=2, min-fresh=3, no-cache, no-store, no-transform, only-if-cached, "
                    + "must-revalidate, must-understand, private=\"set-cookie, age\", proxy-revalidate, public, "
                    + "s-maxage=4, immutable, stale-while-revalidate=5, stale-if-error=6"
            )

            var input = bytes[...]
            #expect(RFC9111.Cache.Control.coder.parse(&input) == control)
        }

        @Test
        func `max-stale and private without a value are written bare`() {
            var control = RFC9111.Cache.Control()
            control.maxStale = .some(nil)
            control.private = .some(nil)

            var bytes: [Byte] = []
            RFC9111.Cache.Control.coder.serialize(control, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == "max-stale, private")

            var input = bytes[...]
            #expect(RFC9111.Cache.Control.coder.parse(&input) == control)

            control.private = .some([])
            bytes = []
            RFC9111.Cache.Control.coder.serialize(control, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == "max-stale, private")
        }

        @Test(arguments: ["max-age", "max-age=", "max-age=-1", "max-age=1.5", "max-age=/", "max-age=:"])
        func `A max-age that is no number of seconds is ignored`(text: String) {
            var input = [Byte](utf8: text)[...]

            #expect(RFC9111.Cache.Control.coder.parse(&input) == RFC9111.Cache.Control())
        }

        @Test
        func `Seconds too large to hold are read as 2 to the power 31`() {
            var input = [Byte](utf8: "max-age=9223372036854775808, s-maxage=90")[...]
            let control = RFC9111.Cache.Control.coder.parse(&input)

            #expect(control.maxAge == 2_147_483_648)
            #expect(control.sMaxage == 90)
        }
    }
#endif
