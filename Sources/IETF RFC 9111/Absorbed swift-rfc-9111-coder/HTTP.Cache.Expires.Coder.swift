#if Coder
    public import Byte
    public import Coder
    public import Cursor
    import Parser
    public import IETF_RFC_5322
    import IETF_RFC_9110
    import Serializer
    import Standard_Library_Extensions

    extension IETF.RFC.`9111`.Cache.Expires {

        @frozen
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {

            public let now: IETF.RFC.`5322`.DateTime

            public init(now: IETF.RFC.`5322`.DateTime) {
                self.now = now
            }
        }

        public static func coder(now: IETF.RFC.`5322`.DateTime) -> Coder<ArraySlice<Byte>, [Byte]> { .init(now: now) }
    }

    extension IETF.RFC.`9111`.Cache.Expires.Coder {

        public typealias Output = IETF.RFC.`9111`.Cache.Expires

        public typealias Failure = IETF.RFC.`9111`.Cache.Expires.Error

        public borrowing func parse(
            _ input: inout Input
        ) throws(Failure) -> IETF.RFC.`9111`.Cache.Expires {
            let text = String(Scanning.text(Scanning.line(&input)).trimming([" ", "\t"]))

            guard !text.isEmpty else {
                throw .empty
            }

            guard let date = IETF.RFC.`9110`.Field.Value(unchecked: text).dateTime(now: now) else {
                throw .invalidDate(text)
            }

            return IETF.RFC.`9111`.Cache.Expires(date: date)
        }

        public borrowing func serialize(
            _ output: IETF.RFC.`9111`.Cache.Expires,
            into buffer: inout Buffer
        ) throws(Failure) {
            buffer.append(
                contentsOf: Scanning.bytes(
                    IETF.RFC.`9110`.Field.Value(dateTime: output.date).text
                )
            )
        }
    }
#endif
