#if Coder
    public import Byte
    import Cardinal
    public import Coder
    public import Cursor
    import Parser
    public import IETF_RFC_9110
    import Serializer

    extension IETF.RFC.`9110`.Cache.Age {

        @frozen
        public struct Coder<
            Input: Cursor.`Protocol`<Byte, Never>,
            Buffer: RangeReplaceableCollection<Byte>
        >: Coding {

            public init() {}
        }

        public static var coder: Coder<ArraySlice<Byte>, [Byte]> { .init() }
    }

    extension IETF.RFC.`9110`.Cache.Age.Coder {

        public typealias Output = IETF.RFC.`9110`.Cache.Age

        public typealias Failure = IETF.RFC.`9110`.Cache.Age.Error

        @inlinable
        public borrowing func parse(_ input: inout Input) throws(Failure) -> IETF.RFC.`9110`.Cache.Age {
            var seconds: UInt = 0
            var digits = 0
            var overflow = false
            while true {
                let mark = input.checkpoint
                guard let byte = input.next(), (0x30...0x39).contains(byte.bitPattern) else {
                    input.seek(to: mark)
                    break
                }
                digits += 1
                let (shifted, shiftOverflow) = seconds.multipliedReportingOverflow(by: 10)
                let (sum, sumOverflow) = shifted.addingReportingOverflow(UInt(byte.bitPattern - 0x30))
                overflow = overflow || shiftOverflow || sumOverflow
                seconds = sum
            }

            guard digits > 0 else {
                throw .empty
            }

            return IETF.RFC.`9110`.Cache.Age(seconds: Cardinal(overflow ? 2_147_483_648 : seconds))
        }

        @inlinable
        public borrowing func serialize(
            _ output: IETF.RFC.`9110`.Cache.Age,
            into buffer: inout Buffer
        ) throws(Failure) {
            let seconds = UInt(output.seconds)
            var divisor: UInt = 1
            while seconds / divisor >= 10 { divisor *= 10 }
            while divisor > 0 {
                buffer.append(Byte(bitPattern: UInt8(truncatingIfNeeded: seconds / divisor % 10) + 0x30))
                divisor /= 10
            }
        }
    }
#endif
