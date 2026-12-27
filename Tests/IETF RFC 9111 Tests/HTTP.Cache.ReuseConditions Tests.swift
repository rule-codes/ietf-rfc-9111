import IETF_RFC_9110
import IETF_RFC_9111
import Testing

@Suite
struct `RFC9111.Cache.ReuseConditions Tests` {

    @Test
    func `A fresh response is reused`() {
        let decision = RFC9111.Cache.ReuseConditions.canReuse(
            response: nil,
            request: nil,
            age: 10,
            freshnessLifetime: 60
        )

        #expect(decision == .canReuse(fresh: true))
        #expect(decision.allowsReuse)
    }

    @Test
    func `no-cache on the request forces validation`() {
        var request = RFC9111.Cache.Control()
        request.noCache = true

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(
                response: nil,
                request: request,
                age: 10,
                freshnessLifetime: 60
            ) == .mustValidate(reason: .requestNoCacheDirective)
        )
    }

    @Test
    func `max-stale permits a stale response`() {
        var request = RFC9111.Cache.Control()
        request.maxStale = .some(.some(30))

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(
                response: nil,
                request: request,
                age: 80,
                freshnessLifetime: 60
            ) == .canReuse(fresh: false)
        )
    }

    @Test
    func `must-revalidate refuses a stale response`() {
        var response = RFC9111.Cache.Control()
        response.mustRevalidate = true

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(
                response: response,
                request: nil,
                age: 80,
                freshnessLifetime: 60
            ) == .mustValidate(reason: .mustRevalidateDirective)
        )
    }

    @Test
    func `stale-while-revalidate serves the stale response`() {
        var response = RFC9111.Cache.Control()
        response.staleWhileRevalidate = 30

        let decision = RFC9111.Cache.ReuseConditions.canReuse(
            response: response,
            request: nil,
            age: 80,
            freshnessLifetime: 60
        )

        #expect(decision == .canReuseStaleWhileRevalidating)
        #expect(decision.requiresValidation)
    }

    @Test
    func `proxy-revalidate refuses a stale response in a shared cache`() {
        var response = RFC9111.Cache.Control()
        response.proxyRevalidate = true

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(
                response: response,
                request: nil,
                age: 80,
                freshnessLifetime: 60,
                cache: .shared
            ) == .mustValidate(reason: .proxyRevalidateDirective)
        )
    }

    @Test
    func `proxy-revalidate does not bind a private cache`() {
        var response = RFC9111.Cache.Control()
        response.proxyRevalidate = true
        var request = RFC9111.Cache.Control()
        request.maxStale = .some(.some(30))

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(
                response: response,
                request: request,
                age: 80,
                freshnessLifetime: 60,
                cache: .private
            ) == .canReuse(fresh: false)
        )
    }

    @Test
    func `A response as old as its lifetime is stale`() {
        let decision = RFC9111.Cache.ReuseConditions.canReuse(
            response: nil,
            request: nil,
            age: 60,
            freshnessLifetime: 60
        )

        #expect(decision == .mustValidate(reason: .staleWithoutPermission))
        #expect(!decision.allowsReuse)
        #expect(decision.requiresValidation)
    }

    @Test
    func `no-cache on the response forces validation`() {
        var response = RFC9111.Cache.Control()
        response.noCache = true

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(response: response, request: nil, age: 10, freshnessLifetime: 60)
                == .mustValidate(reason: .responseNoCacheDirective)
        )
    }

    @Test(arguments: [(10.0, true), (11.0, false)])
    func `max-age on the request bounds the age of a fresh response`(age: Double, isReused: Bool) {
        var request = RFC9111.Cache.Control()
        request.maxAge = 10

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(response: nil, request: request, age: age, freshnessLifetime: 60)
                == (isReused ? .canReuse(fresh: true) : .mustValidate(reason: .exceedsRequestMaxAge))
        )
    }

    @Test(arguments: [(40.0, true), (41.0, false)])
    func `min-fresh asks for that much freshness still to come`(age: Double, isReused: Bool) {
        var request = RFC9111.Cache.Control()
        request.minFresh = 20

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(response: nil, request: request, age: age, freshnessLifetime: 60)
                == (isReused ? .canReuse(fresh: true) : .mustValidate(reason: .insufficientRemainingFreshness))
        )
    }

    @Test(arguments: [(90.0, true), (91.0, false)])
    func `max-stale bounds the staleness`(age: Double, isReused: Bool) {
        var request = RFC9111.Cache.Control()
        request.maxStale = .some(.some(30))

        #expect(
            RFC9111.Cache.ReuseConditions.canReuse(response: nil, request: request, age: age, freshnessLifetime: 60)
                == (isReused ? .canReuse(fresh: false) : .mustValidate(reason: .exceedsMaxStale))
        )
    }

    @Test
    func `max-stale without a value permits any staleness`() {
        var request = RFC9111.Cache.Control()
        request.maxStale = .some(nil)

        let decision = RFC9111.Cache.ReuseConditions.canReuse(
            response: nil,
            request: request,
            age: 1_000_000,
            freshnessLifetime: 60
        )

        #expect(decision == .canReuse(fresh: false))
        #expect(!decision.requiresValidation)
    }

    @Test(arguments: [(90.0, true), (91.0, false)])
    func `stale-while-revalidate bounds the staleness`(age: Double, isReused: Bool) {
        var response = RFC9111.Cache.Control()
        response.staleWhileRevalidate = 30

        let decision = RFC9111.Cache.ReuseConditions.canReuse(
            response: response,
            request: nil,
            age: age,
            freshnessLifetime: 60
        )

        #expect(decision == (isReused ? .canReuseStaleWhileRevalidating : .mustValidate(reason: .staleWithoutPermission)))
        #expect(decision.allowsReuse == isReused)
    }
}
