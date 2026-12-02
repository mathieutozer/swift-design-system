//
//  ThemeEditorViews.swift
//  DesignSystem
//
//  Reusable theme editor views for editing design system tokens.
//  Can be used by any app that adopts the DesignSystem package.
//

// swiftlint:disable hardcoded_color hardcoded_font

import Layout
import SwiftUI

#if os(macOS)
import AppKit
#elseif os(iOS)
import UIKit
#endif

// MARK: - Editor Sections Enum

/// Sections available in the theme editor sidebar.
public enum EditorSection: String, CaseIterable, Identifiable {
  case colors = "Colors"
  case typography = "Typography"
  case spacing = "Spacing"
  case radius = "Corner Radius"
  case shadows = "Shadows"

  public var id: String { rawValue }

  public var icon: String {
    switch self {
    case .colors: "paintpalette"
    case .typography: "textformat"
    case .spacing: "square.grid.3x3"
    case .radius: "rectangle.roundedtop"
    case .shadows: "shadow"
    }
  }
}

// MARK: - Color Editor

/// Editor section for all semantic color tokens.
public struct ColorEditorSection: View {
  @Bindable var colors: DesignColors

  public init(colors: DesignColors) {
    self.colors = colors
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      GroupBox("Accent Colors") {
        VStack(spacing: 12) {
          ColorRow(label: "Accent", color: $colors.accent)
          ColorRow(label: "Accent Secondary", color: $colors.accentSecondary)
        }
        .padding(8)
      }

      GroupBox("Background Colors") {
        VStack(spacing: 12) {
          ColorRow(label: "Background", color: $colors.background)
          ColorRow(label: "Background Secondary", color: $colors.backgroundSecondary)
          ColorRow(label: "Surface", color: $colors.surface)
          ColorRow(label: "Surface Secondary", color: $colors.surfaceSecondary)
        }
        .padding(8)
      }

      GroupBox("Text Colors") {
        VStack(spacing: 12) {
          ColorRow(label: "Primary", color: $colors.textPrimary)
          ColorRow(label: "Secondary", color: $colors.textSecondary)
          ColorRow(label: "Tertiary", color: $colors.textTertiary)
          ColorRow(label: "Quaternary", color: $colors.textQuaternary)
        }
        .padding(8)
      }

      GroupBox("Interactive Colors") {
        VStack(spacing: 12) {
          ColorRow(label: "Selection", color: $colors.selection)
          ColorRow(label: "Hover", color: $colors.hover)
          ColorRow(label: "Separator", color: $colors.separator)
          ColorRow(label: "Border", color: $colors.border)
        }
        .padding(8)
      }

      GroupBox("Semantic Colors") {
        VStack(spacing: 12) {
          ColorRow(label: "Success", color: $colors.success)
          ColorRow(label: "Warning", color: $colors.warning)
          ColorRow(label: "Error", color: $colors.error)
          ColorRow(label: "Info", color: $colors.info)
        }
        .padding(8)
      }
    }
  }
}

// MARK: - Color Row

/// A dual color editor row showing light and dark mode pickers side by side.
/// Edits produce an adaptive Color that switches automatically based on appearance.
public struct ColorRow: View {
  let label: String
  @Binding var color: Color
  @State private var lightColor: Color
  @State private var darkColor: Color

  public init(label: String, color: Binding<Color>) {
    self.label = label
    self._color = color
    // Resolve initial light/dark from the adaptive color
    #if os(macOS)
    self._lightColor = State(initialValue: DesignColors.resolveLight(color.wrappedValue))
    self._darkColor = State(initialValue: DesignColors.resolveDark(color.wrappedValue))
    #else
    self._lightColor = State(initialValue: color.wrappedValue)
    self._darkColor = State(initialValue: color.wrappedValue)
    #endif
  }

