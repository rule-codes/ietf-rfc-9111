import Cardinal
import IETF_RFC_9110
import IETF_RFC_9111
import Testing

@Suite
struct `RFC9111.Cache.Age Tests` {

    @Test
    func `An age carries a number of seconds`() {
        #expect(RFC9111.Cache.Age(seconds: 120).seconds == 120)
        #expect(RFC9111.Cache.Age(seconds: 0).seconds == 0)
    }

    @Test
    func `An age is written as an integer literal`() {
        let age: RFC9111.Cache.Age = 120

        #expect(age == RFC9111.Cache.Age(seconds: 120))
    }

    @Test
    func `Ages order by seconds`() {
        #expect(RFC9111.Cache.Age(seconds: 100) < RFC9111.Cache.Age(seconds: 200))
        #expect(!(RFC9111.Cache.Age(seconds: 100) < RFC9111.Cache.Age(seconds: 100)))
    }

    @Test
    func `Equal ages hash alike`() {
        let set: Set<RFC9111.Cache.Age> = [120, 120, 121]

        #expect(set.count == 2)
    }
}
