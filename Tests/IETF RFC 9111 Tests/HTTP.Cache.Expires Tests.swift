import IETF_RFC_5322
import IETF_RFC_9110
import IETF_RFC_9111
import Testing

@Suite
struct `RFC9111.Cache.Expires Tests` {

    @Test
    func `An expiration in the past has expired`() {
        let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_445_412_480)
        let expires = RFC9111.Cache.Expires(
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: now.secondsSinceEpoch - 3600)
        )

        #expect(expires.isExpired(at: now))
        #expect(expires.timeRemaining(from: now) == -3600)
    }

    @Test
    func `An expiration in the future has not expired`() {
        let now = IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1_445_412_480)
        let expires = RFC9111.Cache.Expires(
            date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: now.secondsSinceEpoch + 3600)
        )

        #expect(!expires.isExpired(at: now))
        #expect(expires.timeRemaining(from: now) == 3600)
    }

    @Test
    func `Expirations order by date`() {
        let earlier = RFC9111.Cache.Expires(date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 1000))
        let later = RFC9111.Cache.Expires(date: IETF.RFC.`5322`.DateTime(secondsSinceEpoch: 2000))

        #expect(earlier < later)
    }
}
