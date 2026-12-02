# DesignSystem

A cross-platform design-token system for Apple platforms (iOS, macOS, iPadOS, visionOS). It provides colors, typography, spacing, corner radius, and shadows with automatic platform-appropriate defaults, runtime theming, JSON import/export, **web CSS export**, and Swift macros for defining custom themes.

**Standalone** — The whole point is consistent, convenient call sites and a single design foundation you can pass to any module at runtime.

## Installation

Add the package to your `Package.swift`:

```swift
.package(url: "https://github.com/mathieutozer/swift-design-system.git", from: "0.1.0")
```

Then add the product to your target:

```swift
.product(name: "DesignSystem", package: "swift-design-system"),
```

Requires Swift 6.1 (Xcode 16.4 or later). Minimum platforms: iOS 17, macOS 15, tvOS 17, watchOS 10, visionOS 1.

## Usage

Read tokens from the environment:

```swift
import DesignSystem

struct MyView: View {
  @Environment(\.design) var ds

  var body: some View {
    Text("Hello")
      .font(ds.typography.headline)
      .foregroundStyle(ds.colors.textPrimary)
      .padding(ds.spacing.md)
      .background(ds.colors.surface)
      .clipShape(RoundedRectangle(cornerRadius: ds.radius.md))
      .shadow(shadow: ds.shadows.sm)
  }
}
```

For views that only need one family of tokens, use the granular environment keys: `@Environment(\.designColors)`, `\.designTypography`, `\.designSpacing`, `\.designRadius`, `\.designShadows`.

## Tokens

### Colors (`ds.colors`)

| | | | |
|---|---|---|---|
| `accent` | `accentSecondary` | `background` | `backgroundSecondary` |
| `surface` | `surfaceSecondary` | `textPrimary` | `textSecondary` |
| `textTertiary` | `textQuaternary` | `selection` | `hover` |
| `separator` | `border` | `success` | `warning` |
| `error` | `info` | | |

Colors are adaptive (light/dark) and serialize with both variants. Add app-specific colors via `colors.custom["key"]`.

### Typography (`ds.typography`)

`largeTitle`, `title`, `title2`, `title3`, `headline`, `body`, `callout`, `subheadline`, `footnote`, `caption`, `caption2`.

Configured by `fontDesign`, `headingWeight`, `bodyWeight`, a global `scale`, and optional per-style overrides (`styleOverrides`).

### Spacing (`ds.spacing`)

`xxs`, `xs`, `sm`, `md`, `lg`, `xl`, `xxl`, `xxxl` — computed as multiples of a platform `base`.

### Radius (`ds.radius`)

`xs`, `sm`, `md`, `lg`, `xl`, `full` — scaled by a platform factor.

### Shadows (`ds.shadows`)

`xs`, `sm`, `md`, `lg`, `xl` — an elevation hierarchy derived from `intensity` and `warmth`.

## Theming

```swift
ContentView().designSystem(.vibrant)            // a built-in style theme
ContentView().environment(\.design, myTheme)    // any custom DesignSystem
```

Built-ins (`DesignSystem.all`): `.macOS`, `.iOS`, `.iPad`, `.visionOS`, `.compact`, `.vibrant`, `.editorial`. Platform defaults are selected automatically via `DesignSystem.platformDefault`.

Runtime theme switching is provided by `ThemeManager` — a dependency-free `@Observable` holder for the active theme plus built-in and custom themes, with an editing (snapshot/revert) lifecycle and pluggable persistence (`ThemeStore` / `FileThemeStore`). See the example app.

## Macros

`@ThemeOverride(base:)` defines a custom theme from a handful of static properties:

```swift
@ThemeOverride(base: .platformDefault)
struct MyTheme {
  static let accentColor = Color.purple
  static let spacingBase: CGFloat = 5.0
  static let fontDesign: Font.Design = .rounded
}

ContentView().designSystem(MyTheme.theme)
```

`@DesignTokens` validates custom semantic token extensions at compile time. Both are available via the `DesignSystemMacros` product.

## JSON & CSS export

```swift
let json = theme.toJSON()                 // serialize a theme
let theme = DesignSystem.from(json: json) // load a theme
let css  = theme.toCSS()                  // web custom-property stylesheet
```

`toCSS()` emits a `:root { --ds-*: … }` block plus a `@media (prefers-color-scheme: dark)` override — the web equivalent of the theme JSON, so a web project (or an agent iterating on a web design) can consume the tokens directly. Pre-generated stylesheets for every built-in theme live in [`themes/css/`](themes/css). Regenerate with `make css` (from the repo root) or:

```bash
swift run DesignSystemCSSExport themes/css
```

## Example app

[`Example/`](Example) contains a cross-platform (macOS + iOS) SwiftUI app showcasing theme switching, the token gallery, the theme editor, and live CSS export. It is generated with [Tuist](https://tuist.io): run `make example`, then open `Example/DesignSystemExample.xcworkspace` and run. The manifests (`Example/Project.swift`, `Example/Tuist/Package.swift`) are the source of truth.

## License

MIT — see [`LICENSE`](LICENSE).
