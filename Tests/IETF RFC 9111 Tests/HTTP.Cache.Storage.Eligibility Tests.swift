import IETF_RFC_9110
import IETF_RFC_9111
import Testing

@Suite
struct `RFC9111.Cache.Storage.Eligibility Tests` {

    @Test
    func `A cacheable status with max-age is storable`() {
        var control = RFC9111.Cache.Control()
        control.maxAge = 3600

        #expect(
            RFC9111.Cache.Storage.Eligibility.isStorable(
                method: .get,
                status: 200,
                control: control
            ) == .eligible
        )
    }

    @Test
    func `An unknown method is not storable`() {
        let result = RFC9111.Cache.Storage.Eligibility.isStorable(
            method: .put,
            status: 200,
            control: nil
        )

        #expect(result == .ineligible(reason: .methodNotUnderstood(.put)))
        #expect(!result.isEligible)
    }

    @Test
    func `no-store refuses storage`() {
        var control = RFC9111.Cache.Control()
        control.noStore = true

        #expect(
            RFC9111.Cache.Storage.Eligibility.isStorable(
                method: .get,
                status: 200,
                control: control
            ) == .ineligible(reason: .noStoreDirective)
        )
    }

    @Test
    func `A private response is refused by a shared cache`() {
        var control = RFC9111.Cache.Control()
        control.private = .some(nil)

        #expect(
            RFC9111.Cache.Storage.Eligibility.isStorable(
                method: .get,
                status: 200,
                control: control,
                cache: .shared
            ) == .ineligible(reason: .privateDirectiveInSharedCache)
        )

        #expect(
            RFC9111.Cache.Storage.Eligibility.isStorable(
                method: .get,
                status: 200,
                control: control,
                cache: .private
            ) == .eligible
        )
    }

    @Test
    func `An authorized request needs explicit sharing permission`() {
        #expect(
            RFC9111.Cache.Storage.Eligibility.isStorable(
                method: .get,
                status: 200,
                control: nil,
                authorization: .present,
                cache: .shared
            ) == .ineligible(reason: .authorizedRequestWithoutSharingPermission)
        )
    }

    @Test
    func `A status without a cacheability indicator is refused`() {
        #expect(
            RFC9111.Cache.Storage.Eligibility.isStorable(
                method: .get,
                status: 418,
                control: nil
            ) == .ineligible(reason: .noCacheabilityIndicator)
        )
    }

    @Test
    func `An Expires field is a cacheability indicator`() {
        #expect(
            RFC9111.Cache.Storage.Eligibility.isStorable(
                method: .get,
                status: 418,
                control: nil,
                expires: .present
            ) == .eligible
        )
    }

    @Test
    func `must-revalidate and s-maxage permit sharing an authorized response`() {
        var revalidated = RFC9111.Cache.Control()
        revalidated.mustRevalidate = true
        var shared = RFC9111.Cache.Control()
        shared.sMaxage = 60

        for control in [revalidated, shared] {
            #expect(
                RFC9111.Cache.Storage.Eligibility.isStorable(
                    method: .get,
                    status: 200,
                    control: control,
                    authorization: .present
                ) == .eligible
            )
        }
    }

    @Test
    func `s-maxage alone makes a status storable that is not heuristically cacheable`() {
        var control = RFC9111.Cache.Control()
        control.sMaxage = 60

        #expect(
            RFC9111.Cache.Storage.Eligibility.isStorable(method: .get, status: 418, control: control)
                == .eligible
        )
    }
}
