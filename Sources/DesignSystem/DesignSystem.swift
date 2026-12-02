//
//  DesignSystem.swift
//  DesignSystem
//
//  A mutable, extensible, JSON-serializable design system.
//  Cross-platform with automatic platform detection.
//
//  Key features:
//  - Runtime editable (theme editor support)
//  - JSON import/export for sharing/saving themes
//  - Extensible at the app level via protocols
//  - Granular environment access (just colors, just spacing, etc.)
//  - Automatic platform-appropriate defaults (macOS, iOS, visionOS)
//

import Color
import Layout
import Observation
import SwiftUI
import Typography

#if os(macOS)
import AppKit
#elseif os(iOS) || os(visionOS)
import UIKit
#endif

// MARK: - Design System (Observable, Mutable)

/// A complete, mutable design system for Apple platforms.
///
/// The design system is:
/// - **Observable**: Changes automatically update views
/// - **Mutable**: Edit at runtime for theme editors
/// - **Serializable**: Export/import as JSON
/// - **Extensible**: Apps can add custom values
/// - **Cross-platform**: Automatic platform-appropriate defaults
///
/// Usage:
/// ```swift
/// // Read-only access (automatically uses platform default)
/// @Environment(\.design) var ds
///
/// // Granular access
/// @Environment(\.designColors) var colors
/// @Environment(\.designSpacing) var spacing
///
/// // Theme editing
/// @State var editableTheme = DesignSystem.platformDefault
/// editableTheme.colors.accent = .purple
/// ```
@Observable
public final class DesignSystem: Identifiable {
  public let id: String
  public var name: String

  public var colors: DesignColors
  public var typography: DesignTypography
  public var spacing: DesignSpacing
  public var radius: DesignRadius
  public var shadows: DesignShadows

  /// Custom values for app-specific extensions
  public var custom: [String: AnyCodable] = [:]

  public init(
    id: String = "custom",
    name: String = "Custom",
    colors: DesignColors = .platformDefault,
    typography: DesignTypography = .platformDefault,
    spacing: DesignSpacing = .platformDefault,
    radius: DesignRadius = .platformDefault,
    shadows: DesignShadows = .platformDefault
  ) {
    self.id = id
    self.name = name
    self.colors = colors
    self.typography = typography
    self.spacing = spacing
    self.radius = radius
    self.shadows = shadows
  }

  /// Create a copy for editing without affecting the original
  public func copy() -> DesignSystem {
    DesignSystem(
      id: id + "-copy",
      name: name + " (Copy)",
      colors: colors.copy(),
      typography: typography.copy(),
      spacing: spacing.copy(),
      radius: radius.copy(),
      shadows: shadows.copy()
    )
  }
}

// MARK: - Platform Detection

/// Represents the current Apple platform
public enum ApplePlatform: String, CaseIterable, Sendable {
  case macOS
  case iOS
  case iPad
  case visionOS

  /// Cached platform value, determined once at load time.
  private static let _current: ApplePlatform = {
    #if os(macOS)
    return .macOS
    #elseif os(visionOS)
    return .visionOS
    #elseif os(iOS)
    // MainActor.assumeIsolated is safe here because this runs during static initialization
    // which happens on the main thread before any concurrent access is possible.
    let idiom = MainActor.assumeIsolated { UIDevice.current.userInterfaceIdiom }
    if idiom == .pad {
      return .iPad
    }
    return .iOS
    #else
    return .macOS
    #endif
  }()

  /// The current platform at runtime
  public static var current: ApplePlatform {
    _current
  }
}

// MARK: - Platform-Specific Themes

extension DesignSystem {
  /// Automatically selects the appropriate design system for the current platform.
  /// - macOS: Dense spacing, smaller typography, subtle shadows
  /// - iOS/iPad: Touch-friendly spacing, larger typography
  /// - visionOS: Spatial UI with increased contrast and sizing
  nonisolated(unsafe) public static var platformDefault: DesignSystem {
    switch ApplePlatform.current {
    case .macOS:
      return .macOS
    case .iOS:
      return .iOS
    case .iPad:
      return .iPad
    case .visionOS:
      return .visionOS
    }
  }

  /// macOS design system following Apple HIG
  /// - Dense UI with 4pt base spacing
  /// - 13pt body text (SF Pro)
  /// - Subtle shadows and smaller radii
  nonisolated(unsafe) public static let macOS = DesignSystem(
    id: "macOS",
    name: "macOS",
    colors: .macOS,
    typography: .macOS,
    spacing: .macOS,
    radius: .macOS,
    shadows: .macOS
  )

  /// iOS design system following Apple HIG
  /// - Touch-friendly with 44pt minimum targets
  /// - 17pt body text (SF Pro)
  /// - 16pt standard margins
  nonisolated(unsafe) public static let iOS = DesignSystem(
    id: "iOS",
    name: "iOS",
    colors: .iOS,
    typography: .iOS,
    spacing: .iOS,
    radius: .iOS,
    shadows: .iOS
  )

  /// iPad design system (builds on iOS)
  /// - Same typography as iOS
  /// - Slightly more generous spacing
  /// - Same radii and shadows as iOS
  nonisolated(unsafe) public static let iPad = DesignSystem(
    id: "iPad",
    name: "iPad",
    colors: .iOS,  // Same as iOS
    typography: .iOS,  // Same as iOS
    spacing: .iPad,  // Slightly more generous
    radius: .iOS,  // Same as iOS
    shadows: .iOS  // Same as iOS
  )

