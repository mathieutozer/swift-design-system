//
//  ThemeOverrideMacro.swift
//  DesignSystemMacrosPlugin
//
//  Macro for creating design system themes with minimal boilerplate.
//
//  Usage:
//  ```swift
//  @ThemeOverride(base: .apple)
//  struct MyAppTheme {
//    static let accentColor = Color.purple
//    static let accentSecondaryColor = Color.pink
//    static let spacingBase: CGFloat = 5.0
//  }
//  // Generates: MyAppTheme.theme: DesignSystem
//  ```
//

import Foundation
import SwiftSyntax
import SwiftSyntaxMacros

/// Macro that generates a DesignSystem from a struct of override values.
public struct ThemeOverrideMacro: MemberMacro {
  public static func expansion(
    of node: AttributeSyntax,
    providingMembersOf declaration: some DeclGroupSyntax,
    conformingTo protocols: [TypeSyntax],
    in context: some MacroExpansionContext
  ) throws -> [DeclSyntax] {
    // Get the base theme argument
    let baseTheme = extractBaseTheme(from: node) ?? ".apple"

    // Get the struct name
    guard let structDecl = declaration.as(StructDeclSyntax.self) else {
      throw MacroError.notAStruct
    }

    // Collect all static property overrides
    var colorOverrides: [(String, String)] = []
    var typographyOverrides: [(String, String)] = []
    var spacingOverrides: [(String, String)] = []
    var radiusOverrides: [(String, String)] = []
    var shadowOverrides: [(String, String)] = []

    for member in structDecl.memberBlock.members {
      guard let varDecl = member.decl.as(VariableDeclSyntax.self),
        varDecl.modifiers.contains(where: { $0.name.text == "static" }),
        let binding = varDecl.bindings.first,
        let pattern = binding.pattern.as(IdentifierPatternSyntax.self),
        let initializer = binding.initializer
      else {
        continue
      }

      let name = pattern.identifier.text
      let value = initializer.value.description.trimmingCharacters(in: .whitespaces)

      // Categorize by naming convention
      if name.hasPrefix("accent") || name.hasSuffix("Color") || name.hasPrefix("text")
        || name.hasPrefix("background") || name.hasPrefix("surface")
        || ["selection", "hover", "separator", "border", "success", "warning", "error", "info"]
          .contains(name)
      {
        let propertyName = mapColorPropertyName(name)
        colorOverrides.append((propertyName, value))
      } else if name.hasPrefix("spacing") || name == "spacingBase" {
        let propertyName =
          name == "spacingBase"
          ? "base"
          : String(name.dropFirst("spacing".count))
            .lowercasedFirst
        spacingOverrides.append((propertyName, value))
      } else if name.hasPrefix("radius") || name == "radiusScale" {
        let propertyName =
          name == "radiusScale"
          ? "scale"
          : String(name.dropFirst("radius".count))
            .lowercasedFirst
        radiusOverrides.append((propertyName, value))
      } else if name.hasPrefix("shadow") {
        let propertyName =
          name == "shadowIntensity"
          ? "intensity" : String(name.dropFirst("shadow".count)).lowercasedFirst
        shadowOverrides.append((propertyName, value))
      } else if name.hasPrefix("font") || name.hasPrefix("heading") {
        let propertyName = mapTypographyPropertyName(name)
        typographyOverrides.append((propertyName, value))
      }
    }

    // Generate the theme property
    let themeCode = generateThemeCode(
      baseTheme: baseTheme,
      colorOverrides: colorOverrides,
      typographyOverrides: typographyOverrides,
      spacingOverrides: spacingOverrides,
      radiusOverrides: radiusOverrides,
      shadowOverrides: shadowOverrides
    )

    return [
      """
      /// The generated design system theme
      public static var theme: DesignSystem {
        \(raw: themeCode)
      }
      """
    ]
  }

  private static func extractBaseTheme(from node: AttributeSyntax) -> String? {
    guard let arguments = node.arguments?.as(LabeledExprListSyntax.self) else {
      return nil
    }
    for arg in arguments where arg.label?.text == "base" {
      return arg.expression.description.trimmingCharacters(in: .whitespaces)
    }
    return nil
  }

