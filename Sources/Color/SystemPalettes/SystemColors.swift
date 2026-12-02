//
//  SystemColors.swift
//  DesignSystem
//
//  System semantic colors and default palette conformances.
//

#if os(iOS)
import UIKit
#else
import Cocoa
#endif

/// Types conforming to `SystemSemanticColors` automatically get `PaletteColor`s for system
/// colors. Override them in your own types to customize styles on a per-theme basis.
public protocol SystemSemanticColors {
  var systemGray: PaletteColor { get }
  var systemGray2: PaletteColor { get }
  var systemGray3: PaletteColor { get }
  var systemGray4: PaletteColor { get }
  var systemGray5: PaletteColor { get }
}

/// Default implementations provide the system palette with automatic dark-mode support.
/// Override or extend these in your own conforming types to customize per theme.
extension SystemSemanticColors {
  public var systemGray: PaletteColor {
    DSColor.systemGray.paletteColor
  }

  public var systemGray2: PaletteColor {
    #if os(iOS)
    return DSColor.systemGray2.paletteColor
    #else
    return systemGray
    #endif
  }

  public var systemGray3: PaletteColor {
    #if os(iOS)
    return DSColor.systemGray3.paletteColor
    #else
    return systemGray
    #endif
  }

  public var systemGray4: PaletteColor {
    #if os(iOS)
    return DSColor.systemGray4.paletteColor
    #else
    return systemGray
    #endif
  }

  public var systemGray5: PaletteColor {
    #if os(iOS)
    return DSColor.systemGray5.paletteColor
    #else
    return systemGray
    #endif
  }
}

extension DSColor {
  fileprivate var paletteColor: PaletteColor {
    #if os(iOS)
    let color = PaletteColor.Hex(self.hex(), alpha: CIColor(color: self).alpha)
    #else
    let color = PaletteColor.Hex(self.hex(), alpha: CIColor(color: self)?.alpha ?? 1.0)
    #endif
    return .init(
      name: "System Color",
      usedFor:
        "Provided by the OS and can't be modified. Already returns the correct color for light or dark mode",
      light: color, dark: color)
  }
}