  /// visionOS design system following Apple HIG
  /// - Spatial UI with 60pt minimum targets
  /// - Heavier font weights for glass contrast
  /// - Larger spacing and radii
  nonisolated(unsafe) public static let visionOS = DesignSystem(
    id: "visionOS",
    name: "visionOS",
    colors: .visionOS,
    typography: .visionOS,
    spacing: .visionOS,
    radius: .visionOS,
    shadows: .visionOS
  )

  // MARK: - Legacy aliases (for backwards compatibility)

  /// Alias for macOS design system
  nonisolated(unsafe) public static let apple = macOS

  /// Compact theme for dense interfaces
  nonisolated(unsafe) public static let compact = DesignSystem(
    id: "compact",
    name: "Compact",
    colors: .platformDefault,
    typography: .platformDefault,
    spacing: .compact,
    radius: .compact,
    shadows: .subtle
  )

  /// Vibrant theme with bold colors
  nonisolated(unsafe) public static let vibrant = DesignSystem(
    id: "vibrant",
    name: "Vibrant",
    colors: .vibrant,
    typography: .rounded,
    spacing: .generous,
    radius: .rounded,
    shadows: .prominent
  )

  /// Editorial theme with serif typography
  nonisolated(unsafe) public static let editorial = DesignSystem(
    id: "editorial",
    name: "Editorial",
    colors: .warm,
    typography: .serif,
    spacing: .balanced,
    radius: .subtle,
    shadows: .warm
  )

  /// All built-in style themes (for theme pickers)
  /// These are style variations that can be applied on any platform.
  public static var allThemes: [DesignSystem] {
    [.compact, .vibrant, .editorial]
  }

  /// All platform-specific defaults (for demonstration/comparison)
  /// These show how the design system adapts to each platform.
  public static var allPlatformDefaults: [DesignSystem] {
    [.macOS, .iOS, .iPad, .visionOS]
  }

  /// All available design systems (platforms + themes)
  public static var all: [DesignSystem] {
    allPlatformDefaults + allThemes
  }
}

// MARK: - Colors

/// Mutable color values for the design system.
/// Uses system semantic colors that adapt to light/dark mode on all platforms.
@Observable
public final class DesignColors {
  // MARK: - Accent
  public var accent: Color
  public var accentSecondary: Color

  // MARK: - Backgrounds
  public var background: Color
  public var backgroundSecondary: Color
  public var surface: Color
  public var surfaceSecondary: Color

  // MARK: - Text
  public var textPrimary: Color
  public var textSecondary: Color
  public var textTertiary: Color
  public var textQuaternary: Color

  // MARK: - Interactive
  public var selection: Color
  public var hover: Color
  public var separator: Color
  public var border: Color

  // MARK: - Semantic
  public var success: Color
  public var warning: Color
  public var error: Color
  public var info: Color

  // MARK: - Custom (for app extensions)
  public var custom: [String: Color] = [:]

  /// Access custom colors by key
  public subscript(key: String) -> Color? {
    get { custom[key] }
    set { custom[key] = newValue }
  }

  public init(
    accent: Color = .accentColor,
    accentSecondary: Color = .accentColor.opacity(0.8),
    background: Color = DesignColors.systemBackground,
    backgroundSecondary: Color = DesignColors.systemBackgroundSecondary,
    surface: Color = DesignColors.systemSurface,
    surfaceSecondary: Color = DesignColors.systemSurfaceSecondary,
    textPrimary: Color = DesignColors.systemLabelPrimary,
    textSecondary: Color = DesignColors.systemLabelSecondary,
    textTertiary: Color = DesignColors.systemLabelTertiary,
    textQuaternary: Color = DesignColors.systemLabelQuaternary,
    selection: Color = DesignColors.systemSelection,
    hover: Color = DesignColors.systemHover,
    separator: Color = DesignColors.systemSeparator,
    border: Color = DesignColors.systemSeparator,
    success: Color = DesignColors.systemGreen,
    warning: Color = DesignColors.systemOrange,
    error: Color = DesignColors.systemRed,
    info: Color = DesignColors.systemBlue
  ) {
    self.accent = accent
    self.accentSecondary = accentSecondary
    self.background = background
    self.backgroundSecondary = backgroundSecondary
    self.surface = surface
    self.surfaceSecondary = surfaceSecondary
    self.textPrimary = textPrimary
    self.textSecondary = textSecondary
    self.textTertiary = textTertiary
    self.textQuaternary = textQuaternary
    self.selection = selection
    self.hover = hover
    self.separator = separator
    self.border = border
    self.success = success
    self.warning = warning
    self.error = error
    self.info = info
  }

  public func copy() -> DesignColors {
    let c = DesignColors(
      accent: accent,
      accentSecondary: accentSecondary,
      background: background,
      backgroundSecondary: backgroundSecondary,
      surface: surface,
      surfaceSecondary: surfaceSecondary,
      textPrimary: textPrimary,
      textSecondary: textSecondary,
      textTertiary: textTertiary,
      textQuaternary: textQuaternary,
      selection: selection,
      hover: hover,
      separator: separator,
      border: border,
      success: success,
      warning: warning,
      error: error,
      info: info
    )
    c.custom = custom
    return c
  }
}

