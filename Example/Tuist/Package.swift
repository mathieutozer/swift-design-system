// swift-tools-version: 6.0
import PackageDescription

#if TUIST
  import struct ProjectDescription.PackageSettings
  let packageSettings = PackageSettings(productTypes: [:])
#endif

let package = Package(
  name: "DesignSystemExampleDependencies",
  dependencies: [
    // The local DesignSystem package, two levels up from Example/Tuist/.
    .package(path: "../..")
  ]
)
