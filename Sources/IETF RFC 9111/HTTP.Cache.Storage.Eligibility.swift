public import IETF_RFC_9110

extension IETF.RFC.`9110`.Cache.Storage {

    @frozen public enum Eligibility {}
}

extension IETF.RFC.`9110`.Cache.Storage.Eligibility {

    public static func isStorable(
        method: IETF.RFC.`9110`.Method,
        status: IETF.RFC.`9110`.Status,
        control: IETF.RFC.`9110`.Cache.Control?,
        authorization: Presence = .absent,
        expires: Presence = .absent,
        cache: IETF.RFC.`9110`.Cache.Kind = .shared
    ) -> Result {

        guard Self.isUnderstood(method) else {
            return .ineligible(reason: .methodNotUnderstood(method))
        }

        guard status.isFinal else {
            return .ineligible(reason: .statusNotFinal(status))
        }

        if let control {
            if control.noStore {
                return .ineligible(reason: .noStoreDirective)
            }

            if cache == .shared && control.private != nil {
                return .ineligible(reason: .privateDirectiveInSharedCache)
            }
        }

        if cache == .shared && authorization == .present {
            guard Self.permitsSharing(control) else {
                return .ineligible(reason: .authorizedRequestWithoutSharingPermission)
            }
        }

        guard Self.isCacheable(control: control, expires: expires, status: status) else {
            return .ineligible(reason: .noCacheabilityIndicator)
        }

        return .eligible
    }

    private static func isUnderstood(_ method: IETF.RFC.`9110`.Method) -> Bool {
        switch method {
        case .get, .head, .post:
            return true

        default:
            return false
        }
    }

    private static func permitsSharing(_ control: IETF.RFC.`9110`.Cache.Control?) -> Bool {
        guard let control else {
            return false
        }

        return control.isPublic || control.mustRevalidate || control.sMaxage != nil
    }

    private static func isCacheable(
        control: IETF.RFC.`9110`.Cache.Control?,
        expires: Presence,
        status: IETF.RFC.`9110`.Status
    ) -> Bool {

        if let control {
            if control.isPublic || control.private != nil
                || control.maxAge != nil || control.sMaxage != nil
            {
                return true
            }
        }

        if expires == .present {
            return true
        }

        return Self.isHeuristicallyCacheable(status)
    }

    private static func isHeuristicallyCacheable(_ status: IETF.RFC.`9110`.Status) -> Bool {
        switch status.code {
        case 200, 203, 204, 206, 300, 301, 308, 404, 405, 410, 414, 501:
            return true

        default:
            return false
        }
    }
}

extension IETF.RFC.`9110`.Cache.Storage.Eligibility {

    @available(
        *,
        deprecated,
        message:
            "rewrite: IETF.RFC.`9110`.Cache.Storage.Eligibility.isStorable(method: $0, status: $1, control: $2, authorization: $3 ? .present : .absent, expires: $4 ? .present : .absent, cache: $5)"
    )
    public static func isStorable(
        method: IETF.RFC.`9110`.Method,
        status: IETF.RFC.`9110`.Status,
        control: IETF.RFC.`9110`.Cache.Control?,
        isAuthorized: Bool,
        hasExpires: Bool,
        cache: IETF.RFC.`9110`.Cache.Kind
    ) -> Result {
        Self.isStorable(
            method: method,
            status: status,
            control: control,
            authorization: isAuthorized ? .present : .absent,
            expires: hasExpires ? .present : .absent,
            cache: cache
        )
    }
}
