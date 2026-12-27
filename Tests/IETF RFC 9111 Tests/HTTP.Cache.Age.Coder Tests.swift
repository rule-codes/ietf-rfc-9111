#if Coder
    import Byte
    import Cardinal
    import Coder
    import Cursor
    import IETF_RFC_9110
    import IETF_RFC_9111
    import Testing

    @Suite
    struct `RFC9111.Cache.Age.Coder Tests` {

        @Test
        func `An age round-trips through bytes`() throws {
            let age = RFC9111.Cache.Age(seconds: 120)

            var bytes: [Byte] = []
            try RFC9111.Cache.Age.coder.serialize(age, into: &bytes)
            #expect(bytes == [Byte](utf8: "120"))

            var input = bytes[...]
            #expect(try RFC9111.Cache.Age.coder.parse(&input) == age)
            #expect(input.isEmpty)
        }

        @Test
        func `An age stops at the first non-digit`() throws {
            var input = [Byte](utf8: "120, 30")[...]

            #expect(try RFC9111.Cache.Age.coder.parse(&input) == RFC9111.Cache.Age(seconds: 120))
            #expect(input.first?.bitPattern == 0x2C)
        }

        @Test
        func `An empty age is refused`() {
            var input = [Byte](utf8: "invalid")[...]

            #expect(throws: RFC9111.Cache.Age.Error.empty) {
                try RFC9111.Cache.Age.coder.parse(&input)
            }
        }

        @Test
        func `A negative age is not a number of seconds`() {
            var input = [Byte](utf8: "-5")[...]

            #expect(throws: RFC9111.Cache.Age.Error.empty) {
                try RFC9111.Cache.Age.coder.parse(&input)
            }
        }

        @Test(arguments: [0, 9, 10, 99, 100, UInt.max - 1, UInt.max])
        func `Every length of age round-trips`(seconds: UInt) throws {
            let age = RFC9111.Cache.Age(seconds: Cardinal(seconds))

            var bytes: [Byte] = []
            try RFC9111.Cache.Age.coder.serialize(age, into: &bytes)
            #expect(String(decoding: bytes, as: UTF8.self) == String(seconds))

            var input = bytes[...]
            #expect(try RFC9111.Cache.Age.coder.parse(&input) == age)
        }

        @Test(arguments: ["18446744073709551616", "18446744073709551620", "99999999999999999999999", "184467440737095516160"])
        func `An age too large to hold is read as 2 to the power 31`(text: String) throws {
            var input = [Byte](utf8: text)[...]

            #expect(try RFC9111.Cache.Age.coder.parse(&input) == 2_147_483_648)
            #expect(input.isEmpty)
        }
    }
#endif
