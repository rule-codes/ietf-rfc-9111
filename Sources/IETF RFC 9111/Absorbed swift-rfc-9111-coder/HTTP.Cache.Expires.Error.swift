#if Coder
    public import IETF_RFC_9110

    extension IETF.RFC.`9111`.Cache.Expires {

        @frozen public enum Error: Swift::Error, Equatable {

            case empty

            case invalidDate(String)
        }
    }

    extension IETF.RFC.`9111`.Cache.Expires.Error: Swift.Hashable {}
#endif
