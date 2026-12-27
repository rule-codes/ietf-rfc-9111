#if Coder
    import Byte
    import Cursor

    enum Scanning {
    }

    extension Scanning {

        static func line<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> [Byte] {
            input.take(while: { $0.bitPattern != 0x0D && $0.bitPattern != 0x0A })
        }

        static func text(_ bytes: [Byte]) -> String {
            String(decoding: bytes, as: UTF8.self)
        }

        static func bytes(_ text: String) -> [Byte] {
            text.utf8.map(Byte.init(bitPattern:))
        }
    }
#endif
