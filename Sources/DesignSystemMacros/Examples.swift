//
//  Examples.swift
//  DesignSystemMacros
//
//  Example usage of design system macros.
//  This file demonstrates how to use macros to customize themes in code.
//

import DesignSystem
import SwiftUI

// MARK: - Example 1: Custom Theme with @ThemeOverride

// Create a custom theme by specifying only the values you want to change.
// The macro generates a complete `DesignSystem` with your overrides applied.
//
// Usage:
// ```swift
// @ThemeOverride(base: .apple)
// struct MyAppTheme {
//   // Just specify what you want to change
//   static let accentColor = Color.purple
//   static let accentSecondaryColor = Color.pink
//   static let spacingBase: CGFloat = 5.0
//   static let fontDesign: Font.Design = .rounded
// }
//
// // Use it:
// ContentView()
//   .designSystem(MyAppTheme.theme)
// ```
//
// Compare to manual creation (much more verbose):
// ```swift
// let myTheme = DesignSystem(
//   id: "myApp",
//   name: "My App",
//   colors: DesignColors(
//     accent: .purple,
//     accentSecondary: .pink,
//     background: Color(nsColor: .windowBackgroundColor),
//     backgroundSecondary: Color(nsColor: .underPageBackgroundColor),
//     surface: Color(nsColor: .controlBackgroundColor),
//     surfaceSecondary: Color(nsColor: .textBackgroundColor),
//     textPrimary: Color(nsColor: .labelColor),
//     textSecondary: Color(nsColor: .secondaryLabelColor),
//     textTertiary: Color(nsColor: .tertiaryLabelColor),
//     textQuaternary: Color(nsColor: .quaternaryLabelColor),
//     selection: Color(nsColor: .selectedContentBackgroundColor),
//     hover: Color(nsColor: .unemphasizedSelectedContentBackgroundColor),
//     separator: Color(nsColor: .separatorColor),
//     border: Color(nsColor: .separatorColor),
//     success: Color(nsColor: .systemGreen),
//     warning: Color(nsColor: .systemOrange),
//     error: Color(nsColor: .systemRed),
//     info: Color(nsColor: .systemBlue)
//   ),
//   typography: DesignTypography(fontDesign: .rounded),
//   spacing: DesignSpacing(base: 5.0),
//   radius: DesignRadius(scale: 1.0),
//   shadows: DesignShadows()
// )
// ```

// MARK: - Example 2: Custom Semantic Tokens with @DesignTokens

// Add app-specific semantic tokens to design system types.
// These computed properties map to existing tokens, ensuring consistency.
//
// Usage:
// ```swift
// @DesignTokens
// extension DesignColors {
//   // Primary brand color for key UI elements
//   var brandPrimary: Color { accent }
//
//   // Secondary brand color for supporting elements
//   var brandSecondary: Color { accentSecondary }
//
//   // Background color for card components
//   var cardBackground: Color { surface }
//
//   // Text color for card titles
//   var cardTitle: Color { textPrimary }
//
//   // Text color for card subtitles
//   var cardSubtitle: Color { textSecondary }
// }
//
// // Use in views:
// struct CardView: View {
//   @Environment(\.designColors) var colors
//
//   var body: some View {
//     VStack(alignment: .leading, spacing: 8) {
//       Text("Title")
//         .foregroundStyle(colors.cardTitle)
//       Text("Subtitle")
//         .foregroundStyle(colors.cardSubtitle)
//     }
//     .padding()
//     .background(colors.cardBackground)
//   }
// }
// ```

// MARK: - Example 3: Combining Both Approaches

// For maximum flexibility, combine theme overrides with custom tokens.
//
// ```swift
// // 1. Define your custom theme
// @ThemeOverride(base: .apple)
// struct BrandTheme {
//   static let accentColor = Color(hex: "#6B4EFF")  // Your brand purple
//   static let accentSecondaryColor = Color(hex: "#FF4E8C")
//   static let fontDesign: Font.Design = .rounded
// }
//
// // 2. Add semantic tokens for your app
// @DesignTokens
// extension DesignColors {
//   var primaryAction: Color { accent }
//   var secondaryAction: Color { accentSecondary }
//   var destructiveAction: Color { error }
// }
//
// // 3. Use in your app
// @main
// struct MyApp: App {
//   var body: some Scene {
//     WindowGroup {
//       ContentView()
//         .designSystem(BrandTheme.theme)
//     }
//   }
// }
// ```

// MARK: - Example 4: Multiple Themes

// Define multiple themes for different contexts or user preferences.
//
// ```swift
// @ThemeOverride(base: .apple)
// struct LightTheme {
//   static let accentColor = Color.blue
// }
//
// @ThemeOverride(base: .apple)
// struct DarkProTheme {
//   static let accentColor = Color.orange
//   static let shadowIntensity: CGFloat = 0.5
// }
//
// @ThemeOverride(base: .compact)
// struct CompactProTheme {
//   static let accentColor = Color.green
//   static let spacingBase: CGFloat = 3.0
// }
//
// // Theme picker in settings
// enum AppTheme: String, CaseIterable {
//   case light, darkPro, compactPro
//
//   var designSystem: DesignSystem {
//     switch self {
//     case .light: return LightTheme.theme
//     case .darkPro: return DarkProTheme.theme
//     case .compactPro: return CompactProTheme.theme
//     }
//   }
// }
// ```
