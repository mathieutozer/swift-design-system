//
//  macOS.swift
//  DesignSystem
//
//  Default macOS system color names exposed through `macOSSystemPalette`.
//

import Foundation

/// Default macOS system color names. These colors are available through `macOSSystemPalette`.
public enum MacOsColorName: String, CaseIterable {
  case alternateSelectedControlTextColor
  case alternatingContentBackgroundColors
  case controlAccent
  case controlBackgroundColor
  case controlColor
  case controlTextColor
  case currentControlTint
  case disabledControlTextColor
  case findHighlightColor
  case gridColor
  case headerTextColor
  case highlightColor
  case keyboardFocusIndicatorColor
  case labelColor
  case linkColor
  case placeholderTextColor
  case quaternaryLabelColor
  case scrubberTexturedBackgroundColor
  case secondaryLabelColor
  case selectedContentBackgroundColor
  case selectedControlColor
  case selectedControlTextColor
  case selectedMenuItemTextColor
  case selectedTextBackgroundColor
  case selectedTextColor
  case separatorColor
  case shadowColor
  case tertiaryLabelColor
  case textBackgroundColor
  case textColor
  case underPageBackgroundColor
  case unemphasizedSelectedContentBackgroundColor
  case unemphasizedSelectedTextBackgroundColor
  case unemphasizedSelectedTextColor
  case windowBackgroundColor
  case windowFrameTextColor
}

extension MacOsColorName: ColorAccess {
  @MainActor
  public static let colors: Palette<Self> = {
    .init { color in
      colorsLib[color]!
    }
  }()

