extension IETF.RFC.`9649` {
    @frozen public struct Features: OptionSet, Hashable, Sendable {
        public let rawValue: UInt8

        public init(rawValue: UInt8) {
            self.rawValue = rawValue
        }
    }
}

extension IETF.RFC.`9649`.Features {

    public static let profile = Self(rawValue: 1 << 5)
    public static let alpha = Self(rawValue: 1 << 4)
    public static let exif = Self(rawValue: 1 << 3)
    public static let xmp = Self(rawValue: 1 << 2)
    public static let animation = Self(rawValue: 1 << 1)
}
