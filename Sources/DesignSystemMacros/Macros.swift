//
//  Macros.swift
//  DesignSystemMacros
//
//  Public macro declarations for the design system.
//
//  These macros help reduce boilerplate when:
//  - Creating custom themes with overrides
//  - Adding semantic tokens to design system types
//

import DesignSystem
import SwiftUI

// MARK: - Theme Override Macro

/// Creates a design system theme by applying overrides to a base theme.
///
/// Use this macro to create custom themes with minimal boilerplate. Simply declare
/// the values you want to change, and the macro generates a complete `DesignSystem`.
///
/// ## Usage
///
/// ```swift
/// import DesignSystemMacros
///
/// @ThemeOverride(base: .platformDefault)
/// struct MyAppTheme {
///   // Color overrides
///   static let accentColor = Color.purple
///   static let accentSecondaryColor = Color.pink
///
///   // Spacing overrides
///   static let spacingBase: CGFloat = 5.0
///
///   // Typography overrides
///   static let fontDesign: Font.Design = .rounded
///   static let headingWeight: Font.Weight = .bold
///   static let bodyWeight: Font.Weight = .medium
/// }
///
/// // Use the generated theme:
/// ContentView()
///   .designSystem(MyAppTheme.theme)
/// ```
///
/// ## Available Base Themes
///
/// ### Platform-Specific (recommended)
/// - `.platformDefault` - Automatically uses the right theme for the current platform
/// - `.macOS` - macOS HIG defaults (4pt base spacing, dense UI)
/// - `.iOS` - iOS HIG defaults (8pt base spacing, 44pt touch targets)
/// - `.iPad` - iPad HIG defaults (same as iOS with slightly more generous spacing)
/// - `.visionOS` - visionOS HIG defaults (60pt targets, heavier font weights)
///
/// ### Style Variants
/// - `.apple` - Alias for `.macOS`
/// - `.compact` - Dense UI with reduced spacing
/// - `.vibrant` - Bold purple/pink color scheme
/// - `.editorial` - Warm colors with serif typography
///
/// ## Available Override Properties
///
/// ### Colors (use `Color` type)
/// - `accentColor` / `accent`
/// - `accentSecondaryColor` / `accentSecondary`
/// - `backgroundColor` / `background`
/// - `backgroundSecondaryColor` / `backgroundSecondary`
/// - `surfaceColor` / `surface`
/// - `surfaceSecondaryColor` / `surfaceSecondary`
/// - `textPrimaryColor` / `textPrimary`
/// - `textSecondaryColor` / `textSecondary`
/// - `textTertiaryColor` / `textTertiary`
/// - `textQuaternaryColor` / `textQuaternary`
/// - `selectionColor` / `selection`
/// - `hoverColor` / `hover`
/// - `separatorColor` / `separator`
/// - `borderColor` / `border`
/// - `successColor` / `success`
/// - `warningColor` / `warning`
/// - `errorColor` / `error`
/// - `infoColor` / `info`
///
/// ### Spacing (use `CGFloat` type)
/// - `spacingBase` - Base multiplier for all spacing values
///
/// ### Radius (use `CGFloat` type)
/// - `radiusScale` - Scale factor for all corner radii
///
/// ### Typography
/// - `fontDesign: Font.Design` - `.default`, `.rounded`, `.serif`, `.monospaced`
/// - `headingWeight: Font.Weight` - Weight for titles/headlines
/// - `bodyWeight: Font.Weight` - Weight for body text (useful for visionOS)
///
/// ### Shadows (use `CGFloat` for intensity, `Color` for warmth)
/// - `shadowIntensity: CGFloat`
/// - `shadowWarmth: Color`
///
/// - Parameter base: The base theme to apply overrides to. Use `.platformDefault` for
///   automatic platform-appropriate defaults.
@attached(member, names: named(theme))
public macro ThemeOverride(base: DesignSystem = .platformDefault) =
  #externalMacro(module: "DesignSystemMacrosPlugin", type: "ThemeOverrideMacro")

// MARK: - Design Tokens Macro

/// Marks an extension as containing custom design tokens.
///
/// Use this macro to add semantic tokens to design system types. Custom tokens
/// should be computed properties that reference existing tokens, ensuring
/// consistency and type safety.
///
/// ## Usage
///
/// ```swift
/// import DesignSystemMacros
///
/// @DesignTokens
/// extension DesignColors {
///   /// Brand primary color for key UI elements
///   var brandPrimary: Color { accent }
///
///   /// Brand secondary color for supporting elements
///   var brandSecondary: Color { accentSecondary }
///
///   /// Background color for card components
///   var cardBackground: Color { surface }
///
///   /// Text color for card titles
///   var cardTitle: Color { textPrimary }
/// }
///
/// // Use in views:
/// struct CardView: View {
///   @Environment(\.designColors) var colors
///
///   var body: some View {
///     VStack {
///       Text("Title")
///         .foregroundStyle(colors.cardTitle)
///     }
///     .background(colors.cardBackground)
///   }
/// }
/// ```
///
/// ## Best Practices
///
/// 1. **Use computed properties** - Never store values, always derive from existing tokens
/// 2. **Add documentation** - Describe the semantic meaning of each token
/// 3. **Be specific** - Name tokens by their purpose (e.g., `cardBackground` not `lightGray`)
/// 4. **Keep consistent** - All themes will automatically support your custom tokens
@attached(member)
public macro DesignTokens() =
  #externalMacro(module: "DesignSystemMacrosPlugin", type: "DesignTokensMacro")
