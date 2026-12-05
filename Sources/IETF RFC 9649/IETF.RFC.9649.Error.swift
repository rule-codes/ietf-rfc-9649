public import Microsoft_RIFF

extension IETF.RFC.`9649` {
    public enum Error: Swift.Error, Hashable, Sendable {
        /// The bytes are no RIFF file, or they end before a header or a chunk they announce does.
        case riff(Microsoft.RIFF.Error)
        /// The RIFF form's type is not `WEBP`.
        case form
        /// The form has no chunks, or its first chunk is not `VP8 `, `VP8L` or `VP8X`.
        case header
        /// The `VP8 ` chunk is shorter than a key frame's header, is not a key frame, or lacks the start code.
        case lossy
        /// The `VP8L` chunk is shorter than its header, lacks the signature byte `0x2F`, or has a version other than 0.
        case lossless
        /// The `VP8X` chunk is shorter than ten bytes, or its canvas has more than 2³² − 1 pixels.
        case extended
    }
}