  public var body: some View {
    HStack(spacing: 8) {
      Text(label)
        .frame(width: 120, alignment: .leading)

      // Light mode
      HStack(spacing: 4) {
        Image(systemName: "sun.max.fill")
          .font(.caption2)
          .foregroundStyle(.secondary)
        ColorPicker("", selection: $lightColor)
          .labelsHidden()
        RoundedRectangle(cornerRadius: 4)
          .fill(lightColor)
          .frame(width: 40, height: 20)
          .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.1)))
        Text(CodableColor(lightColor).hex)
          .font(.system(.caption2, design: .monospaced))
          .foregroundStyle(.secondary)
          .frame(width: 70, alignment: .leading)
      }

      // Dark mode
      HStack(spacing: 4) {
        Image(systemName: "moon.fill")
          .font(.caption2)
          .foregroundStyle(.secondary)
        ColorPicker("", selection: $darkColor)
          .labelsHidden()
        RoundedRectangle(cornerRadius: 4)
          .fill(darkColor)
          .frame(width: 40, height: 20)
          .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.1)))
        Text(CodableColor(darkColor).hex)
          .font(.system(.caption2, design: .monospaced))
          .foregroundStyle(.secondary)
          .frame(width: 70, alignment: .leading)
      }
    }
    .onChange(of: lightColor) { _, newLight in
      color = DesignColors.adaptiveColor(light: newLight, dark: darkColor)
    }
    .onChange(of: darkColor) { _, newDark in
      color = DesignColors.adaptiveColor(light: lightColor, dark: newDark)
    }
  }
}

// MARK: - Typography Editor

/// Editor section for typography tokens (font design, weight, scale, per-style overrides).
public struct TypographyEditorSection: View {
  @Bindable var typography: DesignTypography

  public init(typography: DesignTypography) {
    self.typography = typography
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      GroupBox("Default Font Design") {
        Picker("Design", selection: $typography.fontDesign) {
          Text("Default (SF Pro)").tag(Font.Design.default)
          Text("Rounded (SF Rounded)").tag(Font.Design.rounded)
          Text("Serif (New York)").tag(Font.Design.serif)
          Text("Monospaced (SF Mono)").tag(Font.Design.monospaced)
        }
        #if os(macOS)
        .pickerStyle(.radioGroup)
        #endif
        .padding(8)
      }

      GroupBox("Default Weights") {
        HStack(spacing: 24) {
          VStack(alignment: .leading) {
            Text("Heading Weight").font(.caption).foregroundStyle(.secondary)
            Picker("Heading", selection: $typography.headingWeight) {
              Text("Regular").tag(Font.Weight.regular)
              Text("Medium").tag(Font.Weight.medium)
              Text("Semibold").tag(Font.Weight.semibold)
              Text("Bold").tag(Font.Weight.bold)
            }
            .labelsHidden()
          }
          VStack(alignment: .leading) {
            Text("Body Weight").font(.caption).foregroundStyle(.secondary)
            Picker("Body", selection: $typography.bodyWeight) {
              Text("Regular").tag(Font.Weight.regular)
              Text("Medium").tag(Font.Weight.medium)
              Text("Semibold").tag(Font.Weight.semibold)
              Text("Bold").tag(Font.Weight.bold)
            }
            .labelsHidden()
          }
        }
        .padding(8)
      }

      GroupBox("Scale") {
        VStack(alignment: .leading) {
          HStack {
            Text("Scale: \(typography.scale, specifier: "%.2f")x")
            Spacer()
          }
          Slider(value: $typography.scale, in: 0.8...1.5, step: 0.05)

          Text("Applies to styles without a custom size override.")
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(8)
      }

      GroupBox("Per-Style Fonts") {
        VStack(alignment: .leading, spacing: 4) {
          Text("Override individual styles with custom fonts and sizes.")
            .font(.caption)
            .foregroundStyle(.secondary)
            .padding(.bottom, 4)

          ForEach(TypographyStyle.allCases, id: \.self) { style in
            FontStyleRow(style: style, typography: typography)
            if style != TypographyStyle.allCases.last {
              Divider()
            }
          }
        }
        .padding(8)
      }
    }
  }
}

// MARK: - Font Style Row

/// A row for editing a single typography style's font override.
private struct FontStyleRow: View {
  let style: TypographyStyle
  @Bindable var typography: DesignTypography

