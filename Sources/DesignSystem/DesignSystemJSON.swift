//
//  DesignSystemJSON.swift
//  DesignSystem
//
//  JSON serialization for design system themes.
//  Allows exporting themes for sharing and importing from files.
//

import SwiftUI

#if canImport(UIKit)
import UIKit
#endif

// MARK: - Codable Color

/// A codable representation of a Color, optionally with separate dark mode values.
///
/// When `darkRed`/`darkGreen`/`darkBlue`/`darkOpacity` are present, the color
/// is adaptive — it resolves to different values in light vs dark appearance.
/// Old JSON without dark fields decodes normally (backward compatible).
public struct CodableColor: Codable, Sendable {
  public let red: Double
  public let green: Double
  public let blue: Double
  public let opacity: Double

  // Optional dark mode variant (nil = same as light)
  public var darkRed: Double?
  public var darkGreen: Double?
  public var darkBlue: Double?
  public var darkOpacity: Double?

  /// Whether this color has a separate dark mode variant.
  public var hasDarkVariant: Bool {
    darkRed != nil
  }

  public init(red: Double, green: Double, blue: Double, opacity: Double = 1.0) {
    self.red = red
    self.green = green
    self.blue = blue
    self.opacity = opacity
  }

  /// Initialize with explicit light and dark values.
  public init(
    lightRed: Double, lightGreen: Double, lightBlue: Double, lightOpacity: Double = 1.0,
    darkRed: Double, darkGreen: Double, darkBlue: Double, darkOpacity: Double = 1.0
  ) {
    self.red = lightRed
    self.green = lightGreen
    self.blue = lightBlue
    self.opacity = lightOpacity
    self.darkRed = darkRed
    self.darkGreen = darkGreen
    self.darkBlue = darkBlue
    self.darkOpacity = darkOpacity
  }

  /// Initialize from a SwiftUI Color, resolving in the current appearance.
  public init(_ color: Color) {
    #if os(macOS)
    let nsColor = NSColor(color)
    let converted = nsColor.usingColorSpace(.deviceRGB) ?? nsColor
    self.red = Double(converted.redComponent)
    self.green = Double(converted.greenComponent)
    self.blue = Double(converted.blueComponent)
    self.opacity = Double(converted.alphaComponent)
    #elseif os(iOS) || os(visionOS)
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    UIColor(color).getRed(&r, green: &g, blue: &b, alpha: &a)
    self.red = Double(r)
    self.green = Double(g)
    self.blue = Double(b)
    self.opacity = Double(a)
    #else
    self.red = 0
    self.green = 0
    self.blue = 0
    self.opacity = 1
    #endif
  }

  /// Initialize from a SwiftUI Color, resolving both light and dark appearances.
  #if os(macOS)
  public init(resolving color: Color) {
    let nsColor = NSColor(color)

    // Resolve light
    var lr: CGFloat = 0
    var lg: CGFloat = 0
    var lb: CGFloat = 0
    var la: CGFloat = 0
    NSAppearance(named: .aqua)?.performAsCurrentDrawingAppearance {
      let resolved = nsColor.usingColorSpace(.deviceRGB) ?? nsColor
      resolved.getRed(&lr, green: &lg, blue: &lb, alpha: &la)
    }
    self.red = Double(lr)
    self.green = Double(lg)
    self.blue = Double(lb)
    self.opacity = Double(la)

    // Resolve dark
    var dr: CGFloat = 0
    var dg: CGFloat = 0
    var db: CGFloat = 0
    var da: CGFloat = 0
    NSAppearance(named: .darkAqua)?.performAsCurrentDrawingAppearance {
      let resolved = nsColor.usingColorSpace(.deviceRGB) ?? nsColor
      resolved.getRed(&dr, green: &dg, blue: &db, alpha: &da)
    }
    self.darkRed = Double(dr)
    self.darkGreen = Double(dg)
    self.darkBlue = Double(db)
    self.darkOpacity = Double(da)
  }
  #endif

  /// The light mode color.
  public var lightColor: Color {
    Color(red: red, green: green, blue: blue, opacity: opacity)
  }

  /// The dark mode color (falls back to light if no dark variant).
  public var darkColor: Color {
    guard let dr = darkRed, let dg = darkGreen, let db = darkBlue else {
      return lightColor
    }
    return Color(red: dr, green: dg, blue: db, opacity: darkOpacity ?? 1.0)
  }

  /// Returns an adaptive color that switches between light and dark automatically.
  /// If no dark variant is set, returns a static color.
  public var color: Color {
    guard hasDarkVariant else { return lightColor }
    return DesignColors.adaptiveColor(light: lightColor, dark: darkColor)
  }

  /// Hex string representation (light mode)
  public var hex: String {
    let r = Int(red * 255)
    let g = Int(green * 255)
    let b = Int(blue * 255)
    if opacity < 1.0 {
      let a = Int(opacity * 255)
      return String(format: "#%02X%02X%02X%02X", r, g, b, a)
    }
    return String(format: "#%02X%02X%02X", r, g, b)
  }

