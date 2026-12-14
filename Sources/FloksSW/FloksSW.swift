import Foundation
import GutSW
import KrnlSW
import FrnlSW

public enum class FloksStatusTone: String, Equatable, Sendable {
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

    public static func toSafeHtmlBlockResult(_ rawHtml: String) -> GutResult<RichMessageBlock> {
        let cleaned = sanitizeHtml(rawHtml)
        if GutStrings.isBlankOrEmpty(cleaned) {
            return .err(GutError(code: "EMPTY_HTML", message: "Sanitized HTML content is empty"))
        }
        return .ok(.html(sanitizedHtml: cleaned))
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

    public static func fromRelease(
        currentVersion: String,
        latestVersion: String,
        downloadUrl: String,
        mandatory: Bool = false,
        ctaLabel: String = "Update Now"
    ) -> GutResult<AppUpdateBannerModel> {
        switch Semver.parse(currentVersion) {
        case .err(let err):
            return .err(err)
        case .ok(let parsedCurrent):
            switch Semver.parse(latestVersion) {
            case .err(let err):
                return .err(err)
            case .ok(let parsedLatest):
                switch UrlValidator.validateHttps(downloadUrl) {
                case .err(let err):
                    return .err(err)
                case .ok(let safeUrl):
                    switch GutStrings.requireNonBlank(ctaLabel, field: "ctaLabel") {
                    case .err(let err):
                        return .err(err)
                    case .ok(let safeCta):
                        return .ok(AppUpdateBannerModel(
                            currentVersion: parsedCurrent.description,
                            latestVersion: parsedLatest.description,
                            downloadUrl: safeUrl,
                            mandatory: mandatory,
                            ctaLabel: safeCta
                        ))
                    }
                }
            }
        }
    }
}

public struct FloksSurfaceModel: Equatable, Sendable {
    public let scope: FrnlScope
    public let statusBadge: FloksStatusBadgeModel
    public let authGate: LuthAuthGateModel
    public let updateBannerState: ComponentState<AppUpdateBannerModel>

    public init(
        scope: FrnlScope,
        statusBadge: FloksStatusBadgeModel,
        authGate: LuthAuthGateModel,
        updateBannerState: ComponentState<AppUpdateBannerModel> = .idle
    ) {
        self.scope = scope
        self.statusBadge = statusBadge
        self.authGate = authGate
        self.updateBannerState = updateBannerState
    }
}

public final class FloksUiCoordinator {
    private let telemetry: TelemetryController?

    public init(telemetry: TelemetryController? = nil) {
        self.telemetry = telemetry
    }

    public func buildSurface(
        scopeId: String,
        tokens: FrnlThemeTokens = .defaultDark,
        statusBadge: FloksStatusBadgeModel,
        authGate: LuthAuthGateModel,
        updateBannerState: ComponentState<AppUpdateBannerModel> = .idle
    ) -> GutResult<FloksSurfaceModel> {
        if GutStrings.isBlankOrEmpty(scopeId) {
            return .err(GutError(code: "INVALID_SCOPE_ID", message: "Surface scope ID must not be blank"))
        }
        let surface = FloksSurfaceModel(
            scope: FrnlScope(id: scopeId, tokens: tokens),
            statusBadge: statusBadge,
            authGate: authGate,
            updateBannerState: updateBannerState
        )
        telemetry?.record(
            event: "floks.surface.rendered",
            requiredLevel: .standard,
            attributes: [
                "scopeId": scopeId,
                "authenticated": authGate.isAuthenticated ? "true" : "false"
            ]
        )
        return .ok(surface)
    }

    public func recordButtonAction(_ button: FloksButtonModel) {
        guard button.enabled else { return }
        telemetry?.record(
            event: "floks.button.clicked",
            requiredLevel: .standard,
            attributes: [
                "buttonId": button.id,
                "variant": button.variant.rawValue
            ]
        )
    }
}
