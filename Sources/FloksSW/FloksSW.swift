import Foundation

public enum FloksStatusTone: String, Equatable, Sendable {
    case neutral
    case info
    case success
    case warning
    case danger
}

public struct FloksStatusBadgeModel: Equatable, Sendable {
    public let label: String
    public let tone: FloksStatusTone
    public let pulse: Bool

    public init(label: String, tone: FloksStatusTone, pulse: Bool = false) {
        self.label = label
        self.tone = tone
        self.pulse = pulse
    }
}

public enum FloksButtonVariant: String, Equatable, Sendable {
    case primary
    case secondary
    case ghost
    case destructive
}

public struct FloksButtonModel: Equatable, Sendable {
    public let id: String
    public let label: String
    public let variant: FloksButtonVariant
    public let enabled: Bool
    public let loading: Bool

    public init(
        id: String,
        label: String,
        variant: FloksButtonVariant = .primary,
        enabled: Bool = true,
        loading: Bool = false
    ) {
        self.id = id
        self.label = label
        self.variant = variant
        self.enabled = enabled
        self.loading = loading
    }
}

public struct LuthAuthGateModel: Equatable, Sendable {
    public let title: String
    public let subtitle: String
    public let isAuthenticated: Bool
    public let accountLabel: String?
    public let primaryActionLabel: String

    public init(
        title: String,
        subtitle: String,
        isAuthenticated: Bool,
        accountLabel: String? = nil,
        primaryActionLabel: String = "Sign In"
    ) {
        self.title = title
        self.subtitle = subtitle
        self.isAuthenticated = isAuthenticated
        self.accountLabel = accountLabel
        self.primaryActionLabel = primaryActionLabel
    }
}

public enum RichMessageBlock: Equatable, Sendable {
    case text(String)
    case code(language: String, code: String)
    case html(sanitizedHtml: String)
}

public enum RichMessageSanitizer {
    public static func sanitizeHtml(_ rawHtml: String) -> String {
        var result = rawHtml
        let patterns: [(String, String)] = [
            ("<script\\b[^>]*>[\\s\\S]*?</script>", ""),
            ("<iframe\\b[^>]*>[\\s\\S]*?</iframe>", ""),
            ("\\son[a-z]+\\s*=\\s*(?:\"[^\"]*\"|'[^']*'|[^\\s>]+)", ""),
            ("(javascript|vbscript)\\s*:", "blocked:")
        ]
        for (pattern, replacement) in patterns {
            if let regex = try? NSRegularExpression(pattern: pattern, options: [.caseInsensitive]) {
                let range = NSRange(result.startIndex..<result.endIndex, in: result)
                result = regex.stringByReplacingMatches(in: result, options: [], range: range, withTemplate: replacement)
            }
        }
        return result.trimmingCharacters(in: .whitespacesAndNewlines)
    }

    public static func toSafeHtmlBlock(_ rawHtml: String) -> RichMessageBlock {
        .html(sanitizedHtml: sanitizeHtml(rawHtml))
    }
}

public struct AppUpdateBannerModel: Equatable, Sendable {
    public let currentVersion: String
    public let latestVersion: String
    public let downloadUrl: String
    public let mandatory: Bool
    public let ctaLabel: String

    public init(
        currentVersion: String,
        latestVersion: String,
        downloadUrl: String,
        mandatory: Bool,
        ctaLabel: String = "Update Now"
    ) {
        self.currentVersion = currentVersion
        self.latestVersion = latestVersion
        self.downloadUrl = downloadUrl
        self.mandatory = mandatory
        self.ctaLabel = ctaLabel
    }
}
