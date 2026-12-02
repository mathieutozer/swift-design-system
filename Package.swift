// swift-tools-version:6.1
// The swift-tools-version declares the minimum version of Swift required to build this package.

import CompilerPluginSupport
import PackageDescription

let package = Package(
  name: "DesignSystem",
  platforms: [
    .iOS(.v17),
    .macOS(.v15),
    .tvOS(.v17),
    .watchOS(.v10),
  ],
  products: [
    // Products define the executables and libraries a package produces, and make them visible to other packages.
    .library(
      name: "DesignSystem",
      targets: ["DesignSystem"]),
    .library(
      name: "DesignSystemMacros",
      targets: ["DesignSystemMacros"]),
    .library(
      name: "Color",
      targets: ["Color"]),
    .library(
      name: "Layout",
      targets: ["Layout"]),
    .library(
      name: "Typography",
      targets: ["Typography"]),
    .executable(
      name: "DesignSystemCSSExport",
      targets: ["DesignSystemCSSExport"]),
  ],
  dependencies: [
    .package(url: "https://github.com/swiftlang/swift-syntax", from: "602.0.0")
  ],
  targets: [
    // Targets are the basic building blocks of a package. A target can define a module or a test suite.
    // Targets can depend on other targets in this package, and on products in packages this package depends on.
    .target(
      name: "DesignSystem",
      dependencies: ["Color", "Layout", "Typography"]),

    // CLI that writes one CSS file per built-in theme.
    .executableTarget(
      name: "DesignSystemCSSExport",
      dependencies: ["DesignSystem"]),

    // Macro declarations (public API)
    .target(
      name: "DesignSystemMacros",
      dependencies: [
        "DesignSystem",
        "DesignSystemMacrosPlugin",
      ]),

    // Macro implementations (compiler plugin)
    .macro(
      name: "DesignSystemMacrosPlugin",
      dependencies: [
        .product(name: "SwiftSyntax", package: "swift-syntax"),
        .product(name: "SwiftSyntaxMacros", package: "swift-syntax"),
        .product(name: "SwiftCompilerPlugin", package: "swift-syntax"),
      ]),

    .target(
      name: "Color",
      dependencies: []),
    .target(
      name: "Layout",
      dependencies: []),
    .target(
      name: "Typography",
      dependencies: []),
    .testTarget(
      name: "DesignSystemTests",
      dependencies: ["DesignSystem"]),
    .testTarget(
      name: "DesignSystemMacrosTests",
      dependencies: [
        "DesignSystemMacros",
        "DesignSystemMacrosPlugin",
        .product(name: "SwiftSyntaxMacrosTestSupport", package: "swift-syntax"),
      ]),
  ]
)