  /// Initialize from hex string
  public init?(hex: String) {
    var hexSanitized = hex.trimmingCharacters(in: .whitespacesAndNewlines)
    hexSanitized = hexSanitized.replacingOccurrences(of: "#", with: "")

    var rgb: UInt64 = 0
    guard Scanner(string: hexSanitized).scanHexInt64(&rgb) else { return nil }

    switch hexSanitized.count {
    case 6:
      self.red = Double((rgb & 0xFF0000) >> 16) / 255.0
      self.green = Double((rgb & 0x00FF00) >> 8) / 255.0
      self.blue = Double(rgb & 0x0000FF) / 255.0
      self.opacity = 1.0
    case 8:
      self.red = Double((rgb & 0xFF00_0000) >> 24) / 255.0
      self.green = Double((rgb & 0x00FF_0000) >> 16) / 255.0
      self.blue = Double((rgb & 0x0000_FF00) >> 8) / 255.0
      self.opacity = Double(rgb & 0x0000_00FF) / 255.0
    default:
      return nil
    }
  }
}

// MARK: - Codable Design System

/// JSON-serializable representation of a design system
public struct DesignSystemData: Codable, Sendable {
  public var id: String
  public var name: String
  public var colors: ColorsData
  public var typography: TypographyData
  public var spacing: SpacingData
  public var radius: RadiusData
  public var shadows: ShadowsData

  public struct ColorsData: Codable, Sendable {
    public var accent: CodableColor
    public var accentSecondary: CodableColor
    public var background: CodableColor
    public var backgroundSecondary: CodableColor
    public var surface: CodableColor
    public var surfaceSecondary: CodableColor
    public var textPrimary: CodableColor
    public var textSecondary: CodableColor
    public var textTertiary: CodableColor
    public var textQuaternary: CodableColor
    public var selection: CodableColor
    public var hover: CodableColor
    public var separator: CodableColor
    public var border: CodableColor
    public var success: CodableColor
    public var warning: CodableColor
    public var error: CodableColor
    public var info: CodableColor
    public var custom: [String: CodableColor]?
  }

  public struct TypographyData: Codable, Sendable {
    public var fontDesign: String  // "default", "rounded", "serif", "monospaced"
    public var headingWeight: String  // "regular", "medium", "semibold", "bold"
    public var scale: Double
    public var styleOverrides: [String: FontStyleOverrideData]?
    /// `TypographySizes` raw value. Absent in older themes, which read as macOS sizes.
    public var sizes: String?
  }

  /// JSON-serializable per-style font override.
  public struct FontStyleOverrideData: Codable, Sendable {
    public var fontName: String?
    public var size: Double?
    public var weight: String?
  }

  public struct SpacingData: Codable, Sendable {
    public var base: Double
  }

  public struct RadiusData: Codable, Sendable {
    public var scale: Double
  }

  public struct ShadowsData: Codable, Sendable {
    public var intensity: Double
    public var warmth: CodableColor
  }
}

// MARK: - Conversion Extensions

extension DesignSystem {
  /// Encode a Color, resolving both light and dark variants on macOS.
  static func encodeColor(_ color: Color) -> CodableColor {
    #if os(macOS)
    CodableColor(resolving: color)
    #else
    CodableColor(color)
    #endif
  }

  /// Export to JSON-serializable data
  @MainActor
  public func toData() -> DesignSystemData {
    DesignSystemData(
      id: id,
      name: name,
      colors: DesignSystemData.ColorsData(
        accent: Self.encodeColor(colors.accent),
        accentSecondary: Self.encodeColor(colors.accentSecondary),
        background: Self.encodeColor(colors.background),
        backgroundSecondary: Self.encodeColor(colors.backgroundSecondary),
        surface: Self.encodeColor(colors.surface),
        surfaceSecondary: Self.encodeColor(colors.surfaceSecondary),
        textPrimary: Self.encodeColor(colors.textPrimary),
        textSecondary: Self.encodeColor(colors.textSecondary),
        textTertiary: Self.encodeColor(colors.textTertiary),
        textQuaternary: Self.encodeColor(colors.textQuaternary),
        selection: Self.encodeColor(colors.selection),
        hover: Self.encodeColor(colors.hover),
        separator: Self.encodeColor(colors.separator),
        border: Self.encodeColor(colors.border),
        success: Self.encodeColor(colors.success),
        warning: Self.encodeColor(colors.warning),
        error: Self.encodeColor(colors.error),
        info: Self.encodeColor(colors.info),
        custom: colors.custom.isEmpty ? nil : colors.custom.mapValues { Self.encodeColor($0) }
      ),
      typography: DesignSystemData.TypographyData(
        fontDesign: fontDesignString(typography.fontDesign),
        headingWeight: fontWeightString(typography.headingWeight),
        scale: typography.scale,
        styleOverrides: typography.styleOverrides.isEmpty
          ? nil
          : typography.styleOverrides.reduce(into: [:]) { result, pair in
            result[pair.key.rawValue] = DesignSystemData.FontStyleOverrideData(
              fontName: pair.value.fontName,
              size: pair.value.size.map { Double($0) },
              weight: pair.value.weight.map { fontWeightString($0) }
            )
          },
        sizes: typography.sizes.rawValue
      ),
      spacing: DesignSystemData.SpacingData(base: spacing.base),
      radius: DesignSystemData.RadiusData(scale: radius.scale),
      shadows: DesignSystemData.ShadowsData(
        intensity: shadows.intensity,
        warmth: CodableColor(shadows.warmth)
      )
    )
  }

