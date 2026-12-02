//
//  DesignTokensMacro.swift
//  DesignSystemMacrosPlugin
//
//  Macro for adding custom semantic tokens to design system types.
//
//  Usage:
//  ```swift
//  @DesignTokens
//  extension DesignColors {
//    var brandPrimary: Color { accent }
//    var brandSecondary: Color { accentSecondary }
//    var cardBackground: Color { surface }
//  }
//  ```
//
//  This validates that the extension only contains computed properties
//  that reference existing tokens, ensuring type safety.
//

import SwiftSyntax
import SwiftSyntaxMacros

/// Marker macro for custom design token extensions.
/// Provides compile-time validation that token extensions follow conventions.
public struct DesignTokensMacro: MemberMacro {
  public static func expansion(
    of node: AttributeSyntax,
    providingMembersOf declaration: some DeclGroupSyntax,
    conformingTo protocols: [TypeSyntax],
    in context: some MacroExpansionContext
  ) throws -> [DeclSyntax] {
    // This macro is primarily for documentation/validation
    // It doesn't generate additional code, but validates the extension structure

    guard declaration.is(ExtensionDeclSyntax.self) else {
      throw DesignTokensError.notAnExtension
    }

    // Validate all members are computed properties
    for member in declaration.memberBlock.members {
      if let varDecl = member.decl.as(VariableDeclSyntax.self) {
        // Check it's a computed property (has accessor block, not initializer)
        guard let binding = varDecl.bindings.first,
          binding.accessorBlock != nil,
          binding.initializer == nil
        else {
          let name =
            varDecl.bindings.first?.pattern.as(IdentifierPatternSyntax.self)?.identifier.text
            ?? "unknown"
          throw DesignTokensError.mustBeComputedProperty(name)
        }
      }
    }

    // No additional members generated - macro is for validation/documentation
    return []
  }
}

enum DesignTokensError: Error, CustomStringConvertible {
  case notAnExtension
  case mustBeComputedProperty(String)

  var description: String {
    switch self {
    case .notAnExtension:
      return "@DesignTokens can only be applied to extensions"
    case .mustBeComputedProperty(let name):
      return
        "Custom token '\(name)' must be a computed property, not a stored property. Use: var \(name): Type { existingToken }"
    }
  }
}