// MARK: - Adaptive Color Helpers

extension DesignColors {
  /// Create an adaptive color that automatically switches between light and dark mode.
  public static func adaptiveColor(light: Color, dark: Color) -> Color {
    #if os(macOS)
    Color(
      nsColor: NSColor(
        name: nil,
        dynamicProvider: { appearance in
          if appearance.bestMatch(from: [.aqua, .darkAqua]) == .darkAqua {
            return NSColor(dark)
          }
          return NSColor(light)
        }))
    #elseif os(iOS)
    Color(
      uiColor: UIColor { traits in
        traits.userInterfaceStyle == .dark ? UIColor(dark) : UIColor(light)
      })
    #else
    light
    #endif
  }

  /// Resolve a Color's components in a specific appearance (macOS only).
  #if os(macOS)
  public static func resolveLight(_ color: Color) -> Color {
    let nsColor = NSColor(color)
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    let appearance = NSAppearance(named: .aqua)!
    appearance.performAsCurrentDrawingAppearance {
      let resolved = nsColor.usingColorSpace(.deviceRGB) ?? nsColor
      resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
    }
    return Color(red: Double(r), green: Double(g), blue: Double(b), opacity: Double(a))
  }

  public static func resolveDark(_ color: Color) -> Color {
    let nsColor = NSColor(color)
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    let appearance = NSAppearance(named: .darkAqua)!
    appearance.performAsCurrentDrawingAppearance {
      let resolved = nsColor.usingColorSpace(.deviceRGB) ?? nsColor
      resolved.getRed(&r, green: &g, blue: &b, alpha: &a)
    }
    return Color(red: Double(r), green: Double(g), blue: Double(b), opacity: Double(a))
  }
  #endif
}

// MARK: - Cross-Platform System Colors

extension DesignColors {
  // MARK: Platform-adaptive system colors (public for default argument use)

  public static var systemBackground: Color {
    #if os(macOS)
    Color(nsColor: .windowBackgroundColor)
    #elseif os(visionOS)
    Color.clear  // visionOS uses glass material
    #else
    Color(uiColor: .systemBackground)
    #endif
  }

  public static var systemBackgroundSecondary: Color {
    #if os(macOS)
    Color(nsColor: .underPageBackgroundColor)
    #elseif os(visionOS)
    Color.white.opacity(0.1)  // Glass secondary
    #else
    Color(uiColor: .secondarySystemBackground)
    #endif
  }

  public static var systemSurface: Color {
    #if os(macOS)
    Color(nsColor: .controlBackgroundColor)
    #elseif os(visionOS)
    Color.white.opacity(0.15)  // Glass surface
    #else
    Color(uiColor: .systemBackground)
    #endif
  }

  public static var systemSurfaceSecondary: Color {
    #if os(macOS)
    Color(nsColor: .textBackgroundColor)
    #elseif os(visionOS)
    Color.white.opacity(0.08)
    #else
    Color(uiColor: .secondarySystemBackground)
    #endif
  }

  public static var systemLabelPrimary: Color {
    #if os(macOS)
    Color(nsColor: .labelColor)
    #elseif os(visionOS)
    Color.white  // visionOS defaults to white text
    #else
    Color(uiColor: .label)
    #endif
  }

  public static var systemLabelSecondary: Color {
    #if os(macOS)
    Color(nsColor: .secondaryLabelColor)
    #elseif os(visionOS)
    Color.white.opacity(0.7)  // Secondary vibrancy
    #else
    Color(uiColor: .secondaryLabel)
    #endif
  }

  public static var systemLabelTertiary: Color {
    #if os(macOS)
    Color(nsColor: .tertiaryLabelColor)
    #elseif os(visionOS)
    Color.white.opacity(0.5)  // Tertiary vibrancy
    #else
    Color(uiColor: .tertiaryLabel)
    #endif
  }

  public static var systemLabelQuaternary: Color {
    #if os(macOS)
    Color(nsColor: .quaternaryLabelColor)
    #elseif os(visionOS)
    Color.white.opacity(0.3)
    #else
    Color(uiColor: .quaternaryLabel)
    #endif
  }

  public static var systemSelection: Color {
    #if os(macOS)
    Color(nsColor: .selectedContentBackgroundColor)
    #elseif os(visionOS)
    Color.white.opacity(0.2)
    #else
    Color.accentColor.opacity(0.15)
    #endif
  }

  public static var systemHover: Color {
    #if os(macOS)
    Color(nsColor: .unemphasizedSelectedContentBackgroundColor)
    #elseif os(visionOS)
    Color.white.opacity(0.15)
    #else
    Color.gray.opacity(0.1)
    #endif
  }

  public static var systemSeparator: Color {
    #if os(macOS)
    Color(nsColor: .separatorColor)
    #elseif os(visionOS)
    Color.white.opacity(0.2)
    #else
    Color(uiColor: .separator)
    #endif
  }

  public static var systemGreen: Color {
    #if os(macOS)
    Color(nsColor: .systemGreen)
    #else
    Color(uiColor: .systemGreen)
    #endif
  }

  public static var systemOrange: Color {
    #if os(macOS)
    Color(nsColor: .systemOrange)
    #else
    Color(uiColor: .systemOrange)
    #endif
  }

