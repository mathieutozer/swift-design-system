//
//  Shadow.swift
//  DesignSystem
//
//  Shadow tokens for consistent elevation and depth
//

import SwiftUI

/// Shadow tokens for creating consistent elevation hierarchy.
///
/// Shadows indicate elevation and help establish visual hierarchy.
/// Based on Material Design principles adapted for macOS aesthetics.
///
/// Usage:
/// ```swift
/// .shadow(shadow: ds.shadows.sm)
/// // or manually:
/// .shadow(color: ds.shadows.sm.color, radius: ds.shadows.sm.radius,
///         x: ds.shadows.sm.x, y: ds.shadows.sm.y)
/// ```
public struct ShadowToken: Sendable {
  public let color: Color
  public let radius: CGFloat
  public let x: CGFloat
  public let y: CGFloat

  public init(color: Color, radius: CGFloat, x: CGFloat, y: CGFloat) {
    self.color = color
    self.radius = radius
    self.x = x
    self.y = y
  }
}

public enum Shadow {
  /// No shadow
  public static let none = ShadowToken(
    color: .clear,
    radius: 0,
    x: 0,
    y: 0
  )

  /// Subtle shadow for slight elevation (1dp)
  /// Use for: Cards at rest, subtle depth
  public static let extraSmall = ShadowToken(
    color: Color.black.opacity(0.04),
    radius: 1,
    x: 0,
    y: 1
  )

  /// Small shadow (2dp)
  /// Use for: Buttons, input fields, resting cards
  public static let small = ShadowToken(
    color: Color.black.opacity(0.08),
    radius: 2,
    x: 0,
    y: 1
  )

  /// Medium shadow (4dp)
  /// Use for: Popovers, dropdown menus, hover states
  public static let medium = ShadowToken(
    color: Color.black.opacity(0.12),
    radius: 4,
    x: 0,
    y: 2
  )

  /// Large shadow (8dp)
  /// Use for: Modal dialogs, sheets, drawers
  public static let large = ShadowToken(
    color: Color.black.opacity(0.16),
    radius: 8,
    x: 0,
    y: 4
  )

  /// Extra large shadow (16dp)
  /// Use for: Floating elements, drag previews
  public static let extraLarge = ShadowToken(
    color: Color.black.opacity(0.20),
    radius: 16,
    x: 0,
    y: 8
  )

  /// All shadow values for iteration
  public static let allValues:
    [(name: String, token: ShadowToken, tokenName: String, usage: String)] = [
      ("None", none, ".none", "No elevation"),
      ("Extra Small", extraSmall, ".extraSmall", "Subtle depth"),
      ("Small", small, ".small", "Buttons, cards at rest"),
      ("Medium", medium, ".medium", "Popovers, menus"),
      ("Large", large, ".large", "Modals, sheets"),
      ("Extra Large", extraLarge, ".extraLarge", "Floating elements"),
    ]
}

// MARK: - View Extension

extension View {
  /// Apply a shadow token to this view.
  ///
  /// Usage:
  /// ```swift
  /// Text("Hello")
  ///   .shadow(shadow: ds.shadows.md)
  /// ```
  public func shadow(shadow: ShadowToken) -> some View {
    self.shadow(
      color: shadow.color,
      radius: shadow.radius,
      x: shadow.x,
      y: shadow.y
    )
  }
}
