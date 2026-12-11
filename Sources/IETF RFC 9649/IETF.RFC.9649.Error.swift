public import Microsoft_RIFF

extension IETF.RFC.`9649` {
    @frozen public enum Error: Swift.Error, Hashable, Sendable {
        case riff(Microsoft.RIFF.Error)
        case form
        case header
        case lossy
        case lossless
        case extended
    }
}
