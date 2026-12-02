//
//  DesignSystemCSS.swift
//  DesignSystem
//
//  Web CSS custom-property export for design-system themes.
//  The browser equivalent of DesignSystemJSON: emits a :root block of
//  --ds-* variables plus a prefers-color-scheme dark override.
//

import Layout
import SwiftUI

// MARK: - Options

/// Options controlling CSS custom-property export.
public struct CSSExportOptions: Sendable {
  /// Prefix for every custom property (default "ds" → `--ds-color-accent`).
  public var prefix: String
  /// Emit a `@media (prefers-color-scheme: dark)` override block.
  public var includeDarkMode: Bool
  /// Emit a leading comment naming the theme.
  public var includeHeaderComment: Bool
  /// Selector the light-mode block is attached to (default ":root").
  public var selector: String

  public init(
    prefix: String = "ds",
    includeDarkMode: Bool = true,
    includeHeaderComment: Bool = true,
    selector: String = ":root"
  ) {
    self.prefix = prefix
    self.includeDarkMode = includeDarkMode
    self.includeHeaderComment = includeHeaderComment
    self.selector = selector
  }
}

// MARK: - Export

extension DesignSystem {
  /// Render this theme as a CSS custom-property stylesheet.
  ///
  /// The web equivalent of ``toJSON()``. Colors are resolved with the same
  /// helper ``toData()`` uses, so the two representations never drift. Color
  /// resolution is fully accurate on macOS (where the generator runs) and on
  /// iOS resolves against the current trait collection.
  @MainActor
  public func toCSS(options: CSSExportOptions = .init()) -> String {
    let p = options.prefix
    var light: [String] = []
    var dark: [String] = []

    // --- Colors -------------------------------------------------------------
    func color(_ name: String, _ swiftColor: Color) {
      let c = Self.encodeColor(swiftColor)
      let lightHex = Self.cssHex(c.lightColor)
      light.append("  --\(p)-\(name): \(lightHex);")
      // Only override in the dark block when the value actually differs — keeps
      // the dark block to the tokens that are genuinely appearance-adaptive.
      if c.hasDarkVariant {
        let darkHex = Self.cssHex(c.darkColor)
        if darkHex != lightHex {
          dark.append("  --\(p)-\(name): \(darkHex);")
        }
      }
    }
    color("color-accent", colors.accent)
    color("color-accent-secondary", colors.accentSecondary)
    color("color-background", colors.background)
    color("color-background-secondary", colors.backgroundSecondary)
    color("color-surface", colors.surface)
    color("color-surface-secondary", colors.surfaceSecondary)
    color("text-primary", colors.textPrimary)
    color("text-secondary", colors.textSecondary)
    color("text-tertiary", colors.textTertiary)
    color("text-quaternary", colors.textQuaternary)
    color("color-selection", colors.selection)
    color("color-hover", colors.hover)
    color("color-separator", colors.separator)
    color("color-border", colors.border)
    color("color-success", colors.success)
    color("color-warning", colors.warning)
    color("color-error", colors.error)
    color("color-info", colors.info)

    // --- Spacing (read computed tokens directly — DRY) ----------------------
    let spacingTokens: [(String, CGFloat)] = [
      ("xxs", spacing.xxs), ("xs", spacing.xs), ("sm", spacing.sm), ("md", spacing.md),
      ("lg", spacing.lg), ("xl", spacing.xl), ("xxl", spacing.xxl), ("xxxl", spacing.xxxl),
    ]
    for (name, value) in spacingTokens {
      light.append("  --\(p)-space-\(name): \(Self.px(value));")
    }

    // --- Radius -------------------------------------------------------------
    let radiusTokens: [(String, CGFloat)] = [
      ("xs", radius.xs), ("sm", radius.sm), ("md", radius.md),
      ("lg", radius.lg), ("xl", radius.xl), ("xxl", radius.xxl),
    ]
    for (name, value) in radiusTokens {
      light.append("  --\(p)-radius-\(name): \(Self.px(value));")
    }
    light.append("  --\(p)-radius-full: 9999px;")

    // --- Shadows ------------------------------------------------------------
    let shadowTokens: [(String, ShadowToken)] = [
      ("xs", shadows.xs), ("sm", shadows.sm), ("md", shadows.md),
      ("lg", shadows.lg), ("xl", shadows.xl),
    ]
    for (name, token) in shadowTokens {
      light.append("  --\(p)-shadow-\(name): \(Self.cssShadow(token));")
    }

    // --- Typography ---------------------------------------------------------
    light.append("  --\(p)-font-family: \(Self.cssFontFamily(typography.fontDesign));")
    light.append("  --\(p)-font-weight-heading: \(Self.cssWeight(typography.headingWeight));")
    light.append("  --\(p)-font-weight-body: \(Self.cssWeight(typography.bodyWeight));")
    for style in TypographyStyle.allCases {
      let size = typography.size(for: style)
      light.append("  --\(p)-font-\(Self.kebab(style.rawValue))-size: \(Self.px(size));")
    }

    // --- Assemble -----------------------------------------------------------
    var out = ""
    if options.includeHeaderComment {
      out += "/* DesignSystem theme: \(name) (id: \(id)) */\n"
    }
    out += "\(options.selector) {\n" + light.joined(separator: "\n") + "\n}\n"
    if options.includeDarkMode, !dark.isEmpty {
      out += "\n@media (prefers-color-scheme: dark) {\n  \(options.selector) {\n"
      out += dark.map { "  " + $0 }.joined(separator: "\n") + "\n  }\n}\n"
    }
    return out
  }

  // MARK: Formatting helpers

  static func px(_ value: CGFloat) -> String {
    if value == value.rounded() { return "\(Int(value))px" }
    return String(format: "%.1fpx", Double(value))
  }

  static func cssHex(_ color: Color) -> String {
    CodableColor(color).hex
  }

  static func cssShadow(_ token: ShadowToken) -> String {
    let c = CodableColor(token.color)
    let r = Int((c.red * 255).rounded())
    let g = Int((c.green * 255).rounded())
    let b = Int((c.blue * 255).rounded())
    let a = String(format: "%.3f", c.opacity)
    return "\(px(token.x)) \(px(token.y)) \(px(token.radius)) rgba(\(r), \(g), \(b), \(a))"
  }

  static func cssFontFamily(_ design: Font.Design) -> String {
    switch design {
    case .rounded: return "\"SF Pro Rounded\", system-ui, -apple-system, sans-serif"
    case .serif: return "\"New York\", Georgia, \"Times New Roman\", serif"
    case .monospaced: return "ui-monospace, \"SF Mono\", Menlo, monospace"
    default: return "system-ui, -apple-system, \"SF Pro\", \"Helvetica Neue\", Arial, sans-serif"
    }
  }

  static func cssWeight(_ weight: Font.Weight) -> Int {
    switch weight {
    case .ultraLight: return 100
    case .thin: return 200
    case .light: return 300
    case .regular: return 400
    case .medium: return 500
    case .semibold: return 600
    case .bold: return 700
    case .heavy: return 800
    case .black: return 900
    default: return 400
    }
  }

  /// camelCase → kebab-case, splitting before uppercase letters and digits.
  /// e.g. "extraLargeTitle2" → "extra-large-title-2".
  static func kebab(_ s: String) -> String {
    var out = ""
    for ch in s {
      if ch.isUppercase {
        out += "-" + ch.lowercased()
      } else if ch.isNumber {
        out += "-" + String(ch)
      } else {
        out.append(ch)
      }
    }
    return out.hasPrefix("-") ? String(out.dropFirst()) : out
  }
}
