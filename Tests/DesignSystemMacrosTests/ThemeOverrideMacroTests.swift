//
//  ThemeOverrideMacroTests.swift
//  DesignSystemMacrosTests
//
//  Tests for the @ThemeOverride macro.
//

import SwiftSyntaxMacros
import SwiftSyntaxMacrosTestSupport
import XCTest

@testable import DesignSystemMacrosPlugin

final class ThemeOverrideMacroTests: XCTestCase {

  let testMacros: [String: Macro.Type] = [
    "ThemeOverride": ThemeOverrideMacro.self
  ]

  func testBasicThemeOverride() throws {
    assertMacroExpansion(
      """
      @ThemeOverride(base: .apple)
      struct MyTheme {
        static let accentColor = Color.purple
      }
      """,
      expandedSource:
        """
        struct MyTheme {
          static let accentColor = Color.purple

            /// The generated design system theme
            public static var theme: DesignSystem {
              let base = DesignSystem.apple.copy()
                base.colors.accent = Color.purple
                return base
            }
        }
        """,
      macros: testMacros
    )
  }

  func testMultipleOverrides() throws {
    assertMacroExpansion(
      """
      @ThemeOverride(base: .compact)
      struct DenseTheme {
        static let accentColor = Color.blue
        static let spacingBase: CGFloat = 3.0
        static let radiusScale: CGFloat = 0.5
      }
      """,
      expandedSource:
        """
        struct DenseTheme {
          static let accentColor = Color.blue
          static let spacingBase: CGFloat = 3.0
          static let radiusScale: CGFloat = 0.5

            /// The generated design system theme
            public static var theme: DesignSystem {
              let base = DesignSystem.compact.copy()
                base.colors.accent = Color.blue
                base.spacing.base = 3.0
                base.radius.scale = 0.5
                return base
            }
        }
        """,
      macros: testMacros
    )
  }

  func testTypographyOverrides() throws {
    assertMacroExpansion(
      """
      @ThemeOverride(base: .apple)
      struct RoundedTheme {
        static let fontDesign: Font.Design = .rounded
        static let headingWeight: Font.Weight = .bold
      }
      """,
      expandedSource:
        """
        struct RoundedTheme {
          static let fontDesign: Font.Design = .rounded
          static let headingWeight: Font.Weight = .bold

            /// The generated design system theme
            public static var theme: DesignSystem {
              let base = DesignSystem.apple.copy()
                base.typography.fontDesign = Font.Design.rounded
                base.typography.headingWeight = Font.Weight.bold
                return base
            }
        }
        """,
      macros: testMacros
    )
  }
}