  public static var systemRed: Color {
    #if os(macOS)
    Color(nsColor: .systemRed)
    #else
    Color(uiColor: .systemRed)
    #endif
  }

  public static var systemBlue: Color {
    #if os(macOS)
    Color(nsColor: .systemBlue)
    #else
    Color(uiColor: .systemBlue)
    #endif
  }
}

// MARK: - Platform-Specific Color Presets

extension DesignColors {
  /// Platform-appropriate default colors
  nonisolated(unsafe) public static var platformDefault: DesignColors {
    switch ApplePlatform.current {
    case .macOS: return .macOS
    case .iOS, .iPad: return .iOS
    case .visionOS: return .visionOS
    }
  }

  /// macOS system colors
  nonisolated(unsafe) public static let macOS = DesignColors()

  /// iOS system colors
  nonisolated(unsafe) public static let iOS = DesignColors()

  /// visionOS colors optimized for glass material
  nonisolated(unsafe) public static let visionOS = DesignColors(
    textPrimary: .white,
    textSecondary: .white.opacity(0.7),
    textTertiary: .white.opacity(0.5),
    textQuaternary: .white.opacity(0.3)
  )

  /// Alias for backwards compatibility
  nonisolated(unsafe) public static let apple = macOS

  /// Vibrant purple/pink theme
  nonisolated(unsafe) public static let vibrant = DesignColors(
    accent: .purple,
    accentSecondary: .pink,
    background: Color(hue: 0.75, saturation: 0.03, brightness: 0.98),
    backgroundSecondary: Color(hue: 0.75, saturation: 0.05, brightness: 0.95),
    surface: .white,
    surfaceSecondary: Color(hue: 0.75, saturation: 0.02, brightness: 0.99),
    textPrimary: Color(hue: 0.75, saturation: 0.1, brightness: 0.15),
    textSecondary: Color(hue: 0.75, saturation: 0.05, brightness: 0.45),
    textTertiary: Color(hue: 0.75, saturation: 0.03, brightness: 0.60),
    textQuaternary: Color(hue: 0.75, saturation: 0.02, brightness: 0.75),
    selection: Color.purple.opacity(0.15),
    hover: Color.purple.opacity(0.08),
    separator: Color.purple.opacity(0.15),
    border: Color.purple.opacity(0.2),
    info: .purple
  )

  /// Warm editorial browns
  nonisolated(unsafe) public static let warm = DesignColors(
    accent: Color(red: 0.65, green: 0.4, blue: 0.2),
    accentSecondary: Color(red: 0.55, green: 0.35, blue: 0.25),
    background: Color(red: 0.98, green: 0.97, blue: 0.95),
    backgroundSecondary: Color(red: 0.95, green: 0.93, blue: 0.90),
    surface: Color(red: 1.0, green: 0.99, blue: 0.97),
    surfaceSecondary: Color(red: 0.97, green: 0.95, blue: 0.92),
    textPrimary: Color(red: 0.15, green: 0.12, blue: 0.10),
    textSecondary: Color(red: 0.45, green: 0.40, blue: 0.35),
    textTertiary: Color(red: 0.60, green: 0.55, blue: 0.50),
    textQuaternary: Color(red: 0.75, green: 0.70, blue: 0.65),
    selection: Color(red: 0.65, green: 0.4, blue: 0.2).opacity(0.15),
    hover: Color(red: 0.65, green: 0.4, blue: 0.2).opacity(0.08),
    separator: Color(red: 0.80, green: 0.75, blue: 0.70),
    border: Color(red: 0.75, green: 0.70, blue: 0.65),
    success: Color(red: 0.4, green: 0.6, blue: 0.3),
    warning: Color(red: 0.8, green: 0.6, blue: 0.2),
    error: Color(red: 0.75, green: 0.3, blue: 0.25),
    info: Color(red: 0.65, green: 0.4, blue: 0.2)
  )
}

// MARK: - Typography

/// Mutable typography values for the design system.
/// Uses system text styles that scale with Dynamic Type on iOS.
@Observable
public final class DesignTypography {
  public var fontDesign: Font.Design
  public var headingWeight: Font.Weight
  public var bodyWeight: Font.Weight

  /// Scale factor for all font sizes (1.0 = default)
  public var scale: CGFloat

  /// Per-style font overrides. When a style has an override, it uses the custom font
  /// instead of the global fontDesign/weight. Styles without overrides fall back to globals.
  public var styleOverrides: [TypographyStyle: FontStyleOverride] = [:]

  /// Which platform's text-style size table the styles use (before `scale`).
  public var sizes: TypographySizes

  /// The point size a style resolves to: its size override, or its base size times `scale`.
  /// With `.iOSTextStyles` on iOS this is the size at the default (Large) content size;
  /// the font itself then scales with Dynamic Type.
  public func size(for style: TypographyStyle) -> CGFloat {
    styleOverrides[style]?.size ?? (style.baseSize(for: sizes) * scale)
  }

