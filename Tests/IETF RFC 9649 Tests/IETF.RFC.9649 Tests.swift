import IETF_RFC_9649
import Testing

enum `IETF.RFC.9649 Tests` {}

extension `IETF.RFC.9649 Tests` {
    fileprivate static func little(_ value: Int, _ count: Int) -> [UInt8] {
        (0..<count).map { UInt8(truncatingIfNeeded: value >> ($0 * 8)) }
    }

    /// The bytes of a RIFF file of this form type and these chunks, each padded to an even length, built by hand.
    fileprivate static func file(_ chunks: [(String, [UInt8])], type: String = "WEBP") -> [Byte] {
        var body = Array(type.utf8)
        for (identifier, data) in chunks {
            body += Array(identifier.utf8) + little(data.count, 4) + data
            if data.count % 2 == 1 { body.append(0) }
        }
        return (Array("RIFF".utf8) + little(body.count, 4) + body).map(Byte.init(bitPattern:))
    }

    /// A lossy key frame of 300 by 200, its width carrying a scale of 1 in its top bits.
    fileprivate static let lossy: [UInt8] = [0x10, 0x02, 0x00, 0x9D, 0x01, 0x2A, 0x2C, 0x41, 0xC8, 0x00]

    /// A lossless header of 400 by 300 that says it uses alpha.
    fileprivate static let lossless: [UInt8] = [0x2F] + little(399 | 299 << 14 | 1 << 28, 4)

    /// An extended header of 1024 by 768 with alpha and Exif.
    fileprivate static let extended: [UInt8] = [0x18, 0, 0, 0] + little(1023, 3) + little(767, 3)
}

extension `IETF.RFC.9649 Tests` {
    @Suite
    struct Formats {
        @Test
        func `A simple lossy file gives its key frame's size without the scale`() throws {
            let file = try IETF.RFC.`9649`.File(`IETF.RFC.9649 Tests`.file([("VP8 ", `IETF.RFC.9649 Tests`.lossy)]))
            #expect(file.header == .lossy(width: 300, height: 200))
            #expect(file.width == 300)
            #expect(file.height == 200)
            #expect(file.chunks.count == 1)
        }

        @Test
        func `A lossless file gives its size and its alpha hint`() throws {
            let file = try IETF.RFC.`9649`.File(
                `IETF.RFC.9649 Tests`.file([("VP8L", `IETF.RFC.9649 Tests`.lossless)])
            )
            #expect(file.header == .lossless(width: 400, height: 300, alpha: true))
            #expect(file.width == 400)
            #expect(file.height == 300)
        }

        @Test
        func `A lossless file of the largest size`() throws {
            let header: [UInt8] = [0x2F] + `IETF.RFC.9649 Tests`.little(0x3FFF | 0x3FFF << 14, 4)
            let file = try IETF.RFC.`9649`.File(`IETF.RFC.9649 Tests`.file([("VP8L", header)]))
            #expect(file.header == .lossless(width: 16384, height: 16384, alpha: false))
        }

        @Test
        func `An extended file gives its canvas, its features and every chunk in order`() throws {
            let exif: [UInt8] = [1, 2, 3]
            let file = try IETF.RFC.`9649`.File(
                `IETF.RFC.9649 Tests`.file([
                    ("VP8X", `IETF.RFC.9649 Tests`.extended),
                    ("VP8L", `IETF.RFC.9649 Tests`.lossless),
                    ("EXIF", exif),
                ])
            )
            #expect(file.header == .extended(width: 1024, height: 768, features: [.alpha, .exif]))
            #expect(file.width == 1024)
            #expect(file.height == 768)
            let kinds: [IETF.RFC.`9649`.Chunk] = [.extended, .lossless, .exif]
            #expect(file.chunks.map(\.identifier) == kinds.map(\.identifier))
            #expect(file.chunk(.exif)?.data == exif.map(Byte.init(bitPattern:)))
            #expect(file.chunk(.xmp) == nil)
        }

        @Test
        func `An extended file's reserved flag bits are dropped`() throws {
            var header = `IETF.RFC.9649 Tests`.extended
            header[0] = 0xFF
            let file = try IETF.RFC.`9649`.File(`IETF.RFC.9649 Tests`.file([("VP8X", header)]))
            let all: IETF.RFC.`9649`.Features = [.profile, .alpha, .exif, .xmp, .animation]
            #expect(file.header == .extended(width: 1024, height: 768, features: all))
        }

        @Test
        func `A file can be read from its RIFF form`() throws {
            let bytes = `IETF.RFC.9649 Tests`.file([("VP8 ", `IETF.RFC.9649 Tests`.lossy)])
            #expect(try IETF.RFC.`9649`.File(Microsoft.RIFF.parse(bytes)) == IETF.RFC.`9649`.File(bytes))
        }
    }
}

