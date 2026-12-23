#if Coder
    public import IETF_RFC_9110

    extension IETF.RFC.`9111`.Cache.Age {

        @frozen public enum Error: Swift::Error, Equatable {

            case empty

            case overflow(String)
        }
    }

    extension IETF.RFC.`9111`.Cache.Age.Error: Swift.Hashable {}
#endif
