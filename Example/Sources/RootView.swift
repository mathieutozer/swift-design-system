//
//  RootView.swift
//  DesignSystemExample
//

import DesignSystem
import SwiftUI

enum ShowcaseSection: String, CaseIterable, Identifiable {
  case themes = "Themes"
  case gallery = "Token Gallery"
  case editor = "Theme Editor"
  case css = "CSS Export"
  var id: String { rawValue }
  var icon: String {
    switch self {
    case .themes: "paintpalette"
    case .gallery: "square.grid.2x2"
    case .editor: "slider.horizontal.3"
    case .css: "curlybraces"
    }
  }
}

struct RootView: View {
  @Environment(ThemeManager.self) private var manager
  @Environment(\.openWindow) private var openWindow
  // Optional selection: the single-selection List initializer is only available
  // with an optional binding on iOS (macOS allows non-optional, iOS does not).
  @State private var selection: ShowcaseSection? = .themes

  var body: some View {
    NavigationSplitView {
      List(ShowcaseSection.allCases, selection: $selection) { section in
        Label(section.rawValue, systemImage: section.icon).tag(section)
      }
      .navigationTitle("DesignSystem")
    } detail: {
      switch selection ?? .themes {
      case .themes: ThemePickerView()
      case .gallery: TokenGalleryView()
      case .editor: ThemeEditorView()
      case .css: CSSExportView()
      }
    }
    // The theme is applied at the App scene (ExampleApp). It propagates here
    // via @Environment(\.design); live edits update through @Observable. No
    // `.id(...)` here — that would reset editor state when beginEditing forks.
    #if os(macOS)
      // Pop the detachable live preview alongside the main window at launch.
      .task { openWindow(id: PreviewWindow.id) }
    #endif
  }
}
