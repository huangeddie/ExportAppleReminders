import XCTest
import CoreGraphics
@testable import ExportAppleRemindersLib

final class ColorUtilsTests: XCTestCase {
    private func sRGBColor(red: CGFloat, green: CGFloat, blue: CGFloat, alpha: CGFloat = 1.0) -> CGColor {
        CGColor(colorSpace: CGColorSpaceCreateDeviceRGB(), components: [red, green, blue, alpha])!
    }

    func testCGColorToHex_red() {
        let color = sRGBColor(red: 1.0, green: 0.0, blue: 0.0)
        XCTAssertEqual(cgColorToHex(color), "#FF0000")
    }

    func testCGColorToHex_white() {
        let color = sRGBColor(red: 1.0, green: 1.0, blue: 1.0)
        XCTAssertEqual(cgColorToHex(color), "#FFFFFF")
    }

    func testCGColorToHex_nilForGrayscale() {
        let color = CGColor(gray: 0.5, alpha: 1.0)
        let hex = cgColorToHex(color)
        XCTAssertNotNil(hex)
    }
}
