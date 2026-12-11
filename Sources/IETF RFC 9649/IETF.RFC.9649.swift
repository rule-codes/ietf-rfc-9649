public import IETF_RFC
public import Microsoft_RIFF

extension IETF.RFC {
    @frozen public enum `9649` {}
}

extension IETF.RFC.`9649` {
    public static let form = Microsoft.RIFF.Identifier(
        Byte(bitPattern: 0x57),
        Byte(bitPattern: 0x45),
        Byte(bitPattern: 0x42),
        Byte(bitPattern: 0x50)
    )
}
