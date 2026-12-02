//
//  PaletteColor.swift
//  DesignSystem
//
//  A color in a theme system, carrying light and dark interface variants.
//

import SwiftUI

/// Represents a color in a theme system, for both light and dark mode interface styles.
public struct PaletteColor: Codable, Equatable, Identifiable, Sendable {

  public var id: String {
    "\(name)-\(usedFor)-\(name)-\(light.hex)-\(dark?.hex ?? "")"
  }

  public struct Hex: Codable, Equatable, Sendable {
    public let hex: String
    public let alpha: CGFloat
    public init(_ hex: String, alpha: CGFloat = 1.0) {
      self.alpha = alpha
      self.hex = hex
    }
  }
  public var name: String
  public var usedFor: String
  private var light: Hex
  private var dark: Hex?

  public init(name: String, usedFor: String, light: Hex, dark: Hex?) {
    self.name = name
    self.light = light
    self.dark = dark
    self.usedFor = usedFor
  }
}

extension PaletteColor {

  func info(_ style: InterfaceStyle) -> String {
    switch style {
    case .dark:
      return "\(dark?.hex ?? "None"), \(dark?.alpha ?? 0)"
    case .light:
      return "\(light.hex), \(light.alpha)"
    case .unspecified:
      return ""
    }
  }

  #if os(iOS)
  public func colorForInternal(_ style: InterfaceStyle) -> DSColor {
    switch style {
    case .dark:
      return darkColor
    case .light:
      return lightColor
    case .unspecified:
      return .purple
    }
  }

  public func color(_ style: InterfaceStyle) -> DSColor {
    switch style {
    case .dark:
      return darkColor
    case .light:
      return lightColor
    case .unspecified:
      return .purple
    }
  }

  public func color(_ style: UIUserInterfaceStyle) -> DSColor {
    let internalStyle = interfaceStyleFor(style)
    switch internalStyle {
    case .dark:
      return darkColor
    case .light:
      return lightColor
    case .unspecified:
      return .purple
    }
  }

  #else
  public func color(_ style: NSAppearance.Name) -> DSColor {
    let internalStyle = interfaceStyleFor(style)
    switch internalStyle {
    case .dark:
      return darkColor
    case .light:
      return lightColor
    case .unspecified:
      return .purple
    }
  }

  public func color(_ style: InterfaceStyle) -> DSColor {
    //      let internalStyle = interfaceStyleFor(style)
    switch style {
    case .dark:
      return darkColor
    case .light:
      return lightColor
    case .unspecified:
      return .purple
    }
  }

  #endif
}

extension PaletteColor {
  public init(
    _ name: String,
    _ usedFor: String,
    _ light: String,
    _ dark: String
  ) {
    self.init(
      name: name,
      usedFor: usedFor,
      light: .init(light),
      dark: .init(dark)
    )
  }

  public init(
    _ name: String,
    _ usedFor: String,
    _ light: String,
    _ lightAlpha: CGFloat,
    _ dark: String,
    _ darkAlpha: CGFloat
  ) {
    self.init(
      name: name,
      usedFor: usedFor,
      light: .init(light, alpha: lightAlpha),
      dark: .init(
        dark, alpha: darkAlpha
      )
    )
  }
}

extension PaletteColor.Hex: ExpressibleByStringLiteral {
  public init(stringLiteral value: String) {
    self.init(value)
  }
}

extension PaletteColor: ExpressibleByStringLiteral {
  public init(stringLiteral value: String) {
    let values = value.components(separatedBy: ", ")
    let name = String(values[0])
    let usedFor = String(values[1])
    let light = String(values[2])
    if values.count == 4 {
      let dark = String(values[3])
      self = .init(name, usedFor, light, dark)
    } else {
      let lightAlpha = Float(values[3])!
      let dark = String(values[4])
      let darkAlpha = Float(values[5])!

      self.init(name, usedFor, light, CGFloat(lightAlpha), dark, CGFloat(darkAlpha))
    }
  }
}

extension PaletteColor {
  var lightColor: DSColor {
    DSColor(hexString: light.hex).withAlphaComponent(CGFloat(Float(light.alpha)))
  }

  var darkColor: DSColor {
    DSColor(hexString: dark?.hex ?? "FFFFFF").withAlphaComponent(
      CGFloat(Float(dark?.alpha ?? 1.0)))
  }
}