extension `IETF.RFC.9649 Tests` {
    @Suite
    struct Chunks {
        @Test
        func `Each chunk type is named by its four bytes`() throws {
            let names = IETF.RFC.`9649`.Chunk.allCases.map(\.identifier.description)
            #expect(names == ["VP8 ", "VP8L", "VP8X", "ALPH", "ANIM", "ANMF", "ICCP", "EXIF", "XMP "])
            for chunk in IETF.RFC.`9649`.Chunk.allCases {
                #expect(IETF.RFC.`9649`.Chunk(chunk.identifier) == chunk)
            }
            #expect(IETF.RFC.`9649`.Chunk(.data) == nil)
            #expect(IETF.RFC.`9649`.form.description == "WEBP")
        }
    }
}

extension `IETF.RFC.9649 Tests` {
    @Suite
    struct Errors {
        typealias Error = IETF.RFC.`9649`.Error

        @Test
        func `A RIFF file of another form is refused`() throws {
            #expect(throws: Error.form) {
                try IETF.RFC.`9649`.File(
                    `IETF.RFC.9649 Tests`.file([("VP8 ", `IETF.RFC.9649 Tests`.lossy)], type: "WAVE")
                )
            }
        }

        @Test
        func `A chunk that ends before its announced size is refused`() throws {
            var bytes = `IETF.RFC.9649 Tests`.file([("VP8 ", `IETF.RFC.9649 Tests`.lossy)])
            bytes[16] = Byte(bitPattern: 20)
            #expect(throws: Error.riff(.truncated)) { try IETF.RFC.`9649`.File(bytes) }
            #expect(throws: Error.riff(.truncated)) { try IETF.RFC.`9649`.File(Array(bytes.prefix(8))) }
        }

        @Test
        func `Bytes that are no RIFF file are refused`() throws {
            let bytes = Array("GIF89a\0\0\0\0\0\0".utf8).map(Byte.init(bitPattern:))
            #expect(throws: Error.riff(.signature)) { try IETF.RFC.`9649`.File(bytes) }
        }

        @Test
        func `A form without a header chunk first is refused`() throws {
            #expect(throws: Error.header) { try IETF.RFC.`9649`.File(`IETF.RFC.9649 Tests`.file([])) }
            #expect(throws: Error.header) {
                try IETF.RFC.`9649`.File(
                    `IETF.RFC.9649 Tests`.file([("EXIF", []), ("VP8 ", `IETF.RFC.9649 Tests`.lossy)])
                )
            }
        }

        @Test
        func `A lossy chunk that is short, not a key frame or without the start code is refused`() throws {
            var interframe = `IETF.RFC.9649 Tests`.lossy
            interframe[0] |= 1
            var code = `IETF.RFC.9649 Tests`.lossy
            code[5] = 0
            for data in [Array(`IETF.RFC.9649 Tests`.lossy.prefix(9)), interframe, code] {
                #expect(throws: Error.lossy) { try IETF.RFC.`9649`.File(`IETF.RFC.9649 Tests`.file([("VP8 ", data)])) }
            }
        }

        @Test
        func `A lossless chunk that is short, unsigned or of another version is refused`() throws {
            var signature = `IETF.RFC.9649 Tests`.lossless
            signature[0] = 0x2E
            var version = `IETF.RFC.9649 Tests`.lossless
            version[4] |= 0x20
            for data in [Array(`IETF.RFC.9649 Tests`.lossless.prefix(4)), signature, version] {
                #expect(throws: Error.lossless) {
                    try IETF.RFC.`9649`.File(`IETF.RFC.9649 Tests`.file([("VP8L", data)]))
                }
            }
        }

        @Test
        func `An extended header that is short or has too many pixels is refused`() throws {
            let large: [UInt8] =
                [0, 0, 0, 0] + `IETF.RFC.9649 Tests`.little(65535, 3) + `IETF.RFC.9649 Tests`.little(65536, 3)
            for data in [Array(`IETF.RFC.9649 Tests`.extended.prefix(9)), large] {
                #expect(throws: Error.extended) {
                    try IETF.RFC.`9649`.File(`IETF.RFC.9649 Tests`.file([("VP8X", data)]))
                }
            }
            let largest: [UInt8] =
                [0, 0, 0, 0] + `IETF.RFC.9649 Tests`.little(65535, 3) + `IETF.RFC.9649 Tests`.little(65534, 3)
            let file = try IETF.RFC.`9649`.File(`IETF.RFC.9649 Tests`.file([("VP8X", largest)]))
            #expect(file.header == .extended(width: 65536, height: 65535, features: []))
        }
    }
}
