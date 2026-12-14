import XCTest
import GutSW
import KrnlSW
import FrnlSW
@testable import FloksSW

final class FloksSWTests: XCTestCase {
    func testRichMessageSanitizer() {
        let dirty = "<div onclick=\"alert(1)\"><script>steal()</script><a href=\"javascript:evil()\">hi</a></div>"
        let clean = RichMessageSanitizer.sanitizeHtml(dirty)
        XCTAssertFalse(clean.lowercased().contains("<script"))
        XCTAssertFalse(clean.lowercased().contains("onclick"))
        XCTAssertFalse(clean.lowercased().contains("javascript:"))
        XCTAssertTrue(clean.contains("blocked:evil()"))

        let emptyResult = RichMessageSanitizer.toSafeHtmlBlockResult("<script>only()</script>")
        switch emptyResult {
        case .err(let err):
            XCTAssertEqual(err.code, "EMPTY_HTML")
        case .ok:
            XCTFail("Expected EMPTY_HTML error")
        }

        let okResult = RichMessageSanitizer.toSafeHtmlBlockResult("<p>Hello</p>")
        switch okResult {
        case .ok(let block):
            XCTAssertEqual(block, .html(sanitizedHtml: "<p>Hello</p>"))
        case .err(let err):
            XCTFail("Unexpected error: \(err)")
        }
    }

    func testUiModelsAndAppUpdateBannerFromRelease() {
        let badge = FloksStatusBadgeModel(label: "Online", tone: .success, pulse: true)
        let gate = LuthAuthGateModel(title: "Sign in", subtitle: "Connect your account", isAuthenticated: false)
        XCTAssertEqual(badge.tone, .success)
        XCTAssertFalse(gate.isAuthenticated)

        let validBanner = AppUpdateBannerModel.fromRelease(
            currentVersion: "1.0.0",
            latestVersion: "1.2.0",
            downloadUrl: "https://example.com/app.ipa",
            mandatory: true,
            ctaLabel: "Upgrade"
        )
        switch validBanner {
        case .ok(let model):
            XCTAssertEqual(model.currentVersion, "1.0.0")
            XCTAssertEqual(model.latestVersion, "1.2.0")
            XCTAssertTrue(model.mandatory)
            XCTAssertEqual(model.ctaLabel, "Upgrade")
        case .err(let err):
            XCTFail("Unexpected error: \(err)")
        }

        let invalidUrlBanner = AppUpdateBannerModel.fromRelease(
            currentVersion: "1.0.0",
            latestVersion: "1.2.0",
            downloadUrl: "http://insecure.example.com/app.ipa"
        )
        if case .ok = invalidUrlBanner {
            XCTFail("Expected HTTPS validation failure")
        }
    }

    func testFloksUiCoordinatorWithTelemetryAndFrnl() {
        let telemetry = TelemetryController(initialLevel: .standard)
        let coordinator = FloksUiCoordinator(telemetry: telemetry)
        let badge = FloksStatusBadgeModel(label: "Ready", tone: .info)
        let gate = LuthAuthGateModel(title: "Workspace", subtitle: "Active", isAuthenticated: true, accountLabel: "user@example.com")

        let surfaceResult = coordinator.buildSurface(
            scopeId: "main-shell",
            tokens: FrnlThemeTokens.defaultLight,
            statusBadge: badge,
            authGate: gate,
            updateBannerState: ComponentState<AppUpdateBannerModel>.idle
        )
        switch surfaceResult {
        case .ok(let surface):
            XCTAssertEqual(surface.scope.id, "main-shell")
            XCTAssertEqual(surface.scope.tokens, FrnlThemeTokens.defaultLight)
        case .err(let err):
            XCTFail("Unexpected error: \(err)")
        }

        coordinator.recordButtonAction(FloksButtonModel(id: "btn-sync", label: "Sync"))
        XCTAssertEqual(telemetry.records().count, 2)
    }
}
