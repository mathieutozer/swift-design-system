//
//  CornerRadius.swift
//  DesignSystem
//
//  Corner radius tokens following Apple HIG recommendations
//

import Foundation

/// Corner radius tokens based on Apple Human Interface Guidelines.
///
/// macOS uses rounded rectangles extensively. These tokens provide consistent
/// corner radii across the app, from subtle rounding to pill shapes.
///
/// Usage:
/// ```swift
/// RoundedRectangle(cornerRadius: CornerRadius.medium)
/// .clipShape(RoundedRectangle(cornerRadius: CornerRadius.large))
/// ```
public enum CornerRadius {
  /// No corner radius (0pt)
  /// Use for: Sharp-cornered elements, dividers
  public static let none: CGFloat = 0

  /// Extra small corner radius (2pt)
  /// Use for: Subtle rounding on small elements
  public static let extraSmall: CGFloat = 2

  /// Small corner radius (4pt)
  /// Use for: Tags, badges, inline controls
  public static let small: CGFloat = 4

  /// Medium corner radius (8pt)
  /// Use for: Cards, input fields, small buttons
  public static let medium: CGFloat = 8

  /// Large corner radius (12pt)
  /// Use for: Modal sheets, large cards, panels
  public static let large: CGFloat = 12

  /// Extra large corner radius (16pt)
  /// Use for: Hero cards, prominent UI elements
  public static let extraLarge: CGFloat = 16

  /// Full corner radius (9999pt)
  /// Use for: Pills, circular buttons, capsule shapes
  /// Note: Use with `.clipShape(Capsule())` for true pills
  public static let full: CGFloat = 9999

  /// All corner radius values for iteration
  public static let allValues: [(name: String, value: CGFloat, token: String, usage: String)] = [
    ("None", none, ".none", "Sharp corners, dividers"),
    ("Extra Small", extraSmall, ".extraSmall", "Subtle rounding"),
    ("Small", small, ".small", "Tags, badges"),
    ("Medium", medium, ".medium", "Cards, inputs"),
    ("Large", large, ".large", "Modals, panels"),
    ("Extra Large", extraLarge, ".extraLarge", "Hero elements"),
    ("Full", full, ".full", "Pills, capsules"),
  ]
}

/// Continuous corner radius matching Apple's squircle style.
///
/// macOS uses a continuous corner curve (also known as "squircle") that
/// provides a smoother appearance than standard rounded rectangles.
///
/// Usage:
/// ```swift
/// .clipShape(RoundedRectangle(cornerRadius: CornerRadius.large, style: .continuous))
/// ```
public enum CornerStyle {
  /// Standard circular corner curve
  case circular
  /// Continuous "squircle" curve (Apple's preferred style)
  case continuous
}