  private var override: FontStyleOverride? {
    typography.styleOverrides[style]
  }

  private var resolvedFont: Font {
    switch style {
    case .extraLargeTitle: typography.extraLargeTitle
    case .extraLargeTitle2: typography.extraLargeTitle2
    case .largeTitle: typography.largeTitle
    case .title: typography.title
    case .title2: typography.title2
    case .title3: typography.title3
    case .headline: typography.headline
    case .body: typography.body
    case .callout: typography.callout
    case .subheadline: typography.subheadline
    case .footnote: typography.footnote
    case .caption: typography.caption
    case .caption2: typography.caption2
    }
  }

  var body: some View {
    HStack(spacing: 12) {
      // Style name
      Text(style.displayName)
        .frame(width: 120, alignment: .leading)
        .font(.system(.body, design: .monospaced))

      // Preview
      Text("Aa")
        .font(resolvedFont)
        .frame(width: 50)

      // Font info
      if let fontName = override?.fontName {
        Text(displayFontName(fontName))
          .font(.caption)
          .foregroundStyle(.secondary)
          .lineLimit(1)
          .frame(maxWidth: .infinity, alignment: .leading)
      } else {
        Text("System Default")
          .font(.caption)
          .foregroundStyle(.tertiary)
          .frame(maxWidth: .infinity, alignment: .leading)
      }

      // Size override
      if let size = override?.size {
        Text("\(size, specifier: "%.0f")pt")
          .font(.system(.caption, design: .monospaced))
          .foregroundStyle(.secondary)
          .frame(width: 40)
      }

      #if os(macOS)
      // Font picker button
      FontPickerButton(style: style, typography: typography)
      #endif

      // Reset button
      if override != nil {
        Button {
          typography.styleOverrides.removeValue(forKey: style)
        } label: {
          Image(systemName: "arrow.uturn.backward.circle")
            .foregroundStyle(.secondary)
        }
        .buttonStyle(.plain)
        .help("Reset to default")
      }
    }
    .padding(.vertical, 4)
  }

  private func displayFontName(_ postScriptName: String) -> String {
    // Try to get a friendlier display name from the PostScript name
    #if os(macOS)
    if let font = NSFont(name: postScriptName, size: 12) {
      return font.displayName ?? postScriptName
    }
    #endif
    return postScriptName
  }
}

// MARK: - Font Picker (macOS)

#if os(macOS)
/// Button that opens the system font panel to select a font for a typography style.
private struct FontPickerButton: View {
  let style: TypographyStyle
  @Bindable var typography: DesignTypography
  @State private var fontPanelDelegate = FontPanelDelegate()

  var body: some View {
    Button("Select Font...") {
      fontPanelDelegate.onFontChange = { nsFont in
        typography.styleOverrides[style] = FontStyleOverride(
          fontName: nsFont.fontName,
          size: nsFont.pointSize
        )
      }

      let manager = NSFontManager.shared
      // Set the current font in the panel
      if let override = typography.styleOverrides[style],
        let fontName = override.fontName,
        let currentFont = NSFont(name: fontName, size: override.size ?? 13)
      {
        manager.setSelectedFont(currentFont, isMultiple: false)
      } else {
        let defaultSize = typography.size(for: style)
        manager.setSelectedFont(
          .systemFont(ofSize: defaultSize),
          isMultiple: false
        )
      }

      // Use the delegate to receive font changes
      manager.target = fontPanelDelegate
      manager.action = #selector(FontPanelDelegate.changeFont(_:))

      let panel = NSFontPanel.shared
      panel.makeKeyAndOrderFront(nil)
    }
    .controlSize(.small)
  }
}

/// Delegate object that receives font panel selection changes.
@MainActor
private final class FontPanelDelegate: NSObject {
  var onFontChange: ((NSFont) -> Void)?

  @objc func changeFont(_ sender: Any?) {
    guard let manager = sender as? NSFontManager else { return }
    let newFont = manager.convert(.systemFont(ofSize: 13))
    onFontChange?(newFont)
  }
}
#endif

