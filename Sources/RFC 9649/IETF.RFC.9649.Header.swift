extension IETF.RFC.`9649` {
    /// The first chunk of a WebP file, which says which of the three formats it is and the size of its canvas.
    public enum Header: Hashable, Sendable {
        /// The simple lossy format: a `VP8 ` key frame, at most 16383 by 16383.
        case lossy(width: Int, height: Int)
        /// The lossless format: a `VP8L` bitstream, at most 16384 by 16384, and whether it says it uses alpha.
        case lossless(width: Int, height: Int, alpha: Bool)
        /// The extended format: a `VP8X` header, at most 16777216 by 16777216, and the features it announces.
        case extended(width: Int, height: Int, features: Features)
    }
}

extension IETF.RFC.`9649`.Header {
    /// The canvas width in pixels.
    public var width: Int {
        switch self {
        case .lossy(let width, _), .lossless(let width, _, _), .extended(let width, _, _): width
        }
    }

    /// The canvas height in pixels.
    public var height: Int {
        switch self {
        case .lossy(_, let height), .lossless(_, let height, _), .extended(_, let height, _): height
        }
    }
}
