extension IETF.RFC.`9649` {
    /// The flags of a `VP8X` header: what the extended file says it holds.
    public struct Features: OptionSet, Hashable, Sendable {
        public let rawValue: UInt8

        public init(rawValue: UInt8) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9649`.Features {

    /// An `ICCP` chunk.
    public static let profile = Self(rawValue: 1 << 5)
    /// Alpha, in an `ALPH` chunk, a `VP8L` bitstream or an animation frame.
    public static let alpha = Self(rawValue: 1 << 4)
    /// An `EXIF` chunk.
    public static let exif = Self(rawValue: 1 << 3)
    /// An `XMP ` chunk.
    public static let xmp = Self(rawValue: 1 << 2)
    /// An animation: an `ANIM` chunk and `ANMF` frames.
    public static let animation = Self(rawValue: 1 << 1)
}
