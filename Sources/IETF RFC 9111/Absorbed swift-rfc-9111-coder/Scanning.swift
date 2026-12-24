#if Coder
    import Byte
    import Cursor
    import IETF_RFC_5322

    enum Scanning {
    }

    extension Scanning {

        static func line<Input: Cursor.`Protocol`<Byte, Never>>(_ input: inout Input) -> [Byte] {
            IETF.RFC.`5322`.Scan.run(&input) { $0.bitPattern != 0x0D && $0.bitPattern != 0x0A }
        }

        static func text(_ bytes: [Byte]) -> String {
            String(decoding: bytes, as: UTF8.self)
        }

        static func bytes(_ text: String) -> [Byte] {
            text.utf8.map(Byte.init(bitPattern:))
        }

        static func trimmed(_ text: String) -> String {
            var slice = Substring(text)
            while let first = slice.first, first == " " || first == "\t" {
                slice = slice.dropFirst()
            }
            while let last = slice.last, last == " " || last == "\t" {
                slice = slice.dropLast()
            }
            return String(slice)
        }
    }
#endif
