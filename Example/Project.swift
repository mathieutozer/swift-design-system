import ProjectDescription

let project = Project(
  name: "DesignSystemExample",
  targets: [
    .target(
      name: "DesignSystemExample-macOS",
      destinations: .macOS,
      product: .app,
      bundleId: "com.example.designsystem.mac",
      deploymentTargets: .macOS("15.0"),
      infoPlist: .file(path: "Resources/Info-macOS.plist"),
      sources: ["Sources/**"],
      resources: ["Resources/Assets.xcassets"],
      dependencies: [.external(name: "DesignSystem")]
    ),
    .target(
      name: "DesignSystemExample-iOS",
      destinations: .iOS,
      product: .app,
      bundleId: "com.example.designsystem.ios",
      deploymentTargets: .iOS("17.0"),
      infoPlist: .file(path: "Resources/Info-iOS.plist"),
      sources: ["Sources/**"],
      resources: ["Resources/Assets.xcassets"],
      dependencies: [.external(name: "DesignSystem")]
    ),
  ]
)