  // Pre-computed fonts with scale applied, checking per-style overrides first
  public var extraLargeTitle: Font {
    resolveFont(style: .extraLargeTitle, defaultWeight: headingWeight)
  }
  public var extraLargeTitle2: Font {
    resolveFont(style: .extraLargeTitle2, defaultWeight: headingWeight)
  }
  public var largeTitle: Font {
    resolveFont(style: .largeTitle, defaultWeight: headingWeight)
  }
  public var title: Font {
    resolveFont(style: .title, defaultWeight: headingWeight)
  }
  public var title2: Font {
    resolveFont(style: .title2, defaultWeight: headingWeight)
  }
  public var title3: Font {
    resolveFont(style: .title3, defaultWeight: .medium)
  }
  public var headline: Font {
    resolveFont(style: .headline, defaultWeight: headingWeight)
  }
  public var body: Font {
    resolveFont(style: .body, defaultWeight: bodyWeight)
  }
  public var callout: Font {
    resolveFont(style: .callout, defaultWeight: bodyWeight)
  }
  public var subheadline: Font {
    resolveFont(style: .subheadline, defaultWeight: bodyWeight)
  }
  public var footnote: Font {
    resolveFont(style: .footnote, defaultWeight: bodyWeight)
  }
  public var caption: Font {
    resolveFont(style: .caption, defaultWeight: bodyWeight)
  }
  public var caption2: Font {
    resolveFont(style: .caption2, defaultWeight: bodyWeight)
  }

  /// Resolve the font for a given style, checking for per-style overrides first.
  private func resolveFont(
    style: TypographyStyle,
    defaultWeight: Font.Weight
  ) -> Font {
    let override = styleOverrides[style]
    let size = size(for: style)
    if let fontName = override?.fontName {
      return Font.custom(fontName, size: size)
    }
    let weight = override?.weight ?? defaultWeight
    #if os(iOS)
      if sizes == .iOSTextStyles {
        // The text style itself is the iOS size at the default content size and follows
        // Dynamic Type live. A scaled or overridden size is scaled for the current content size.
        if override?.size == nil, scale == 1, let textStyle = style.textStyle {
          return .system(textStyle, design: fontDesign, weight: weight)
        }
        let scaled = UIFontMetrics(forTextStyle: style.uiTextStyle).scaledValue(for: size)
        return .system(size: scaled, weight: weight, design: fontDesign)
      }
    #endif
    return .system(size: size, weight: weight, design: fontDesign)
  }

  public init(
    fontDesign: Font.Design = .default,
    headingWeight: Font.Weight = .semibold,
    bodyWeight: Font.Weight = .regular,
    scale: CGFloat = 1.0,
    sizes: TypographySizes = .macOS
  ) {
    self.fontDesign = fontDesign
    self.headingWeight = headingWeight
    self.bodyWeight = bodyWeight
    self.scale = scale
    self.sizes = sizes
  }

  public func copy() -> DesignTypography {
    let t = DesignTypography(
      fontDesign: fontDesign,
      headingWeight: headingWeight,
      bodyWeight: bodyWeight,
      scale: scale,
      sizes: sizes
    )
    t.styleOverrides = styleOverrides
    return t
  }
}

// MARK: - Typography Style

// swiftlint:disable tca_unannotated_action
/// Identifies each text style in the design system for per-style font overrides.
public enum TypographyStyle: String, CaseIterable, Codable, Sendable {
  case extraLargeTitle
  case extraLargeTitle2
  case largeTitle
  case title
  case title2
  case title3
  case headline
  case body
  case callout
  case subheadline
  case footnote
  case caption
  case caption2

  /// Human-readable display name for the editor UI.
  public var displayName: String {
    switch self {
    case .extraLargeTitle: "Extra Large Title"
    case .extraLargeTitle2: "Extra Large Title 2"
    case .largeTitle: "Large Title"
    case .title: "Title"
    case .title2: "Title 2"
    case .title3: "Title 3"
    case .headline: "Headline"
    case .body: "Body"
    case .callout: "Callout"
    case .subheadline: "Subheadline"
    case .footnote: "Footnote"
    case .caption: "Caption"
    case .caption2: "Caption 2"
    }
  }

  /// The macOS base size for this style (before scale is applied).
  public var defaultBaseSize: CGFloat { baseSize(for: .macOS) }

  /// The base size for this style in a platform's size table (before scale is applied).
  public func baseSize(for sizes: TypographySizes) -> CGFloat {
    switch sizes {
    case .macOS: macOSBaseSize
    case .iOSTextStyles: iOSBaseSize
    }
  }

  /// iOS text style sizes at the default (Large) content size, as reported by
  /// `UIFont.preferredFont(forTextStyle:)` on the iOS 27 simulator.
  private var iOSBaseSize: CGFloat {
    switch self {
    case .extraLargeTitle: 44
    case .extraLargeTitle2: 36
    case .largeTitle: 34
    case .title: 28
    case .title2: 22
    case .title3: 20
    case .headline: 17
    case .body: 17
    case .callout: 16
    case .subheadline: 15
    case .footnote: 13
    case .caption: 12
    case .caption2: 11
    }
  }

  /// The SwiftUI text style with this style's iOS size, or nil when SwiftUI has none.
  var textStyle: Font.TextStyle? {
    switch self {
    case .extraLargeTitle, .extraLargeTitle2: nil
    case .largeTitle: .largeTitle
    case .title: .title
    case .title2: .title2
    case .title3: .title3
    case .headline: .headline
    case .body: .body
    case .callout: .callout
    case .subheadline: .subheadline
    case .footnote: .footnote
    case .caption: .caption
    case .caption2: .caption2
    }
  }

