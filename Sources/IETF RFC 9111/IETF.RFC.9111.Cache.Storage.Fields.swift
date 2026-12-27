import Cardinal
public import IETF_RFC_9110

extension IETF.RFC.`9111`.Cache.Storage {

    public enum Fields {}
}

extension IETF.RFC.`9111`.Cache.Storage.Fields {

    public static let hopByHop: [IETF.RFC.`9110`.Field.Name] =
        [
            .connection,
            .keepAlive,
            .proxyAuthenticate,
            .proxyAuthorization,
            .te,
            .trailer,
            .transferEncoding,
            .upgrade,
        ]

    public static func headersToStore(
        from headers: IETF.RFC.`9110`.Message.Headers,
        connectionOptions: [IETF.RFC.`9110`.Field.Name] = []
    ) -> IETF.RFC.`9110`.Message.Headers {

        IETF.RFC.`9110`.Message.Headers(
            headers.filter { field in
                !Self.hopByHop.contains(field.name)
                    && !connectionOptions.contains(field.name)
            }
        )
    }

    public static func matchesVary(
        _ vary: IETF.RFC.`9110`.Negotiation.Vary?,
        stored: IETF.RFC.`9110`.Message.Headers,
        current: IETF.RFC.`9110`.Message.Headers
    ) -> Bool {

        guard let vary else {
            return true
        }

        if vary.variesOnAllAspects {
            return false
        }

        for fieldName in vary.fieldNames {
            let name: IETF.RFC.`9110`.Field.Name
            do throws(IETF.RFC.`9110`.Field.Name.Error) {
                name = try IETF.RFC.`9110`.Field.Name(fieldName)
            } catch {
                return false
            }

            if !haveEqualValues(of: name, stored, current) {
                return false
            }
        }

        return true
    }

    private static func haveEqualValues(
        of name: IETF.RFC.`9110`.Field.Name,
        _ stored: IETF.RFC.`9110`.Message.Headers,
        _ current: IETF.RFC.`9110`.Message.Headers
    ) -> Bool {
        var remaining = current.makeIterator()

        for field in stored where field.name == name {
            guard next(name, in: &remaining)?.value == field.value else { return false }
        }

        return next(name, in: &remaining) == nil
    }

    private static func next(
        _ name: IETF.RFC.`9110`.Field.Name,
        in fields: inout IETF.RFC.`9110`.Message.Headers.Iterator
    ) -> IETF.RFC.`9110`.Field? {
        while let field = fields.next() {
            if field.name == name { return field }
        }
        return nil
    }

    public static func updateHeaders(
        stored: IETF.RFC.`9110`.Message.Headers,
        with notModified: IETF.RFC.`9110`.Message.Headers
    ) -> IETF.RFC.`9110`.Message.Headers {
        var result = stored

        for field in notModified {
            result.remove(field.name)
            result.append(field)
        }

        return result
    }

    public static func shouldRecalculateAge(
        in headers: IETF.RFC.`9110`.Message.Headers
    ) -> Bool {
        headers.contains { $0.name == .age }
    }

    public static func updateAge(
        in headers: IETF.RFC.`9110`.Message.Headers,
        to age: IETF.RFC.`9111`.Cache.Age
    ) -> IETF.RFC.`9110`.Message.Headers {
        var result = headers

        result.remove(.age)
        result.append(
            IETF.RFC.`9110`.Field(name: .age, value: .init(unchecked: age.seconds.description))
        )

        return result
    }
}
