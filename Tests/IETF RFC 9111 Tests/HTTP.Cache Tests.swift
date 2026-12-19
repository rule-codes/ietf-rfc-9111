#if Coder
    import Byte
    import Coder
    import Cursor
    import IETF_RFC_9110
    import IETF_RFC_9111
    import Testing

    extension RFC9111.Cache {
        @Suite
        struct Test {
            @Suite
            struct `Edge Case` {
                @Test
                func `an age too large to represent is read as two to the thirty-first`() throws {
                    var input = [Byte](utf8: "99999999999999999999")[...]
                    #expect(try RFC9111.Cache.Age.coder.parse(&input) == RFC9111.Cache.Age(seconds: 2_147_483_648))
                }

                @Test
                func `a max-age too large to represent is read as two to the thirty-first`() throws {
                    var input = [Byte](utf8: "max-age=99999999999999999999, s-maxage=99999999999999999999")[...]
                    let control = RFC9111.Cache.Control.coder.parse(&input)
                    #expect(control.maxAge == 2_147_483_648)
                    #expect(control.sMaxage == 2_147_483_648)
                }

                @Test
                func `a signed delta-seconds value is ignored`() throws {
                    var input = [Byte](utf8: "max-age=-5, min-fresh=+5")[...]
                    let control = RFC9111.Cache.Control.coder.parse(&input)
                    #expect(control.maxAge == nil)
                    #expect(control.minFresh == nil)
                }
            }
        }
    }
#endif