// MARK: - Spacing Editor

/// Editor section for spacing tokens (base multiplier).
public struct SpacingEditorSection: View {
  @Bindable var spacing: DesignSpacing

  public init(spacing: DesignSpacing) {
    self.spacing = spacing
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      GroupBox("Base Multiplier") {
        VStack(alignment: .leading) {
          HStack {
            Text("Base: \(spacing.base, specifier: "%.1f")pt")
            Spacer()
          }
          Slider(value: $spacing.base, in: 2...8, step: 0.5)

          Text("All spacing values are multiples of this base value.")
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(8)
      }

      GroupBox("Computed Values") {
        Grid(alignment: .leading, horizontalSpacing: 24, verticalSpacing: 12) {
          GridRow {
            Text("Token").fontWeight(.medium)
            Text("Value").fontWeight(.medium)
            Text("Preview").fontWeight(.medium)
          }

          ForEach(spacingTokens, id: \.name) { token in
            GridRow {
              Text(token.name)
                .font(.system(.body, design: .monospaced))
              Text("\(token.value(spacing), specifier: "%.1f")pt")
                .foregroundStyle(.secondary)
              Rectangle()
                .fill(Color.blue.opacity(0.3))
                .frame(width: token.value(spacing), height: 16)
                .overlay(Rectangle().stroke(Color.blue, lineWidth: 1))
            }
          }
        }
        .padding(8)
      }
    }
  }

  private var spacingTokens: [(name: String, value: (DesignSpacing) -> CGFloat)] {
    [
      ("xxs", { $0.xxs }),
      ("xs", { $0.xs }),
      ("sm", { $0.sm }),
      ("md", { $0.md }),
      ("lg", { $0.lg }),
      ("xl", { $0.xl }),
      ("xxl", { $0.xxl }),
    ]
  }
}

// MARK: - Radius Editor

/// Editor section for corner radius tokens (scale factor).
public struct RadiusEditorSection: View {
  @Bindable var radius: DesignRadius

  public init(radius: DesignRadius) {
    self.radius = radius
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      GroupBox("Scale Factor") {
        VStack(alignment: .leading) {
          HStack {
            Text("Scale: \(radius.scale, specifier: "%.2f")x")
            Spacer()
          }
          Slider(value: $radius.scale, in: 0.25...2.0, step: 0.25)

          Text("All radius values are multiplied by this factor.")
            .font(.caption)
            .foregroundStyle(.secondary)
        }
        .padding(8)
      }

      GroupBox("Computed Values") {
        HStack(spacing: 16) {
          ForEach(radiusTokens, id: \.name) { token in
            VStack(spacing: 8) {
              RoundedRectangle(cornerRadius: token.value(radius))
                .fill(Color.purple.opacity(0.3))
                .frame(width: 48, height: 48)
                .overlay(
                  RoundedRectangle(cornerRadius: token.value(radius))
                    .stroke(Color.purple, lineWidth: 1)
                )

              Text(token.name)
                .font(.system(.caption, design: .monospaced))

              Text("\(token.value(radius), specifier: "%.1f")")
                .font(.caption2)
                .foregroundStyle(.secondary)
            }
          }
        }
        .padding(8)
      }
    }
  }

  private var radiusTokens: [(name: String, value: (DesignRadius) -> CGFloat)] {
    [
      ("xs", { $0.xs }),
      ("sm", { $0.sm }),
      ("md", { $0.md }),
      ("lg", { $0.lg }),
      ("xl", { $0.xl }),
    ]
  }
}

// MARK: - Shadow Editor

/// Editor section for shadow tokens (intensity, warmth).
public struct ShadowEditorSection: View {
  @Bindable var shadows: DesignShadows

