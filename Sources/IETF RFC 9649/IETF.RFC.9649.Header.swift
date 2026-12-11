extension IETF.RFC.`9649` {
    @frozen public enum Header: Hashable, Sendable {
        case lossy(width: Int, height: Int)
        case lossless(width: Int, height: Int, alpha: Bool)
        case extended(width: Int, height: Int, features: Features)
    }
}

extension IETF.RFC.`9649`.Header {
    public var width: Int {
        switch self {
        case .lossy(let width, _), .lossless(let width, _, _), .extended(let width, _, _): width
        }
    }

    public var height: Int {
        switch self {
        case .lossy(_, let height), .lossless(_, let height, _), .extended(_, let height, _): height
        }
    }
}
