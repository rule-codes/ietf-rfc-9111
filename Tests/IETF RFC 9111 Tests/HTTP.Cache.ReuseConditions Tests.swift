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
}
