//
//  SemanticColors.swift
//  DesignSystem
//
//  Semantic color tokens for consistent UI communication
//

import SwiftUI

#if os(macOS)
import AppKit
#else
import UIKit
#endif

/// Semantic colors for communicating meaning in UI.
///
/// These colors convey specific meanings and should be used consistently:
/// - Success: Positive outcomes, completion, confirmation
/// - Warning: Caution, potential issues, requires attention
/// - Error: Problems, destructive actions, failures
/// - Info: Informational, neutral important content
///
/// All colors support light and dark mode automatically when using
/// the platform's semantic colors.
public enum SemanticColor {

  // MARK: - Success

  /// Success foreground color (text, icons)
  public static var successForeground: Color {
    #if os(macOS)
    Color(nsColor: .systemGreen)
    #else
    Color(uiColor: .systemGreen)
    #endif
  }

  /// Success background color (fills, badges)
  public static var successBackground: Color {
    successForeground.opacity(0.15)
  }

  /// Success border color
  public static var successBorder: Color {
    successForeground.opacity(0.3)
  }

  // MARK: - Warning

  /// Warning foreground color (text, icons)
  public static var warningForeground: Color {
    #if os(macOS)
    Color(nsColor: .systemOrange)
    #else
    Color(uiColor: .systemOrange)
    #endif
  }

  /// Warning background color (fills, badges)
  public static var warningBackground: Color {
    warningForeground.opacity(0.15)
  }

  /// Warning border color
  public static var warningBorder: Color {
    warningForeground.opacity(0.3)
  }

  // MARK: - Error

  /// Error foreground color (text, icons)
  public static var errorForeground: Color {
    #if os(macOS)
    Color(nsColor: .systemRed)
    #else
    Color(uiColor: .systemRed)
    #endif
  }

  /// Error background color (fills, badges)
  public static var errorBackground: Color {
    errorForeground.opacity(0.15)
  }

  /// Error border color
  public static var errorBorder: Color {
    errorForeground.opacity(0.3)
  }

  // MARK: - Info

  /// Info foreground color (text, icons)
  public static var infoForeground: Color {
    #if os(macOS)
    Color(nsColor: .systemBlue)
    #else
    Color(uiColor: .systemBlue)
    #endif
  }

  /// Info background color (fills, badges)
  public static var infoBackground: Color {
    infoForeground.opacity(0.15)
  }

  /// Info border color
  public static var infoBorder: Color {
    infoForeground.opacity(0.3)
  }

  // MARK: - Neutral

  /// Neutral foreground color (text, icons)
  public static var neutralForeground: Color {
    #if os(macOS)
    Color(nsColor: .systemGray)
    #else
    Color(uiColor: .systemGray)
    #endif
  }

  /// Neutral background color (fills, badges)
  public static var neutralBackground: Color {
    neutralForeground.opacity(0.15)
  }

  /// Neutral border color
  public static var neutralBorder: Color {
    neutralForeground.opacity(0.3)
  }

  // MARK: - All Values

  /// Semantic color categories for iteration
  public enum Category: String, CaseIterable, Identifiable {
    case success = "Success"
    case warning = "Warning"
    case error = "Error"
    case info = "Info"
    case neutral = "Neutral"

    public var id: String { rawValue }

    public var foreground: Color {
      switch self {
      case .success: return SemanticColor.successForeground
      case .warning: return SemanticColor.warningForeground
      case .error: return SemanticColor.errorForeground
      case .info: return SemanticColor.infoForeground
      case .neutral: return SemanticColor.neutralForeground
      }
    }

    public var background: Color {
      switch self {
      case .success: return SemanticColor.successBackground
      case .warning: return SemanticColor.warningBackground
      case .error: return SemanticColor.errorBackground
      case .info: return SemanticColor.infoBackground
      case .neutral: return SemanticColor.neutralBackground
      }
    }

    public var border: Color {
      switch self {
      case .success: return SemanticColor.successBorder
      case .warning: return SemanticColor.warningBorder
      case .error: return SemanticColor.errorBorder
      case .info: return SemanticColor.infoBorder
      case .neutral: return SemanticColor.neutralBorder
      }
    }

    public var icon: String {
      switch self {
      case .success: return "checkmark.circle.fill"
      case .warning: return "exclamationmark.triangle.fill"
      case .error: return "xmark.circle.fill"
      case .info: return "info.circle.fill"
      case .neutral: return "circle.fill"
      }
    }

    public var description: String {
      switch self {
      case .success: return "Positive outcomes, completion"
      case .warning: return "Caution, requires attention"
      case .error: return "Problems, destructive actions"
      case .info: return "Informational content"
      case .neutral: return "Neutral, secondary"
      }
    }
  }
}
