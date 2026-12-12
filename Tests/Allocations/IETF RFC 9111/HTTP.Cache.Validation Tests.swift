#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_3986
    import IETF_RFC_9110
    import IETF_RFC_9111
    import Testing

    extension Allocations {
        static let storedResponse = IETF.RFC.`9110`.Message.Response<Int>(
            status: 200,
            headers: [IETF.RFC.`9110`.Field(name: .etag, value: .init(unchecked: "\"abc\""))],
            content: 1
        )
        static let validationResponse = IETF.RFC.`9110`.Message.Response<Int>(
            status: 304,
            headers: [IETF.RFC.`9110`.Field(name: .etag, value: .init(unchecked: "\"def\""))]
        )
        static let originalRequest = IETF.RFC.`9110`.Message.Request<Int>(method: .get, target: .asterisk)
        static let invalidatedTarget: IETF.RFC.`9110`.Target = {
            do { return .resource(try IETF.RFC.`3986`.URI("https://example.com/a")) } catch { return .asterisk }
        }()

        @Test
        func `IETF.RFC.9110.Cache.Validation.request(for:from:) adds If-None-Match`() {
            // CEILING: the request's headers grow by one field.
            Self.record("IETF.RFC.`9110`.Cache.Validation.request(for:from:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Validation.request(for: Self.storedResponse, from: Self.originalRequest))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Validation.outcome updates the stored response`() {
            // CEILING: the stored headers are updated in a new list.
            Self.record("IETF.RFC.`9110`.Cache.Validation.outcome(of:storedResponse:storedControl:cache:)", expected: 1) {
                Benchmark.consume(
                    IETF.RFC.`9110`.Cache.Validation.outcome(of: Self.validationResponse, storedResponse: Self.storedResponse, storedControl: nil)
                )
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Invalidation.targets lists the request target`() {
            // CEILING: the targets are one list.
            Self.record("IETF.RFC.`9110`.Cache.Invalidation.targets(method:status:target:location:contentLocation:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Invalidation.targets(method: .post, status: 200, target: Self.invalidatedTarget))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Invalidation.Target.isMandatory reads the case`() {
            Self.record("IETF.RFC.`9110`.Cache.Invalidation.Target.isMandatory", expected: 0) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Invalidation.Target.requestTarget(Self.invalidatedTarget).isMandatory)
            }
        }
    }
#endif