  public init(shadows: DesignShadows) {
    self.shadows = shadows
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 20) {
      GroupBox("Intensity") {
        VStack(alignment: .leading) {
          HStack {
            Text("Intensity: \(shadows.intensity, specifier: "%.2f")x")
            Spacer()
          }
          Slider(value: $shadows.intensity, in: 0...2.0, step: 0.1)
        }
        .padding(8)
      }

      GroupBox("Warmth Color") {
        HStack {
          Text("Shadow Tint")
          ColorPicker("", selection: $shadows.warmth)
            .labelsHidden()

          RoundedRectangle(cornerRadius: 4)
            .fill(shadows.warmth)
            .frame(width: 60, height: 24)
            .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.1)))
        }
        .padding(8)
      }

      GroupBox("Preview") {
        HStack(spacing: 24) {
          ForEach(shadowTokens, id: \.name) { token in
            VStack(spacing: 8) {
              RoundedRectangle(cornerRadius: 8)
                .fill(Color.white)
                .frame(width: 64, height: 64)
                .shadow(shadow: token.value(shadows))

              Text(token.name)
                .font(.system(.caption, design: .monospaced))
            }
          }
        }
        .padding(16)
        .background(platformWindowBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8))
        .padding(8)
      }
    }
  }

  private var shadowTokens: [(name: String, value: (DesignShadows) -> ShadowToken)] {
    [
      ("xs", { $0.xs }),
      ("sm", { $0.sm }),
      ("md", { $0.md }),
      ("lg", { $0.lg }),
      ("xl", { $0.xl }),
    ]
  }
}

// MARK: - Theme Preview

/// Live preview of a theme showing realistic component examples.
public struct ThemePreviewView: View {
  @Environment(\.design) var ds

  public init() {}

  public var body: some View {
    ScrollView {
      VStack(alignment: .leading, spacing: ds.spacing.lg) {
        // Header card
        VStack(alignment: .leading, spacing: ds.spacing.sm) {
          Text("Live Preview")
            .font(ds.typography.largeTitle)
            .foregroundStyle(ds.colors.textPrimary)

          Text("Changes update in real-time as you edit the theme.")
            .font(ds.typography.body)
            .foregroundStyle(ds.colors.textSecondary)
        }
        .padding(ds.spacing.lg)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ds.colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: ds.radius.lg))
        .shadow(shadow: ds.shadows.md)

        // Sample card
        HStack(spacing: ds.spacing.md) {
          Circle()
            .fill(ds.colors.accent)
            .frame(width: 48, height: 48)

          VStack(alignment: .leading, spacing: ds.spacing.xxs) {
            Text("Sample Card")
              .font(ds.typography.headline)
              .foregroundStyle(ds.colors.textPrimary)

            Text("With accent and semantic colors")
              .font(ds.typography.subheadline)
              .foregroundStyle(ds.colors.textSecondary)
          }

          Spacer()

          Button("Action") {}
            .buttonStyle(.borderedProminent)
            .tint(ds.colors.accent)
        }
        .padding(ds.spacing.md)
        .background(ds.colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: ds.radius.md))
        .shadow(shadow: ds.shadows.sm)

        // Semantic colors
        HStack(spacing: ds.spacing.sm) {
          SemanticBadge(label: "Success", color: ds.colors.success)
          SemanticBadge(label: "Warning", color: ds.colors.warning)
          SemanticBadge(label: "Error", color: ds.colors.error)
          SemanticBadge(label: "Info", color: ds.colors.info)
        }

        // Text hierarchy
        VStack(alignment: .leading, spacing: ds.spacing.xs) {
          Text("Text Hierarchy")
            .font(ds.typography.headline)
            .foregroundStyle(ds.colors.textPrimary)
          Text("Primary text for main content")
            .foregroundStyle(ds.colors.textPrimary)
          Text("Secondary text for supporting content")
            .foregroundStyle(ds.colors.textSecondary)
          Text("Tertiary text for less important info")
            .foregroundStyle(ds.colors.textTertiary)
          Text("Quaternary text for hints")
            .foregroundStyle(ds.colors.textQuaternary)
        }
        .font(ds.typography.body)
        .padding(ds.spacing.md)
        .background(ds.colors.surface)
        .clipShape(RoundedRectangle(cornerRadius: ds.radius.md))
      }
      .padding(ds.spacing.lg)
    }
    .background(ds.colors.background)
  }
}

