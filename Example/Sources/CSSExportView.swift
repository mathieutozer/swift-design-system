//
//  CSSExportView.swift
//  DesignSystemExample
//

import DesignSystem
import SwiftUI

struct CSSExportView: View {
  @Environment(ThemeManager.self) private var manager

  private var css: String { manager.activeTheme.toCSS() }

  var body: some View {
    VStack(alignment: .leading, spacing: 0) {
      HStack {
        Text("CSS for \(manager.activeTheme.name)").font(.headline)
        Spacer()
        Button("Copy") { copy(css) }
      }
      .padding()

      ScrollView([.vertical, .horizontal]) {
        Text(css)
          .font(.system(.caption, design: .monospaced))
          .textSelection(.enabled)
          .frame(maxWidth: .infinity, alignment: .leading)
          .padding()
      }
    }
    .navigationTitle("CSS Export")
  }

  private func copy(_ string: String) {
    #if os(macOS)
      NSPasteboard.general.clearContents()
      NSPasteboard.general.setString(string, forType: .string)
    #else
      UIPasteboard.general.string = string
    #endif
  }
}
