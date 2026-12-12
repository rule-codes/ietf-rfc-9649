public import Microsoft_RIFF

extension IETF.RFC.`9649` {
    @frozen public enum Chunk: Hashable, Sendable, CaseIterable {
        case lossy
        case lossless
        case extended
        case alpha
        case animation
        case frame
        case profile
        case exif
        case xmp
    }
}

extension IETF.RFC.`9649`.Chunk {
    public init?(_ identifier: Microsoft.RIFF.Identifier) {
        let chunks: Swift.InlineArray<9, Self> = [
            .lossy, .lossless, .extended, .alpha, .animation, .frame, .profile, .exif, .xmp,
        ]
        for index in chunks.indices where chunks[index].identifier == identifier {
            self = chunks[index]
            return
        }
        return nil
    }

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
