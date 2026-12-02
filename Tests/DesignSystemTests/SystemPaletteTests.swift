#if os(macOS)
import XCTest

@testable import Color

@MainActor
final class SystemPaletteTests: XCTestCase {
  /// `MacOsColorName.colors` force-unwraps its lookup, so every name needs an entry.
  func testEveryMacOSColorNameHasAPaletteEntry() {
    for name in MacOsColorName.allCases {
      XCTAssertNotNil(MacOsColorName.colorsLib[name], "\(name) has no palette entry")
    }
  }
}
#endif
