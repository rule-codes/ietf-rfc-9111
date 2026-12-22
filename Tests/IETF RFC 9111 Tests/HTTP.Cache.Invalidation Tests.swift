import IETF_RFC_3986
import IETF_RFC_9110
import IETF_RFC_9111
import Testing

@Suite
struct `RFC9111.Cache.Invalidation Tests` {

    @Test
    func `A safe method invalidates nothing`() throws {
        let target = HTTP.Target.resource(try IETF.RFC.`3986`.URI("https://example.com/a"))

        #expect(
            RFC9111.Cache.Invalidation.targets(method: .get, status: 200, target: target).isEmpty
        )
    }

    @Test
    func `An unsafe method invalidates its own target`() throws {
        let target = HTTP.Target.resource(try IETF.RFC.`3986`.URI("https://example.com/a"))

        let targets = RFC9111.Cache.Invalidation.targets(
            method: .post,
            status: 200,
            target: target
        )

        #expect(targets == [.requestTarget(target)])
        #expect(targets.first?.isMandatory == true)
    }

    @Test
    func `A same-origin Location is invalidated too`() throws {
        let target = HTTP.Target.resource(try IETF.RFC.`3986`.URI("https://example.com/a"))
        let location = try IETF.RFC.`3986`.URI("https://example.com/b")

        let targets = RFC9111.Cache.Invalidation.targets(
            method: .post,
            status: 201,
            target: target,
            location: location
        )

        #expect(targets == [.requestTarget(target), .location(location)])
    }

    @Test
    func `A cross-origin Location is left alone`() throws {
        let target = HTTP.Target.resource(try IETF.RFC.`3986`.URI("https://example.com/a"))
        let location = try IETF.RFC.`3986`.URI("https://elsewhere.example/b")

        #expect(
            RFC9111.Cache.Invalidation.targets(
                method: .post,
                status: 201,
                target: target,
                location: location
            ) == [.requestTarget(target)]
        )
    }

    @Test
    func `A failed request invalidates nothing`() throws {
        let target = HTTP.Target.resource(try IETF.RFC.`3986`.URI("https://example.com/a"))

        #expect(
            RFC9111.Cache.Invalidation.targets(method: .post, status: 404, target: target).isEmpty
        )
    }

    @Test
    func `A Location without a port is same-origin under a scheme that has no default port`() throws {
        let target = HTTP.Target.resource(try IETF.RFC.`3986`.URI("foo://example.com/a"))
        let location = try IETF.RFC.`3986`.URI("foo://example.com/b")

        #expect(
            RFC9111.Cache.Invalidation.targets(method: .post, status: 201, target: target, location: location)
                == [.requestTarget(target), .location(location)]
        )
    }
}