  private static func mapColorPropertyName(_ name: String) -> String {
    // Map common naming patterns to DesignColors properties
    switch name {
    case "accentColor", "accent": return "accent"
    case "accentSecondaryColor", "accentSecondary": return "accentSecondary"
    case "backgroundColor", "background": return "background"
    case "backgroundSecondaryColor", "backgroundSecondary": return "backgroundSecondary"
    case "surfaceColor", "surface": return "surface"
    case "surfaceSecondaryColor", "surfaceSecondary": return "surfaceSecondary"
    case "textPrimaryColor", "textPrimary": return "textPrimary"
    case "textSecondaryColor", "textSecondary": return "textSecondary"
    case "textTertiaryColor", "textTertiary": return "textTertiary"
    case "textQuaternaryColor", "textQuaternary": return "textQuaternary"
    case "selectionColor", "selection": return "selection"
    case "hoverColor", "hover": return "hover"
    case "separatorColor", "separator": return "separator"
    case "borderColor", "border": return "border"
    case "successColor", "success": return "success"
    case "warningColor", "warning": return "warning"
    case "errorColor", "error": return "error"
    case "infoColor", "info": return "info"
    default: return name
    }
  }

  private static func mapTypographyPropertyName(_ name: String) -> String {
    switch name {
    case "fontDesign": return "fontDesign"
    case "headingWeight": return "headingWeight"
    case "bodyWeight": return "bodyWeight"
    case "typographyScale", "fontScale": return "scale"
    default: return name
    }
  }

  private static func generateThemeCode(
    baseTheme: String,
    colorOverrides: [(String, String)],
    typographyOverrides: [(String, String)],
    spacingOverrides: [(String, String)],
    radiusOverrides: [(String, String)],
    shadowOverrides: [(String, String)]
  ) -> String {
    var lines: [String] = []
    // Fully qualify the base theme if it starts with a dot
    let qualifiedBase =
      baseTheme.hasPrefix(".") ? "DesignSystem\(baseTheme)" : baseTheme
    lines.append("let base = \(qualifiedBase).copy()")

    // Apply color overrides
    for (prop, value) in colorOverrides {
      lines.append("base.colors.\(prop) = \(value)")
    }

    // Apply typography overrides (qualify Font.Design and Font.Weight)
    for (prop, value) in typographyOverrides {
      let qualifiedValue = qualifyTypographyValue(prop: prop, value: value)
      lines.append("base.typography.\(prop) = \(qualifiedValue)")
    }

    // Apply spacing overrides
    for (prop, value) in spacingOverrides {
      lines.append("base.spacing.\(prop) = \(value)")
    }

    // Apply radius overrides
    for (prop, value) in radiusOverrides {
      lines.append("base.radius.\(prop) = \(value)")
    }

    // Apply shadow overrides
    for (prop, value) in shadowOverrides {
      lines.append("base.shadows.\(prop) = \(value)")
    }

    lines.append("return base")

    return lines.joined(separator: "\n    ")
  }

  /// Qualify Font.Design and Font.Weight shorthand values
  private static func qualifyTypographyValue(prop: String, value: String) -> String {
    // If the value starts with a dot, it's a shorthand that needs qualifying
    guard value.hasPrefix(".") else { return value }

    let member = String(value.dropFirst())  // Remove leading dot

    switch prop {
    case "fontDesign":
      // Qualify Font.Design members
      let designMembers = ["default", "rounded", "serif", "monospaced"]
      if designMembers.contains(member) {
        return "Font.Design.\(member)"
      }
    case "headingWeight", "bodyWeight":
      // Qualify Font.Weight members
      let weightMembers = [
        "ultraLight", "thin", "light", "regular", "medium",
        "semibold", "bold", "heavy", "black",
      ]
      if weightMembers.contains(member) {
        return "Font.Weight.\(member)"
      }
    default:
      break
    }

    return value
  }
}

enum MacroError: Error, CustomStringConvertible {
  case notAStruct
  case invalidArgument(String)

  var description: String {
    switch self {
    case .notAStruct:
      return "@ThemeOverride can only be applied to structs"
    case .invalidArgument(let msg):
      return "Invalid argument: \(msg)"
    }
  }
}

extension String {
  fileprivate var lowercasedFirst: String {
    guard let first = self.first else { return self }
    return first.lowercased() + dropFirst()
  }
}
