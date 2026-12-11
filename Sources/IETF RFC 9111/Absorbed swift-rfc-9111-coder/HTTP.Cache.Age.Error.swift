#if Coder
    public import IETF_RFC_9110

    extension IETF.RFC.`9110`.Cache.Age {

        @frozen public enum Error: Swift::Error, Equatable {

            case empty

            case overflow(String)
        }
    }
#endif