// MARK: - Semantic Badge

/// A small badge displaying a semantic color.
public struct SemanticBadge: View {
  @Environment(\.design) var ds
  let label: String
  let color: Color

  public init(label: String, color: Color) {
    self.label = label
    self.color = color
  }

  public var body: some View {
    Text(label)
      .font(ds.typography.caption)
      .foregroundStyle(color)
      .padding(.horizontal, ds.spacing.sm)
      .padding(.vertical, ds.spacing.xs)
      .background(color.opacity(0.15))
      .clipShape(RoundedRectangle(cornerRadius: ds.radius.sm))
  }
}

// MARK: - Export/Import Sheets

/// Sheet displaying exported theme JSON with copy-to-clipboard.
public struct ExportJSONSheet: View {
  let json: String
  @Environment(\.dismiss) var dismiss

  public init(json: String) {
    self.json = json
  }

  public var body: some View {
    VStack(spacing: 16) {
      Text("Exported Theme JSON")
        .font(.headline)

      ScrollView {
        Text(json)
          .font(.system(.caption, design: .monospaced))
          .textSelection(.enabled)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding()
      }
      .background(platformTextBackground)
      .clipShape(RoundedRectangle(cornerRadius: 8))

      HStack {
        Button("Copy to Clipboard") {
          copyToClipboard(json)
        }

        Spacer()

        Button("Done") { dismiss() }
          .keyboardShortcut(.return)
      }
    }
    .padding(24)
    .frame(width: 600, height: 500)
  }
}

/// Sheet for importing a theme from JSON with error handling.
public struct ImportJSONSheet: View {
  @Binding var json: String
  let onImport: (DesignSystem) -> Void
  @Environment(\.dismiss) var dismiss
  @State private var errorMessage: String?

  public init(json: Binding<String>, onImport: @escaping (DesignSystem) -> Void) {
    self._json = json
    self.onImport = onImport
  }

  public var body: some View {
    VStack(spacing: 16) {
      Text("Import Theme JSON")
        .font(.headline)

      TextEditor(text: $json)
        .font(.system(.caption, design: .monospaced))
        .frame(maxWidth: .infinity, maxHeight: .infinity)
        .background(platformTextBackground)
        .clipShape(RoundedRectangle(cornerRadius: 8))

      if let error = errorMessage {
        Text(error)
          .foregroundStyle(.red)
          .font(.caption)
      }

      HStack {
        Button("Paste from Clipboard") {
          if let string = pasteFromClipboard() {
            json = string
          }
        }

        Spacer()

        Button("Cancel") { dismiss() }
          .keyboardShortcut(.escape)

        Button("Import") {
          if let theme = DesignSystem.from(json: json) {
            onImport(theme)
            dismiss()
          } else {
            errorMessage = "Invalid JSON format"
          }
        }
        .keyboardShortcut(.return)
        .disabled(json.isEmpty)
      }
    }
    .padding(24)
    .frame(width: 600, height: 500)
  }
}

// MARK: - Platform Helpers

/// Window background color appropriate for the current platform.
private var platformWindowBackground: Color {
  #if os(macOS)
  Color(nsColor: .windowBackgroundColor)
  #else
  Color(.systemGroupedBackground)
  #endif
}

/// Text background color appropriate for the current platform.
private var platformTextBackground: Color {
  #if os(macOS)
  Color(nsColor: .textBackgroundColor)
  #else
  Color(.systemBackground)
  #endif
}

/// Copy text to the system clipboard.
private func copyToClipboard(_ string: String) {
  #if os(macOS)
  NSPasteboard.general.clearContents()
  NSPasteboard.general.setString(string, forType: .string)
  #elseif os(iOS)
  UIPasteboard.general.string = string
  #endif
}

/// Read text from the system clipboard.
private func pasteFromClipboard() -> String? {
  #if os(macOS)
  NSPasteboard.general.string(forType: .string)
  #elseif os(iOS)
  UIPasteboard.general.string
  #endif
}

// swiftlint:enable hardcoded_color hardcoded_font