  #if os(iOS)
    /// The UIKit text style whose Dynamic Type curve scales this style.
    var uiTextStyle: UIFont.TextStyle {
      switch self {
      case .extraLargeTitle, .extraLargeTitle2, .largeTitle: .largeTitle
      case .title: .title1
      case .title2: .title2
      case .title3: .title3
      case .headline: .headline
      case .body: .body
      case .callout: .callout
      case .subheadline: .subheadline
      case .footnote: .footnote
      case .caption: .caption1
      case .caption2: .caption2
      }
    }
  #endif

  private var macOSBaseSize: CGFloat {
    switch self {
    case .extraLargeTitle: 44
    case .extraLargeTitle2: 36
    case .largeTitle: 26
    case .title: 22
    case .title2: 17
    case .title3: 15
    case .headline: 13
    case .body: 13
    case .callout: 12
    case .subheadline: 11
    case .footnote: 10
    case .caption: 10
    case .caption2: 9
    }
  }

  /// Whether this style uses heading weight by default (vs body weight).
  public var isHeadingStyle: Bool {
    switch self {
    case .extraLargeTitle, .extraLargeTitle2, .largeTitle, .title, .title2, .title3, .headline:
      true
    case .body, .callout, .subheadline, .footnote, .caption, .caption2:
      false
    }
  }
}

// swiftlint:enable tca_unannotated_action

// MARK: - Typography Sizes

/// The text-style size table a `DesignTypography` uses.
public enum TypographySizes: String, CaseIterable, Codable, Sendable {
  /// macOS text style sizes (13 pt body).
  case macOS
  /// iOS and iPadOS text style sizes at the default (Large) content size (17 pt body).
  /// On iOS the fonts scale with Dynamic Type.
  case iOSTextStyles
}

// MARK: - Font Style Override

/// Per-style font customization. All fields are optional — nil falls back to the global default.
public struct FontStyleOverride: Equatable, Sendable {
  /// PostScript font name (e.g. "Georgia-Bold"). nil = use system font via fontDesign.
  public var fontName: String?

  /// Custom size in points. nil = use base size * scale.
  public var size: CGFloat?

  /// Font weight override. Only used when fontName is nil (system fonts).
  /// Custom fonts embed weight in the PostScript name.
  public var weight: Font.Weight?

  public init(fontName: String? = nil, size: CGFloat? = nil, weight: Font.Weight? = nil) {
    self.fontName = fontName
    self.size = size
    self.weight = weight
  }

  /// Whether this override has any actual customization.
  public var isEmpty: Bool {
    fontName == nil && size == nil && weight == nil
  }
}

// MARK: - Platform-Specific Typography Presets

extension DesignTypography {
  /// Platform-appropriate default typography
  nonisolated(unsafe) public static var platformDefault: DesignTypography {
    switch ApplePlatform.current {
    case .macOS: return .macOS
    case .iOS, .iPad: return .iOS
    case .visionOS: return .visionOS
    }
  }

  /// macOS typography (HIG: SF Pro, semibold headings)
  nonisolated(unsafe) public static let macOS = DesignTypography(
    fontDesign: .default,
    headingWeight: .semibold,
    bodyWeight: .regular
  )

  /// iOS typography (HIG: SF Pro, semibold headings, 17pt body).
  /// Sizes are the iOS text styles, scaling with Dynamic Type.
  nonisolated(unsafe) public static let iOS = DesignTypography(
    fontDesign: .default,
    headingWeight: .semibold,
    bodyWeight: .regular,
    sizes: .iOSTextStyles
  )

  /// visionOS typography (HIG: heavier weights for glass contrast)
  /// Body uses medium weight, titles use bold
  nonisolated(unsafe) public static let visionOS = DesignTypography(
    fontDesign: .default,
    headingWeight: .bold,  // HIG: Titles use bold in visionOS
    bodyWeight: .medium  // HIG: Body uses medium weight in visionOS
  )

  /// Alias for backwards compatibility
  nonisolated(unsafe) public static let apple = macOS

  // Style variants
  nonisolated(unsafe) public static let rounded = DesignTypography(
    fontDesign: .rounded,
    headingWeight: .bold
  )
  nonisolated(unsafe) public static let serif = DesignTypography(
    fontDesign: .serif,
    headingWeight: .regular
  )
  nonisolated(unsafe) public static let monospaced = DesignTypography(
    fontDesign: .monospaced
  )
}

// MARK: - Spacing

/// Mutable spacing values for the design system.
/// Based on a base multiplier that varies by platform.
@Observable
public final class DesignSpacing {
  /// Base multiplier for all spacing values
  public var base: CGFloat

  // Computed spacing values
  public var none: CGFloat { 0 }
  public var xxs: CGFloat { base * 0.5 }  // 2pt macOS, 4pt iOS
  public var xs: CGFloat { base * 1 }  // 4pt macOS, 8pt iOS
  public var sm: CGFloat { base * 2 }  // 8pt macOS, 16pt iOS
  public var md: CGFloat { base * 3 }  // 12pt macOS, 24pt iOS (main margin)
  public var lg: CGFloat { base * 4 }  // 16pt macOS, 32pt iOS
  public var xl: CGFloat { base * 6 }  // 24pt macOS, 48pt iOS
  public var xxl: CGFloat { base * 8 }  // 32pt macOS, 64pt iOS
  public var xxxl: CGFloat { base * 12 }  // 48pt macOS, 96pt iOS

