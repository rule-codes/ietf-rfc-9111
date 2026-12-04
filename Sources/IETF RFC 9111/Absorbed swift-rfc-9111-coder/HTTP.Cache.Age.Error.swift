#if Coder
    public import RFC_9110

    extension IETF.RFC.`9110`.Cache.Age {

        public enum Error: Swift::Error, Equatable {

            case empty

            case overflow(String)
        }
    }
#endif
