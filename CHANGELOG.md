# Changelog

All notable changes to this project are documented here. The format is based on
[Keep a Changelog](https://keepachangelog.com/), and this project adheres to
[Semantic Versioning](https://semver.org/). While pre-1.0, the public API may
change between minor versions.

## [Unreleased]

### Changed
- `DesignTypography.iOS` (and so `DesignSystem.iOS` and `.iPad`) now uses the iOS
  text-style sizes at the default content size (17 pt body, 34 pt large title)
  instead of the macOS sizes, and scales with Dynamic Type on iOS. macOS is unchanged.

### Added
- `TypographySizes` (`.macOS`, `.iOSTextStyles`), `DesignTypography.sizes`,
  `DesignTypography.size(for:)` and `TypographyStyle.baseSize(for:)`. Theme JSON
  stores `typography.sizes`; themes without it read as macOS sizes.

## [0.1.0] - 2026-06-10

### Added
- Cross-platform design tokens (colors, typography, spacing, corner radius,
  shadows) with automatic platform-appropriate defaults and runtime theming.
- JSON import/export and **web CSS custom-property export** (`toCSS()`), with
  pre-generated stylesheets for every built-in theme in `themes/css/`.
- A dependency-free, `@Observable` `ThemeManager` plus `ThemeStore` /
  `FileThemeStore` for runtime theme switching and persistence.
- `@ThemeOverride` and `@DesignTokens` Swift macros.
- A cross-platform (macOS + iOS) example app under `Example/` showcasing theme
  switching, the token gallery, the theme editor, and live CSS export, with a
  committed Tuist workspace so it opens and runs without installing Tuist.

[0.1.0]: https://github.com/mathieutozer/swift-design-system/releases/tag/0.1.0
