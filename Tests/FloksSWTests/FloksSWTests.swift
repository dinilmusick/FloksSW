import XCTest
@testable import FloksSW

final class FloksSWTests: XCTestCase {
    func testRichMessageSanitizer() {
        let dirty = "<div onclick=\"alert(1)\"><script>steal()</script><a href=\"javascript:evil()\">hi</a></div>"
        let clean = RichMessageSanitizer.sanitizeHtml(dirty)
        XCTAssertFalse(clean.lowercased().contains("<script"))
        XCTAssertFalse(clean.lowercased().contains("onclick"))
        XCTAssertFalse(clean.lowercased().contains("javascript:"))
        XCTAssertTrue(clean.contains("blocked:evil()"))
    }

    func testUiModels() {
        let badge = FloksStatusBadgeModel(label: "Online", tone: .success, pulse: true)
        let gate = LuthAuthGateModel(title: "Sign in", subtitle: "Connect your account", isAuthenticated: false)
        XCTAssertEqual(badge.tone, .success)
        XCTAssertFalse(gate.isAuthenticated)
    }
}
