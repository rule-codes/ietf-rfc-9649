public import Microsoft_RIFF

extension IETF.RFC.`9649` {
    /// A WebP file: its header and every chunk of its RIFF form in order, the header's own chunk first.
    ///
    /// Image data is kept as bytes and not decoded.
    public struct File: Hashable, Sendable {
        public let header: Header
        public let chunks: [Microsoft.RIFF.Chunk]

        /// Reads a WebP form. Fails with `.form` when its type is not `WEBP`, with `.header` when it has no
        /// chunks or its first chunk is not one of the three headers, and with `.lossy`, `.lossless` or
        /// `.extended` when that header cannot be read.
        public init(_ form: Microsoft.RIFF.Form) throws(Error) {
            guard form.type == IETF.RFC.`9649`.form else { throw .form }
            guard let first = form.chunks.first, let kind = Chunk(first.identifier) else { throw .header }
            let data = first.data.map(\.bitPattern)
            switch kind {
            case .lossy: self.header = try Self.lossy(data)
            case .lossless: self.header = try Self.lossless(data)
            case .extended: self.header = try Self.extended(data)
            default: throw .header
            }
            self.chunks = form.chunks
        }

        /// Reads the bytes of a `.webp` file. Fails with `.riff` when they are no complete RIFF file,
        /// and otherwise as reading their form does.
        public init(_ bytes: [Byte]) throws(Error) {
            let form: Microsoft.RIFF.Form
            do {
                form = try Microsoft.RIFF.parse(bytes)
            } catch {
                throw .riff(error)
            }
            try self.init(form)
        }
    }
}

extension IETF.RFC.`9649`.File {
    /// The canvas width in pixels.
    public var width: Int { header.width }

    /// The canvas height in pixels.
    public var height: Int { header.height }

    /// The first chunk of this type, if there is one.
    public func chunk(_ kind: IETF.RFC.`9649`.Chunk) -> Microsoft.RIFF.Chunk? {
        chunks.first { $0.identifier == kind.identifier }
    }
}

extension IETF.RFC.`9649`.File {

    /// RFC 9649 §2.5 and RFC 6386 §9.1: a three-byte frame tag whose lowest bit is 0 for a key frame,
    /// the start code `9D 01 2A`, then the width and the height, each fourteen bits of a little-endian
    /// sixteen-bit field whose top two bits are a scale.
    private static func lossy(_ data: [UInt8]) throws(IETF.RFC.`9649`.Error) -> IETF.RFC.`9649`.Header {
        guard data.count >= 10, data[0] & 1 == 0, data[3] == 0x9D, data[4] == 0x01, data[5] == 0x2A else {
            throw .lossy
        }
        return .lossy(width: little(data, 6, 2) & 0x3FFF, height: little(data, 8, 2) & 0x3FFF)
    }

    /// RFC 9649 §3.2.1: the signature `2F`, then thirty-two little-endian bits: fourteen of the width minus one,
    /// fourteen of the height minus one, one that says alpha is used, and three of a version that is 0.
    private static func lossless(_ data: [UInt8]) throws(IETF.RFC.`9649`.Error) -> IETF.RFC.`9649`.Header {
        guard data.count >= 5, data[0] == 0x2F else { throw .lossless }
        let bits = little(data, 1, 4)
        guard bits >> 29 == 0 else { throw .lossless }
        return .lossless(
            width: bits & 0x3FFF + 1,
            height: (bits >> 14) & 0x3FFF + 1,
            alpha: (bits >> 28) & 1 == 1
        )
    }

    /// RFC 9649 §2.7: one byte of flags, three reserved bytes, then the canvas width minus one and the
    /// canvas height minus one, each twenty-four little-endian bits. Their product is at most 2³² − 1.
    private static func extended(_ data: [UInt8]) throws(IETF.RFC.`9649`.Error) -> IETF.RFC.`9649`.Header {
        guard data.count >= 10 else { throw .extended }
        let width = little(data, 4, 3) + 1
        let height = little(data, 7, 3) + 1
        guard width * height <= Int(UInt32.max) else { throw .extended }
        let features = IETF.RFC.`9649`.Features(rawValue: data[0])
            .intersection([.profile, .alpha, .exif, .xmp, .animation])
        return .extended(width: width, height: height, features: features)
    }

    private static func little(_ data: [UInt8], _ offset: Int, _ count: Int) -> Int {
        data[offset..<(offset + count)].reversed().reduce(0) { $0 << 8 | Int($1) }
    }
}