  @MainActor
  public static var colorsLib: [MacOsColorName: PaletteColor] {
    [
      MacOsColorName
        .alternateSelectedControlTextColor:
        PaletteColor(
          name: "Alternate selected control text color",
          usedFor: "The text on a selected surface in a list or table.",
          light: .init("FFFFFF"),
          dark: .init("FFFFFF")),

      MacOsColorName
        .alternatingContentBackgroundColors:
        PaletteColor(
          name: "Alternating content background colors",
          usedFor:
            "The backgrounds of alternating rows or columns in a list, table, or collection view.",
          light: .init("F4F5F5"),
          dark: .init("2D2D2D")),

      MacOsColorName
        .controlAccent:
        PaletteColor(
          name: "Control accent",
          usedFor: "The accent color selected by the user in system preferences.",
          light: .init("007AFF"),
          dark: .init("0A84FF")),

      MacOsColorName
        .controlBackgroundColor:
        PaletteColor(
          name: "Control background color",
          usedFor: "The background of a large interface element, such as a browser or table.",
          light: .init("FFFFFF"),
          dark: .init("1E1E1E")),

      MacOsColorName
        .controlColor:
        PaletteColor(
          name: "Control Color",
          usedFor: "The surface of a control.",
          light: .init("FFFFFF"),
          dark: .init("4A4A4A")),

      MacOsColorName
        .controlTextColor:
        PaletteColor(
          name: "Control text color",
          usedFor: "The text of a control that isn't disabled.",
          light: .init("000000"),
          dark: .init("FFFFFF")),

      MacOsColorName
        .currentControlTint:
        PaletteColor(
          name: "Current control tint",
          usedFor: "The system-defined control tint.",
          light: .init("007AFF"),
          dark: .init("0A84FF")),

      MacOsColorName
        .disabledControlTextColor:
        PaletteColor(
          name: "Disabled control text color",
          usedFor: "The text of a control that's disabled.",
          light: .init("000000", alpha: 0.25),
          dark: .init("FFFFFF", alpha: 0.25)),

      MacOsColorName
        .findHighlightColor:
        PaletteColor(
          name: "Find highlight color",
          usedFor: "The color of a find indicator.",
          light: .init("FFFF00"),
          dark: .init("FFFF00")),

      MacOsColorName
        .gridColor:
        PaletteColor(
          name: "Grid color",
          usedFor: "The gridlines of an interface element such as a table.",
          light: .init("CCCCCC"),
          dark: .init("3D3D3D")),

      MacOsColorName
        .headerTextColor:
        PaletteColor(
          name: "Header text color",
          usedFor: "The text of a header cell in a table.",
          light: .init("000000"),
          dark: .init("FFFFFF")),

      MacOsColorName
        .highlightColor:
        PaletteColor(
          name: "Highlight color",
          usedFor: "The virtual light source onscreen.",
          light: .init("FFFFFF"),
          dark: .init("B4B4B4")),

      MacOsColorName
        .keyboardFocusIndicatorColor:
        PaletteColor(
          name: "Keyboard focus indicator color",
          usedFor:
            "The ring that appears around the currently focused control when using the keyboard for interface navigation.",
          light: .init("0067F4", alpha: 0.5),
          dark: .init("1A9FFF", alpha: 0.5)),

      MacOsColorName
        .labelColor:
        PaletteColor(
          name: "Label Color",
          usedFor: "The text of a label containing primary content.",
          light: .init("000000", alpha: 0.85),
          dark: .init("FFFFFF", alpha: 0.85)),

      MacOsColorName
        .linkColor:
        PaletteColor(
          name: "Link Color",
          usedFor: "A link to other content.",
          light: .init("0068DA"),
          dark: .init("419CFF")),

      MacOsColorName
        .placeholderTextColor:
        PaletteColor(
          name: "Placeholder Text Color",
          usedFor: "A placeholder string in a control or text view.",
          light: .init("000000", alpha: 0.25),
          dark: .init("FFFFFF", alpha: 0.25)),

      MacOsColorName
        .quaternaryLabelColor:
        PaletteColor(
          name: "Quaternary label color",
          usedFor:
            "The text of a label of lesser importance than a tertiary label such as watermark text.",
          light: .init("000000", alpha: 0.1),
          dark: .init("FFFFFF", alpha: 0.1)),

      MacOsColorName
        .scrubberTexturedBackgroundColor:
        PaletteColor(
          name: "Scrubber textured background color",
          usedFor: "The background of a scrubber in the Touch Bar.",
          light: .init("FFFFFF"),
          dark: .init("2D2D2D")),

      MacOsColorName
        .secondaryLabelColor:
        PaletteColor(
          name: "Secondary label color",
          usedFor:
            "The text of a label of lesser importance than a normal label such as a label used to represent a subheading or additional information.",
          light: .init("000000", alpha: 0.5),
          dark: .init("FFFFFF", alpha: 0.55)),

      MacOsColorName
        .selectedContentBackgroundColor:
        PaletteColor(
          name: "Selected content background color",
          usedFor: "The background for selected content in a key window or view.",
          light: .init("0063E1"),
          dark: .init("0A84FF")),

      MacOsColorName
        .selectedControlColor:
        PaletteColor(
          name: "Selected control color",
          usedFor: "The surface of a selected control.",
          light: .init("B3D7FF"),
          dark: .init("3F638B")),

      MacOsColorName
        .selectedControlTextColor:
        PaletteColor(
          name: "Selected control text color",
          usedFor: "The text of a selected control.",
          light: .init("000000", alpha: 0.85),
          dark: .init("FFFFFF", alpha: 0.85)),

      MacOsColorName
        .selectedMenuItemTextColor:
        PaletteColor(
          name: "Selected menu item text color",
          usedFor: "The text of a selected menu.",
          light: .init("FFFFFF"),
          dark: .init("FFFFFF")),

      MacOsColorName
        .selectedTextBackgroundColor:
        PaletteColor(
          name: "Selected text background color",
          usedFor: "The background of selected text.",
          light: .init("B3D7FF"),
          dark: .init("3F638B")),

      MacOsColorName
        .selectedTextColor:
        PaletteColor(
          name: "Selected text color",
          usedFor: "Selected text.",
          light: .init("000000"),
          dark: .init("FFFFFF")),

      MacOsColorName
        .separatorColor:
        PaletteColor(
          name: "Separator color",
          usedFor: "A separator between different sections of content.",
          light: .init("000000", alpha: 0.1),
          dark: .init("FFFFFF", alpha: 0.1)),

      MacOsColorName
        .shadowColor:
        PaletteColor(
          name: "Shadow Color",
          usedFor: "The virtual shadow cast by a raised object onscreen.",
          light: .init("000000"),
          dark: .init("000000")),

      MacOsColorName
        .tertiaryLabelColor:
        PaletteColor(
          name: "Tertiary label color",
          usedFor:
            "The text of a label of lesser importance than a secondary label such as a label used to represent disabled text.",
          light: .init("000000", alpha: 0.25),
          dark: .init("FFFFFF", alpha: 0.25)),

      MacOsColorName
        .textBackgroundColor:
        PaletteColor(
          name: "Text background color",
          usedFor: "Text background.",
          light: .init("FFFFFF"),
          dark: .init("1E1E1E")),

      MacOsColorName
        .textColor:
        PaletteColor(
          name: "Text color",
          usedFor: "The text in a document.",
          light: .init("000000"),
          dark: .init("FFFFFF")),

      MacOsColorName
        .underPageBackgroundColor:
        PaletteColor(
          name: "Under page background color",
          usedFor: "The background behind a document's content.",
          light: .init("969696", alpha: 0.9),
          dark: .init("282828", alpha: 0.9)),

      MacOsColorName
        .unemphasizedSelectedContentBackgroundColor:
        PaletteColor(
          name: "Unemphasized selected content background color",
          usedFor: "The selected content in a non-key window or view.",
          light: .init("DCDCDC"),
          dark: .init("464646")),

      MacOsColorName
        .unemphasizedSelectedTextBackgroundColor:
        PaletteColor(
          name: "Unemphasized selected text background color",
          usedFor: "A background for selected text in a non-key window or view.",
          light: .init("DCDCDC"),
          dark: .init("464646")),

      MacOsColorName
        .unemphasizedSelectedTextColor:
        PaletteColor(
          name: "Unemphasized selected text color",
          usedFor: "Selected text in a non-key window or view.",
          light: .init("000000"),
          dark: .init("FFFFFF")),

      MacOsColorName
        .windowBackgroundColor:
        PaletteColor(
          name: "Window background color",
          usedFor: "The background of a window.",
          light: .init("ECECEC"),
          dark: .init("282828")),

      MacOsColorName
        .windowFrameTextColor:
        PaletteColor(
          name: "Window frame text color",
          usedFor: "The text in the window's titlebar area.",
          light: .init("000000"),
          dark: .init("FFFFFF")),
    ]
  }

  @MainActor
  public static func defaultAccess(style: InterfaceStyle) -> Palette<MacOsColorName> {
    .init { color -> PaletteColor in
      colors[color]
    }
  }
}
