#if Coder
    public import RFC_9110

    extension IETF.RFC.`9110`.Cache.Expires {

        public enum Error: Swift::Error, Equatable {

            case empty

            case invalidDate(String)
        }
    }
#endif
