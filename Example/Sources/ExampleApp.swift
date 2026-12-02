//
//  ExampleApp.swift
//  DesignSystemExample
//

import DesignSystem
import SwiftUI

@main
struct ExampleApp: App {
  @State private var manager = ThemeManager(
    builtIn: DesignSystem.all,
    store: FileThemeStore(appIdentifier: "com.example.designsystem"))

  var body: some Scene {
    WindowGroup {
      RootView()
        .environment(manager)
        .designSystem(manager.activeTheme)
    }
    #if os(macOS)
      .windowStyle(.titleBar)
    #endif

    // Detachable live preview (macOS): shares the same ThemeManager, so it
    // tracks the active theme and in-progress edits made in the main window.
    #if os(macOS)
      Window("Theme Preview", id: PreviewWindow.id) {
        PreviewWindowContent()
          .environment(manager)
          .designSystem(manager.activeTheme)
      }
      .windowResizability(.contentMinSize)
    #endif
  }
}
