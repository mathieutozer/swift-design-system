//
//  ThemeEditorView.swift
//  DesignSystemExample
//

import DesignSystem
import SwiftUI

struct ThemeEditorView: View {
  @Environment(ThemeManager.self) private var manager
  @Environment(\.design) private var ds
  @State private var section: EditorSection = .colors
  @State private var showExport = false
  @State private var showImport = false
  @State private var importText = ""

  var body: some View {
    let theme = manager.activeTheme
    VStack(spacing: 0) {
      Picker("Section", selection: $section) {
        ForEach(EditorSection.allCases) { s in
          Label(s.rawValue, systemImage: s.icon).tag(s)
        }
      }
      .pickerStyle(.segmented)
      .padding()

      ScrollView {
        Group {
          switch section {
          case .colors: ColorEditorSection(colors: theme.colors)
          case .typography: TypographyEditorSection(typography: theme.typography)
          case .spacing: SpacingEditorSection(spacing: theme.spacing)
          case .radius: RadiusEditorSection(radius: theme.radius)
          case .shadows: ShadowEditorSection(shadows: theme.shadows)
          }
        }
        .padding()
        // Editing is gated behind the Edit button, which forks built-in themes
        // into a custom copy first — so the shared singletons are never mutated.
        // Disable the controls (not the ScrollView) so the editor still scrolls
        // when not editing.
        .disabled(!manager.isEditing)
      }
    }
    // The editor chrome itself adopts the active theme, so edits restyle it live.
    .frame(maxWidth: .infinity, maxHeight: .infinity)
    .background(ds.colors.background)
    .navigationTitle("Editor — \(theme.name)")
    .toolbar {
      if manager.isEditing {
        Button("Save") { manager.commitEditing() }
        Button("Cancel", role: .cancel) { manager.cancelEditing() }
      } else {
        Button("Edit") { manager.beginEditing() }
      }
      Button("Export JSON") { showExport = true }
      Button("Import JSON") { showImport = true }
      #if os(macOS)
        OpenPreviewWindowButton()
      #endif
    }
    .sheet(isPresented: $showExport) {
      ExportJSONSheet(json: theme.toJSON() ?? "{}")
    }
    .sheet(isPresented: $showImport) {
      ImportJSONSheet(json: $importText) { imported in
        _ = manager.newCustomTheme(basedOn: imported)
      }
    }
  }
}
