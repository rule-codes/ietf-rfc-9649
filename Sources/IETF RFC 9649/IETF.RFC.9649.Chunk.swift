public import Microsoft_RIFF

extension IETF.RFC.`9649` {
    /// The chunk types RFC 9649 names, each by its four-byte identifier.
    public enum Chunk: Hashable, Sendable, CaseIterable {
        /// `VP8 `: a lossy bitstream.
        case lossy
        /// `VP8L`: a lossless bitstream.
        case lossless
        /// `VP8X`: the header of the extended format.
        case extended
        /// `ALPH`: the alpha of a lossy bitstream.
        case alpha
        /// `ANIM`: the background color and loop count of an animation.
        case animation
        /// `ANMF`: one frame of an animation.
        case frame
        /// `ICCP`: an ICC color profile.
        case profile
        /// `EXIF`: Exif metadata.
        case exif
        /// `XMP `: XMP metadata.
        case xmp
    }
}

extension IETF.RFC.`9649`.Chunk {
    /// The chunk type this identifier names; `nil` for one RFC 9649 does not name.
    public init?(_ identifier: Microsoft.RIFF.Identifier) {
        guard let chunk = Self.allCases.first(where: { $0.identifier == identifier }) else { return nil }
        self = chunk
    }

    /// The four bytes that name this chunk type.
    public var identifier: Microsoft.RIFF.Identifier {
        switch self {
        case .lossy: Self.identifier(0x56, 0x50, 0x38, 0x20)
        case .lossless: Self.identifier(0x56, 0x50, 0x38, 0x4C)
        case .extended: Self.identifier(0x56, 0x50, 0x38, 0x58)
        case .alpha: Self.identifier(0x41, 0x4C, 0x50, 0x48)
        case .animation: Self.identifier(0x41, 0x4E, 0x49, 0x4D)
        case .frame: Self.identifier(0x41, 0x4E, 0x4D, 0x46)
        case .profile: Self.identifier(0x49, 0x43, 0x43, 0x50)
        case .exif: Self.identifier(0x45, 0x58, 0x49, 0x46)
        case .xmp: Self.identifier(0x58, 0x4D, 0x50, 0x20)
        }
    }

    private static func identifier(
        _ first: UInt8,
        _ second: UInt8,
        _ third: UInt8,
        _ fourth: UInt8
    ) -> Microsoft.RIFF.Identifier {
        Microsoft.RIFF.Identifier(
            Byte(bitPattern: first),
            Byte(bitPattern: second),
            Byte(bitPattern: third),
            Byte(bitPattern: fourth)
        )
    }
}
