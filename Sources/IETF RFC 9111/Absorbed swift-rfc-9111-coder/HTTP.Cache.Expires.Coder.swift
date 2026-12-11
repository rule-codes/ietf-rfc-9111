#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    import IETF_RFC_5322
    public import IETF_RFC_9110
    import Serializer

    extension IETF.RFC.`9110`.Cache.Expires {

        @frozen
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {

            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Cache.Expires.Coder {

        public typealias Output = IETF.RFC.`9110`.Cache.Expires

        public typealias Failure = IETF.RFC.`9110`.Cache.Expires.Error

        public borrowing func parse(
            _ input: inout Input
        ) throws(Failure) -> IETF.RFC.`9110`.Cache.Expires {
            let text = Scanning.trimmed(Scanning.text(Scanning.line(&input)))

            guard !text.isEmpty else {
                throw .empty
            }

            guard let date = IETF.RFC.`5322`.DateTime(IETF.RFC.`9110`.Field.Value(unchecked: text)) else {
                throw .invalidDate(text)
            }

            return IETF.RFC.`9110`.Cache.Expires(date: date)
        }

        public borrowing func serialize(
            _ output: IETF.RFC.`9110`.Cache.Expires,
            into buffer: inout Buffer
        ) throws(Failure) {
            buffer.append(
                contentsOf: Scanning.bytes(
                    IETF.RFC.`9110`.Field(dateTime: output.date).value.description
                )
            )
        }
    }
#endif
