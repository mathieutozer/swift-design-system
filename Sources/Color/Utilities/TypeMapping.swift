//
//  TypeMapping.swift
//  DesignSystem
//
//  Maps SwiftUI ColorScheme to the design system's InterfaceStyle.
//

import SwiftUI

public func interfaceStyleFor(_ style: ColorScheme) -> InterfaceStyle {
  switch style {
  case .dark:
    return .dark
  case .light:
    return .light
  @unknown default:
    return .unspecified
  }
}

public func schemeFor(_ style: InterfaceStyle) -> ColorScheme {
  switch style {
  case .light:
    return .light
  case .dark:
    return .dark
  case .unspecified:
    return .light
  }
}

#if os(iOS)
import UIKit
public typealias DSColor = UIColor

public func interfaceStyleFor(_ style: UIUserInterfaceStyle) -> InterfaceStyle {
  switch style {
  case .dark:
    return .dark
  case .light:
    return .light
  case .unspecified:
    return .unspecified
  @unknown default:
    return .unspecified
  }
}

#endif

#if os(macOS)

import Cocoa
public typealias DSColor = NSColor

public func interfaceStyleFor(_ style: NSAppearance.Name) -> InterfaceStyle {
  if style == NSAppearance.Name.aqua {
    return .light
  }
  return .dark

}

#endif
