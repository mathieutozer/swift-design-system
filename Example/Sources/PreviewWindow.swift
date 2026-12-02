//
//  PreviewWindow.swift
//  DesignSystemExample
//
//  A detachable live-preview window (macOS) so the theme can be watched while
//  it is edited in the main window.
//

import DesignSystem
import SwiftUI

enum PreviewWindow {
  static let id = "theme-preview"
}

/// Content of the detached preview window: a live `ThemePreviewView` that
/// reflects the active theme, including in-progress edits.
struct PreviewWindowContent: View {
  @Environment(ThemeManager.self) private var manager
  @Environment(\.design) private var ds

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      Text("Live Preview — \(manager.activeTheme.name)")
        .font(ds.typography.headline)
        .foregroundStyle(ds.colors.textPrimary)
        .padding(ds.spacing.md)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(ds.colors.surface)

      ThemePreviewView()
    }
    .frame(minWidth: 360, minHeight: 480)
  }
}

#if os(macOS)
  /// Toolbar button that opens the detached preview window (macOS only).
  struct OpenPreviewWindowButton: View {
    @Environment(\.openWindow) private var openWindow

    var body: some View {
      Button {
        openWindow(id: PreviewWindow.id)
      } label: {
        Label("Preview Window", systemImage: "rectangle.on.rectangle")
      }
      .help("Open the live preview in its own window")
    }
  }
#endif
