//
//  Palette.swift
//  DesignSystem
//
//  Type-safe access to a set of semantic colors for a given interface style.
//

import SwiftUI

public enum InterfaceStyle {
  case light
  case dark
  case unspecified
}

/// Offers typesafe access to a `Palette` containing color defined in `Set`.
/// It is convenient for `Set` to be an enumeration of semantic color names like `MacOsColorName`. Subscript an instance of this type to return a color with the correct hue for the user interface style (light or dark).
@MainActor
public struct Palette<Set> {

  public subscript(colorName: Set) -> DSColor {
    let paletteColor = color(colorName)
    switch userInterfaceStyle {
    case .dark:
      return paletteColor.darkColor
    case .light:
      return paletteColor.lightColor
    case .unspecified:
      return paletteColor.lightColor
    }
  }

  public subscript(colorName: Set) -> PaletteColor {
    let paletteColor = color(colorName)
    switch userInterfaceStyle {
    case .dark:
      return paletteColor
    case .light:
      return paletteColor
    case .unspecified:
      return paletteColor
    }
  }

  @_disfavoredOverload
  public subscript(colorName: Set) -> Color {
    Color(self[colorName])
  }

  public var userInterfaceStyle: InterfaceStyle {
    #if os(macOS)
    return interfaceStyleFor(NSAppearance.currentDrawing().name)
    #else
    return interfaceStyleFor(UIUserInterfaceStyle.light)
    #endif
  }

  var color: (_ color: Set) -> PaletteColor

  #if os(iOS)
  public init(_ color: @escaping (_ color: Set) -> PaletteColor) {
    self.color = color
  }
  #else

  public init(_ color: @escaping (_ color: Set) -> PaletteColor) {
    self.color = color
  }
  #endif

}

public protocol ColorAccess {
  associatedtype PaletteColorType
  @MainActor static var colors: Palette<PaletteColorType> { get }
}
