public import IETF_RFC
public import Microsoft_RIFF

extension IETF.RFC {
    /// RFC 9649: the WebP image format, a RIFF form of type `WEBP`.
    public enum `9649` {}
}

extension IETF.RFC.`9649` {
    /// The form type of a WebP file: `WEBP`.
    public static let form = Microsoft.RIFF.Identifier(
        Byte(bitPattern: 0x57),
        Byte(bitPattern: 0x45),
        Byte(bitPattern: 0x42),
        Byte(bitPattern: 0x50)
    )
}
