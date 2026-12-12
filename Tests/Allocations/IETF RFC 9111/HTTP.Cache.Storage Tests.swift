#if (os(macOS) || os(Linux)) && !DEBUG
    import Benchmark
    import IETF_RFC_9110
    import IETF_RFC_9111
    import Testing

    extension Allocations {
        static let storedHeaders: IETF.RFC.`9110`.Message.Headers = [
            IETF.RFC.`9110`.Field(name: .etag, value: .init(unchecked: "\"abc\"")),
            IETF.RFC.`9110`.Field(name: .age, value: .init(unchecked: "5")),
            IETF.RFC.`9110`.Field(name: .acceptEncoding, value: .init(unchecked: "gzip")),
        ]
        static let notModifiedHeaders: IETF.RFC.`9110`.Message.Headers = [
            IETF.RFC.`9110`.Field(name: .etag, value: .init(unchecked: "\"def\""))
        ]
        static let varyEncoding = IETF.RFC.`9110`.Negotiation.Vary(fieldNames: ["Accept-Encoding"])

        @Test
        func `IETF.RFC.9110.Cache.Storage.Fields.headersToStore leaves out hop-by-hop fields`() {
            // CEILING: the kept fields are a new array, and IETF RFC 9110's Message.Headers.init builds its storage from it.
            Self.record("IETF.RFC.`9110`.Cache.Storage.Fields.headersToStore(from:connectionOptions:)", expected: 12) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Storage.Fields.headersToStore(from: Self.storedHeaders))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Storage.Fields.matchesVary compares the named fields`() {
            Self.record("IETF.RFC.`9110`.Cache.Storage.Fields.matchesVary(_:stored:current:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Storage.Fields.matchesVary(Self.varyEncoding, stored: Self.storedHeaders, current: Self.storedHeaders))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Storage.Fields.updateHeaders replaces a field`() {
            // CEILING: the updated headers are a new list.
            Self.record("IETF.RFC.`9110`.Cache.Storage.Fields.updateHeaders(stored:with:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Storage.Fields.updateHeaders(stored: Self.storedHeaders, with: Self.notModifiedHeaders))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Storage.Fields.shouldRecalculateAge finds Age`() {
            Self.record("IETF.RFC.`9110`.Cache.Storage.Fields.shouldRecalculateAge(in:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Storage.Fields.shouldRecalculateAge(in: Self.storedHeaders))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Storage.Fields.updateAge writes Age`() {
            // CEILING: the updated headers are a new list.
            Self.record("IETF.RFC.`9110`.Cache.Storage.Fields.updateAge(in:to:)", expected: 1) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Storage.Fields.updateAge(in: Self.storedHeaders, to: 42))
            }
        }

        @Test
        func `IETF.RFC.9110.Cache.Storage.Eligibility.isStorable takes a cacheable GET`() {
            Self.record("IETF.RFC.`9110`.Cache.Storage.Eligibility.isStorable(method:status:control:authorization:expires:cache:)", expected: 0) {
                Benchmark.consume(IETF.RFC.`9110`.Cache.Storage.Eligibility.isStorable(method: .get, status: 200, control: nil, expires: .present))
            }
        }
    }
#endif
