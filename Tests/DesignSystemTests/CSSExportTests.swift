import SwiftUI
import XCTest

@testable import DesignSystem

@MainActor
final class CSSExportTests: XCTestCase {
  func testRootBlockAndCoreVariablesPresent() {
    let css = DesignSystem.vibrant.toCSS()
    XCTAssertTrue(css.contains(":root {"))
    XCTAssertTrue(css.contains("--ds-color-accent:"))
    XCTAssertTrue(css.contains("--ds-color-surface:"))
    XCTAssertTrue(css.contains("--ds-text-primary:"))
    XCTAssertTrue(css.contains("--ds-space-md:"))
    XCTAssertTrue(css.contains("--ds-radius-md:"))
    XCTAssertTrue(css.contains("--ds-radius-full: 9999px;"))
    XCTAssertTrue(css.contains("--ds-shadow-md:"))
    XCTAssertTrue(css.contains("--ds-font-body-size:"))
    XCTAssertTrue(css.contains("--ds-font-family:"))
    XCTAssertTrue(css.contains("--ds-font-weight-heading:"))
  }

  func testPrefixOptionRenamesVariables() {
    let css = DesignSystem.macOS.toCSS(options: .init(prefix: "brand"))
    XCTAssertTrue(css.contains("--brand-color-accent:"))
    XCTAssertFalse(css.contains("--ds-color-accent:"))
  }

  func testDarkModeBlockCanBeSuppressed() {
    let withDark = DesignSystem.macOS.toCSS(options: .init(includeDarkMode: true))
    let noDark = DesignSystem.macOS.toCSS(options: .init(includeDarkMode: false))
    XCTAssertFalse(noDark.contains("prefers-color-scheme"))
    // macOS system colors resolve to distinct light/dark values, so a dark block is expected.
    XCTAssertTrue(withDark.contains("@media (prefers-color-scheme: dark)"))
  }

  func testSpacingValueMatchesToken() {
    // --ds-space-md must equal the theme's computed spacing.md in px.
    let theme = DesignSystem.iOS
    let css = theme.toCSS()
    let expected = "--ds-space-md: \(Int(theme.spacing.md))px;"
    XCTAssertTrue(css.contains(expected), "expected \(expected) in CSS")
  }

  func testAllBuiltInThemesExportNonEmpty() {
    for theme in DesignSystem.all {
      let css = theme.toCSS()
      XCTAssertTrue(css.contains(":root {"), "\(theme.id) produced no :root block")
      XCTAssertFalse(css.isEmpty)
    }
  }
}