  /// Standard margin (16pt iOS, 12pt macOS)
  public var margin: CGFloat { md }

  /// Minimum touch target (44pt iOS, 22pt macOS, 60pt visionOS)
  public var minTouchTarget: CGFloat

  public init(base: CGFloat = 4, minTouchTarget: CGFloat = 44) {
    self.base = base
    self.minTouchTarget = minTouchTarget
  }

  public func copy() -> DesignSpacing {
    DesignSpacing(base: base, minTouchTarget: minTouchTarget)
  }
}

// MARK: - Platform-Specific Spacing Presets

extension DesignSpacing {
  /// Platform-appropriate default spacing
  nonisolated(unsafe) public static var platformDefault: DesignSpacing {
    switch ApplePlatform.current {
    case .macOS: return .macOS
    case .iOS: return .iOS
    case .iPad: return .iPad
    case .visionOS: return .visionOS
    }
  }

  /// macOS spacing (HIG: dense, 4pt base)
  nonisolated(unsafe) public static let macOS = DesignSpacing(
    base: 4,
    minTouchTarget: 22  // Mouse-based interaction
  )

  /// iOS spacing (HIG: touch-friendly, 8pt base, 16pt margins)
  nonisolated(unsafe) public static let iOS = DesignSpacing(
    base: 8,
    minTouchTarget: 44  // HIG: 44pt minimum touch target
  )

  /// iPad spacing (HIG: slightly more generous than iPhone)
  nonisolated(unsafe) public static let iPad = DesignSpacing(
    base: 8,
    minTouchTarget: 44
  )

  /// visionOS spacing (HIG: spatial UI, 60pt targets)
  nonisolated(unsafe) public static let visionOS = DesignSpacing(
    base: 10,
    minTouchTarget: 60  // HIG: 60pt minimum target for eye/hand tracking
  )

  /// Alias for backwards compatibility
  nonisolated(unsafe) public static let apple = macOS

  // Style variants
  nonisolated(unsafe) public static let compact = DesignSpacing(base: 3, minTouchTarget: 22)
  nonisolated(unsafe) public static let generous = DesignSpacing(base: 10, minTouchTarget: 44)
  nonisolated(unsafe) public static let balanced = DesignSpacing(base: 6, minTouchTarget: 44)
}

// MARK: - Corner Radius

/// Mutable corner radius values for the design system.
@Observable
public final class DesignRadius {
  /// Scale factor for all radii
  public var scale: CGFloat

  // Computed radius values
  public var none: CGFloat { 0 }
  public var xs: CGFloat { 2 * scale }
  public var sm: CGFloat { 4 * scale }
  public var md: CGFloat { 8 * scale }
  public var lg: CGFloat { 12 * scale }
  public var xl: CGFloat { 16 * scale }
  public var xxl: CGFloat { 24 * scale }
  public var full: CGFloat { 9999 }

  public init(scale: CGFloat = 1.0) {
    self.scale = scale
  }

  public func copy() -> DesignRadius {
    DesignRadius(scale: scale)
  }
}

// MARK: - Platform-Specific Radius Presets

extension DesignRadius {
  /// Platform-appropriate default radius
  nonisolated(unsafe) public static var platformDefault: DesignRadius {
    switch ApplePlatform.current {
    case .macOS: return .macOS
    case .iOS, .iPad: return .iOS
    case .visionOS: return .visionOS
    }
  }

  /// macOS radii (subtle, 6pt typical)
  nonisolated(unsafe) public static let macOS = DesignRadius(scale: 0.75)

  /// iOS radii (rounded, 10pt typical)
  nonisolated(unsafe) public static let iOS = DesignRadius(scale: 1.25)

  /// visionOS radii (larger for glass material)
  nonisolated(unsafe) public static let visionOS = DesignRadius(scale: 2.0)

  /// Alias for backwards compatibility
  nonisolated(unsafe) public static let apple = macOS

  // Style variants
  nonisolated(unsafe) public static let compact = DesignRadius(scale: 0.75)
  nonisolated(unsafe) public static let rounded = DesignRadius(scale: 1.5)
  nonisolated(unsafe) public static let subtle = DesignRadius(scale: 0.5)
}

// MARK: - Shadows

/// Mutable shadow values for the design system.
@Observable
public final class DesignShadows {
  public var intensity: CGFloat
  public var warmth: Color

  // Computed shadow values
  public var none: ShadowToken { Shadow.none }
  public var xs: ShadowToken {
    ShadowToken(color: warmth.opacity(0.04 * intensity), radius: 1, x: 0, y: 1)
  }
  public var sm: ShadowToken {
    ShadowToken(color: warmth.opacity(0.08 * intensity), radius: 2, x: 0, y: 1)
  }
  public var md: ShadowToken {
    ShadowToken(color: warmth.opacity(0.12 * intensity), radius: 4, x: 0, y: 2)
  }
  public var lg: ShadowToken {
    ShadowToken(color: warmth.opacity(0.16 * intensity), radius: 8, x: 0, y: 4)
  }
  public var xl: ShadowToken {
    ShadowToken(color: warmth.opacity(0.20 * intensity), radius: 16, x: 0, y: 8)
  }

