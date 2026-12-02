import SwiftUI
import XCTest

@testable import DesignSystem

@MainActor
final class TypographySizesTests: XCTestCase {
  /// iOS text styles at the default (Large) content size, measured on the iOS 27 simulator
  /// with `UIFont.preferredFont(forTextStyle:)`.
  private let iOSSizes: [TypographyStyle: CGFloat] = [
    .extraLargeTitle: 44, .extraLargeTitle2: 36,
    .largeTitle: 34, .title: 28, .title2: 22, .title3: 20,
    .headline: 17, .body: 17, .callout: 16, .subheadline: 15,
    .footnote: 13, .caption: 12, .caption2: 11,
  ]

  private let macOSSizes: [TypographyStyle: CGFloat] = [
    .extraLargeTitle: 44, .extraLargeTitle2: 36,
    .largeTitle: 26, .title: 22, .title2: 17, .title3: 15,
    .headline: 13, .body: 13, .callout: 12, .subheadline: 11,
    .footnote: 10, .caption: 10, .caption2: 9,
  ]

  func testIOSPresetUsesIOSTextStyleSizes() {
    for style in TypographyStyle.allCases {
      XCTAssertEqual(DesignTypography.iOS.size(for: style), iOSSizes[style], "\(style)")
    }
  }

  func testIOSAndIPadDesignSystemsUseIOSSizes() {
    XCTAssertEqual(DesignSystem.iOS.typography.size(for: .body), 17)
    XCTAssertEqual(DesignSystem.iPad.typography.size(for: .body), 17)
  }

  func testMacOSPresetIsUnchanged() {
    for style in TypographyStyle.allCases {
      XCTAssertEqual(DesignTypography.macOS.size(for: style), macOSSizes[style], "\(style)")
      XCTAssertEqual(style.defaultBaseSize, macOSSizes[style], "\(style)")
    }
    XCTAssertEqual(
      DesignTypography.macOS.body, Font.system(size: 13, weight: .regular, design: .default))
  }

  func testIOSPresetKeepsWeights() {
    XCTAssertEqual(DesignTypography.iOS.headingWeight, .semibold)
    XCTAssertEqual(DesignTypography.iOS.bodyWeight, .regular)
  }

  #if os(macOS)
    /// Off iOS the iOS sizes are fixed point sizes (previews and snapshot tests on a Mac host).
    func testIOSPresetFontsOffIOSAreFixedTableSizes() {
      let t = DesignTypography.iOS
      XCTAssertEqual(t.body, Font.system(size: 17, weight: .regular, design: .default))
      XCTAssertEqual(t.largeTitle, Font.system(size: 34, weight: .semibold, design: .default))
      XCTAssertEqual(t.title3, Font.system(size: 20, weight: .medium, design: .default))
      XCTAssertEqual(t.caption2, Font.system(size: 11, weight: .regular, design: .default))
    }
  #endif

  func testScaleAppliesToIOSSizes() {
    let t = DesignTypography.iOS.copy()
    t.scale = 1.5
    XCTAssertEqual(t.size(for: .body), 25.5)
    XCTAssertEqual(t.size(for: .caption2), 16.5)
  }

  func testSizeOverrideWinsOverIOSSize() {
    let t = DesignTypography.iOS.copy()
    t.styleOverrides[.body] = FontStyleOverride(size: 21)
    XCTAssertEqual(t.size(for: .body), 21)
    XCTAssertEqual(t.size(for: .headline), 17)
  }

  func testCopyKeepsSizes() {
    XCTAssertEqual(DesignTypography.iOS.copy().sizes, .iOSTextStyles)
    XCTAssertEqual(DesignTypography.macOS.copy().sizes, .macOS)
  }

  func testJSONRoundTripKeepsSizes() throws {
    let data = try JSONEncoder().encode(DesignSystem.iOS.toData())
    let decoded = try JSONDecoder().decode(DesignSystemData.self, from: data)
    XCTAssertEqual(DesignSystem.from(data: decoded).typography.sizes, .iOSTextStyles)
  }

  func testJSONWithoutSizesDecodesAsMacOS() throws {
    var data = DesignSystem.iOS.toData()
    data.typography.sizes = nil
    let json = try JSONEncoder().encode(data)
    let decoded = try JSONDecoder().decode(DesignSystemData.self, from: json)
    XCTAssertEqual(DesignSystem.from(data: decoded).typography.sizes, .macOS)
  }

  func testCSSExportUsesIOSSizes() {
    let css = DesignSystem.iOS.toCSS()
    XCTAssertTrue(css.contains("--ds-font-body-size: 17px;"), css)
  }
}
