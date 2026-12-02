//
//  Plugin.swift
//  DesignSystemMacrosPlugin
//
//  Compiler plugin entry point for design system macros.
//

import SwiftCompilerPlugin
import SwiftSyntaxMacros

@main
struct DesignSystemMacrosPlugin: CompilerPlugin {
  let providingMacros: [Macro.Type] = [
    ThemeOverrideMacro.self,
    DesignTokensMacro.self,
  ]
}
