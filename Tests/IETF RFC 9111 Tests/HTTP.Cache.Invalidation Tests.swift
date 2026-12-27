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

    @Test
    func `A server error invalidates nothing`() {
        #expect(RFC9111.Cache.Invalidation.targets(method: .put, status: 500, target: .asterisk).isEmpty)
    }

    @Test(arguments: [HTTP.Method.put, .delete, .post])
    func `Each unsafe method invalidates its target`(method: HTTP.Method) {
        #expect(
            RFC9111.Cache.Invalidation.targets(method: method, status: 204, target: .asterisk)
                == [.requestTarget(.asterisk)]
        )
    }

    @Test
    func `Only the request target must be invalidated`() throws {
        let uri = try IETF.RFC.`3986`.URI("https://example.com/b")

        #expect(!RFC9111.Cache.Invalidation.Target.location(uri).isMandatory)
        #expect(!RFC9111.Cache.Invalidation.Target.contentLocation(uri).isMandatory)
    }

    @Test
    func `A Content-Location is invalidated only at the same origin`() throws {
        let target = HTTP.Target.resource(try IETF.RFC.`3986`.URI("https://example.com/a"))
        func targets(_ contentLocation: String) throws -> [RFC9111.Cache.Invalidation.Target] {
            RFC9111.Cache.Invalidation.targets(
                method: .put,
                status: 200,
                target: target,
                contentLocation: try IETF.RFC.`3986`.URI(contentLocation)
            )
        }

        let explicitPort = try IETF.RFC.`3986`.URI("https://example.com:443/b")
        #expect(try targets("https://example.com:443/b") == [.requestTarget(target), .contentLocation(explicitPort)])
        #expect(try targets("https://example.com:8443/b") == [.requestTarget(target)])
        #expect(try targets("http://example.com/b") == [.requestTarget(target)])
    }

    @Test
    func `A target without an origin does not refuse a Location`() throws {
        let location = try IETF.RFC.`3986`.URI("https://example.com/b")
        let relative = HTTP.Target.resource(try IETF.RFC.`3986`.URI("/a"))

        for target in [HTTP.Target.asterisk, relative] {
            #expect(
                RFC9111.Cache.Invalidation.targets(method: .post, status: 201, target: target, location: location)
                    == [.requestTarget(target), .location(location)]
            )
        }
    }

    @Test
    func `Port 80 is not assumed for a scheme that has no default port`() throws {
        let target = HTTP.Target.resource(try IETF.RFC.`3986`.URI("foo://example.com/a"))
        let location = try IETF.RFC.`3986`.URI("foo://example.com:80/b")

        #expect(
            RFC9111.Cache.Invalidation.targets(method: .post, status: 201, target: target, location: location)
                == [.requestTarget(target)]
        )
    }
}
