public import Microsoft_RIFF

extension IETF.RFC.`9649` {
    @frozen public struct File: Hashable, Sendable {
        public let header: Header
        public let chunks: [Microsoft.RIFF.Chunk]

        public init(_ form: Microsoft.RIFF.Form) throws(Error) {
            guard form.type == IETF.RFC.`9649`.form else { throw .form }
            guard let first = form.chunks.first, let kind = Chunk(first.identifier) else { throw .header }
            let data = first.data
            switch kind {
            case .lossy: self.header = try Self.lossy(data)
            case .lossless: self.header = try Self.lossless(data)
            case .extended: self.header = try Self.extended(data)
            default: throw .header
            }
            self.chunks = form.chunks
        }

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
    public var width: Int { header.width }

    public var height: Int { header.height }

    public func chunk(_ kind: IETF.RFC.`9649`.Chunk) -> Microsoft.RIFF.Chunk? {
        chunks.first { $0.identifier == kind.identifier }
    }
}

extension IETF.RFC.`9649`.File {

    private static func lossy(_ data: [Byte]) throws(IETF.RFC.`9649`.Error) -> IETF.RFC.`9649`.Header {
        guard data.count >= 10, data[0].bitPattern & 1 == 0, data[3].bitPattern == 0x9D, data[4].bitPattern == 0x01,
            data[5].bitPattern == 0x2A
        else {
            throw .lossy
        }
        return .lossy(width: little(data, 6, 2) & 0x3FFF, height: little(data, 8, 2) & 0x3FFF)
    }

    private static func lossless(_ data: [Byte]) throws(IETF.RFC.`9649`.Error) -> IETF.RFC.`9649`.Header {
        guard data.count >= 5, data[0].bitPattern == 0x2F else { throw .lossless }
        let bits = little(data, 1, 4)
        guard bits >> 29 == 0 else { throw .lossless }
        return .lossless(
            width: bits & 0x3FFF + 1,
            height: (bits >> 14) & 0x3FFF + 1,
            alpha: (bits >> 28) & 1 == 1
        )
    }

    private static func extended(_ data: [Byte]) throws(IETF.RFC.`9649`.Error) -> IETF.RFC.`9649`.Header {
        guard data.count >= 10 else { throw .extended }
        let width = little(data, 4, 3) + 1
        let height = little(data, 7, 3) + 1
        guard width * height <= Int(UInt32.max) else { throw .extended }
        let features = IETF.RFC.`9649`.Features(rawValue: data[0].bitPattern)
            .intersection([.profile, .alpha, .exif, .xmp, .animation])
        return .extended(width: width, height: height, features: features)
    }

    private static func little(_ data: [Byte], _ offset: Int, _ count: Int) -> Int {
        data[offset..<(offset + count)].reversed().reduce(0) { $0 << 8 | Int($1.bitPattern) }
    }
}