  /// Export to JSON string
  @MainActor
  public func toJSON(prettyPrinted: Bool = true) -> String? {
    let encoder = JSONEncoder()
    if prettyPrinted {
      encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    }
    guard let data = try? encoder.encode(toData()) else { return nil }
    return String(data: data, encoding: .utf8)
  }

  /// Create from JSON-serializable data
  @MainActor
  public static func from(data: DesignSystemData) -> DesignSystem {
    let colors = DesignColors(
      accent: data.colors.accent.color,
      accentSecondary: data.colors.accentSecondary.color,
      background: data.colors.background.color,
      backgroundSecondary: data.colors.backgroundSecondary.color,
      surface: data.colors.surface.color,
      surfaceSecondary: data.colors.surfaceSecondary.color,
      textPrimary: data.colors.textPrimary.color,
      textSecondary: data.colors.textSecondary.color,
      textTertiary: data.colors.textTertiary.color,
      textQuaternary: data.colors.textQuaternary.color,
      selection: data.colors.selection.color,
      hover: data.colors.hover.color,
      separator: data.colors.separator.color,
      border: data.colors.border.color,
      success: data.colors.success.color,
      warning: data.colors.warning.color,
      error: data.colors.error.color,
      info: data.colors.info.color
    )

    if let customColors = data.colors.custom {
      for (key, value) in customColors {
        colors.custom[key] = value.color
      }
    }

    let typography = DesignTypography(
      fontDesign: fontDesignFrom(string: data.typography.fontDesign),
      headingWeight: fontWeightFrom(string: data.typography.headingWeight),
      scale: data.typography.scale,
      sizes: data.typography.sizes.flatMap(TypographySizes.init(rawValue:)) ?? .macOS
    )

    // Restore per-style overrides if present
    if let overrides = data.typography.styleOverrides {
      for (key, value) in overrides {
        guard let style = TypographyStyle(rawValue: key) else { continue }
        typography.styleOverrides[style] = FontStyleOverride(
          fontName: value.fontName,
          size: value.size.map { CGFloat($0) },
          weight: value.weight.map { fontWeightFrom(string: $0) }
        )
      }
    }

    return DesignSystem(
      id: data.id,
      name: data.name,
      colors: colors,
      typography: typography,
      spacing: DesignSpacing(base: data.spacing.base),
      radius: DesignRadius(scale: data.radius.scale),
      shadows: DesignShadows(
        intensity: data.shadows.intensity,
        warmth: data.shadows.warmth.color
      )
    )
  }

  /// Create from JSON string
  @MainActor
  public static func from(json: String) -> DesignSystem? {
    guard let jsonData = json.data(using: .utf8),
      let data = try? JSONDecoder().decode(DesignSystemData.self, from: jsonData)
    else { return nil }
    return from(data: data)
  }

  /// Load from JSON file URL
  @MainActor
  public static func load(from url: URL) throws -> DesignSystem {
    let data = try Data(contentsOf: url)
    let decoded = try JSONDecoder().decode(DesignSystemData.self, from: data)
    return from(data: decoded)
  }

  /// Save to JSON file URL
  @MainActor
  public func save(to url: URL) throws {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    let data = try encoder.encode(toData())
    try data.write(to: url)
  }
}

// MARK: - String Conversion Helpers

private func fontDesignString(_ design: Font.Design) -> String {
  switch design {
  case .default: return "default"
  case .rounded: return "rounded"
  case .serif: return "serif"
  case .monospaced: return "monospaced"
  @unknown default: return "default"
  }
}

private func fontDesignFrom(string: String) -> Font.Design {
  switch string {
  case "rounded": return .rounded
  case "serif": return .serif
  case "monospaced": return .monospaced
  default: return .default
  }
}

private func fontWeightString(_ weight: Font.Weight) -> String {
  switch weight {
  case .ultraLight: return "ultraLight"
  case .thin: return "thin"
  case .light: return "light"
  case .regular: return "regular"
  case .medium: return "medium"
  case .semibold: return "semibold"
  case .bold: return "bold"
  case .heavy: return "heavy"
  case .black: return "black"
  default: return "regular"
  }
}

private func fontWeightFrom(string: String) -> Font.Weight {
  switch string {
  case "ultraLight": return .ultraLight
  case "thin": return .thin
  case "light": return .light
  case "regular": return .regular
  case "medium": return .medium
  case "semibold": return .semibold
  case "bold": return .bold
  case "heavy": return .heavy
  case "black": return .black
  default: return .regular
  }
}