  public init(intensity: CGFloat = 1.0, warmth: Color = .black) {
    self.intensity = intensity
    self.warmth = warmth
  }

  public func copy() -> DesignShadows {
    DesignShadows(intensity: intensity, warmth: warmth)
  }
}

// MARK: - Platform-Specific Shadow Presets

extension DesignShadows {
  /// Platform-appropriate default shadows
  nonisolated(unsafe) public static var platformDefault: DesignShadows {
    switch ApplePlatform.current {
    case .macOS: return .macOS
    case .iOS, .iPad: return .iOS
    case .visionOS: return .visionOS
    }
  }

  /// macOS shadows (subtle)
  nonisolated(unsafe) public static let macOS = DesignShadows(intensity: 0.8)

  /// iOS shadows (more prominent)
  nonisolated(unsafe) public static let iOS = DesignShadows(intensity: 1.0)

  /// visionOS shadows (depth through glass)
  nonisolated(unsafe) public static let visionOS = DesignShadows(intensity: 0.5, warmth: .white)

  /// Alias for backwards compatibility
  nonisolated(unsafe) public static let apple = macOS

  // Style variants
  nonisolated(unsafe) public static let subtle = DesignShadows(intensity: 0.7)
  nonisolated(unsafe) public static let prominent = DesignShadows(intensity: 1.3, warmth: .purple)
  nonisolated(unsafe) public static let warm = DesignShadows(
    intensity: 0.8,
    warmth: Color(red: 0.3, green: 0.2, blue: 0.1)
  )
}

// MARK: - Environment Keys

private struct DesignSystemKey: EnvironmentKey {
  nonisolated(unsafe) static var defaultValue: DesignSystem = .platformDefault
}

private struct DesignColorsKey: EnvironmentKey {
  nonisolated(unsafe) static var defaultValue: DesignColors = .platformDefault
}

private struct DesignTypographyKey: EnvironmentKey {
  nonisolated(unsafe) static var defaultValue: DesignTypography = .platformDefault
}

private struct DesignSpacingKey: EnvironmentKey {
  nonisolated(unsafe) static var defaultValue: DesignSpacing = .platformDefault
}

private struct DesignRadiusKey: EnvironmentKey {
  nonisolated(unsafe) static var defaultValue: DesignRadius = .platformDefault
}

private struct DesignShadowsKey: EnvironmentKey {
  nonisolated(unsafe) static var defaultValue: DesignShadows = .platformDefault
}

extension EnvironmentValues {
  /// Full design system access (automatically uses platform default)
  /// Use `@Environment(\.design)` in views
  public var design: DesignSystem {
    get { self[DesignSystemKey.self] }
    set {
      self[DesignSystemKey.self] = newValue
      // Also update granular keys for derived access
      self[DesignColorsKey.self] = newValue.colors
      self[DesignTypographyKey.self] = newValue.typography
      self[DesignSpacingKey.self] = newValue.spacing
      self[DesignRadiusKey.self] = newValue.radius
      self[DesignShadowsKey.self] = newValue.shadows
    }
  }

  /// Just colors
  public var designColors: DesignColors {
    get { self[DesignColorsKey.self] }
    set { self[DesignColorsKey.self] = newValue }
  }

  /// Just typography
  public var designTypography: DesignTypography {
    get { self[DesignTypographyKey.self] }
    set { self[DesignTypographyKey.self] = newValue }
  }

  /// Just spacing
  public var designSpacing: DesignSpacing {
    get { self[DesignSpacingKey.self] }
    set { self[DesignSpacingKey.self] = newValue }
  }

  /// Just corner radius
  public var designRadius: DesignRadius {
    get { self[DesignRadiusKey.self] }
    set { self[DesignRadiusKey.self] = newValue }
  }

  /// Just shadows
  public var designShadows: DesignShadows {
    get { self[DesignShadowsKey.self] }
    set { self[DesignShadowsKey.self] = newValue }
  }
}

// MARK: - Helper Types

/// Type-erased Codable value for custom properties
public enum AnyCodable: Codable, Sendable {
  case string(String)
  case int(Int)
  case double(Double)
  case bool(Bool)

  public init(_ value: String) { self = .string(value) }
  public init(_ value: Int) { self = .int(value) }
  public init(_ value: Double) { self = .double(value) }
  public init(_ value: Bool) { self = .bool(value) }

  public init(from decoder: Decoder) throws {
    let container = try decoder.singleValueContainer()
    if let string = try? container.decode(String.self) {
      self = .string(string)
    } else if let int = try? container.decode(Int.self) {
      self = .int(int)
    } else if let double = try? container.decode(Double.self) {
      self = .double(double)
    } else if let bool = try? container.decode(Bool.self) {
      self = .bool(bool)
    } else {
      self = .string("")
    }
  }

  public func encode(to encoder: Encoder) throws {
    var container = encoder.singleValueContainer()
    switch self {
    case .string(let value): try container.encode(value)
    case .int(let value): try container.encode(value)
    case .double(let value): try container.encode(value)
    case .bool(let value): try container.encode(value)
    }
  }
}

// MARK: - View Extension for Convenience

extension View {
  /// Apply a design system to this view and its descendants
  public func designSystem(_ designSystem: DesignSystem) -> some View {
    environment(\.design, designSystem)
  }
}
