import enum NIOHTTP1.HTTPMethod

/// A `CDNEndpoint` with an image format.
/// https://docs.discord.com/developers/reference#image-formatting
public struct FormattedCDNEndpoint: Endpoint {
    public var endpoint: CDNEndpoint
    public var format: CDNEndpoint.ImageFormat?

    public init(_ endpoint: CDNEndpoint, format: CDNEndpoint.ImageFormat? = nil) {
        self.endpoint = endpoint
        self.format = format
    }

    public var url: String {
        guard let format = self.format else {
            return self.endpoint.url
        }
        return self.baseURL + self.endpointURLSuffixWithoutFixedExtension + "." + format.rawValue
    }

    public var urlDescription: String {
        self.url
    }

    public var httpMethod: HTTPMethod {
        self.endpoint.httpMethod
    }

    public var countsAgainstGlobalRateLimit: Bool {
        self.endpoint.countsAgainstGlobalRateLimit
    }

    public var requiresAuthorizationHeader: Bool {
        self.endpoint.requiresAuthorizationHeader
    }

    /// URL-path parameters, including the file extension.
    public var parameters: [String] {
        guard let format = self.format ?? self.fixedFormat else {
            return self.endpoint.parameters
        }
        return self.endpoint.parameters + [format.rawValue]
    }

    public var id: Int {
        self.endpoint.id
    }

    public var description: String {
        "FormattedCDNEndpoint(endpoint: \(self.endpoint), format: \(self.format.map { "\($0)" } ?? "nil"))"
    }

    /// https://docs.discord.com/developers/reference#image-formatting-cdn-endpoints
    private var baseURL: String {
        switch self.endpoint {
        case .sticker where self.format == .gif:
            return "https://media.discordapp.net/"
        default:
            return "https://cdn.discordapp.com/"
        }
    }

    private var fixedFormat: CDNEndpoint.ImageFormat? {
        switch self.endpoint {
        case .defaultUserAvatar, .sticker:
            return .png
        default:
            return nil
        }
    }

    private var endpointURLSuffixWithoutFixedExtension: String {
        guard let fixedFormat = self.fixedFormat else {
            return self.endpoint.urlSuffix
        }
        return String(self.endpoint.urlSuffix.dropLast(".\(fixedFormat.rawValue)".count))
    }
}
