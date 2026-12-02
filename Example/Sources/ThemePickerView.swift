//
//  ThemePickerView.swift
//  DesignSystemExample
//

import DesignSystem
import SwiftUI

struct ThemePickerView: View {
  @Environment(ThemeManager.self) private var manager
  @Environment(\.design) private var ds

  private let columns = [GridItem(.adaptive(minimum: 160), spacing: 16)]

  var body: some View {
    ScrollView {
      LazyVGrid(columns: columns, spacing: 16) {
        ForEach(manager.availableThemes) { theme in
          ThemeCard(theme: theme, isActive: theme.id == manager.activeTheme.id) {
            manager.select(id: theme.id)
          }
          .contextMenu {
            Button("Duplicate") { manager.duplicate(id: theme.id) }
            if !manager.builtInThemes.contains(where: { $0.id == theme.id }) {
              Button("Delete", role: .destructive) { manager.delete(id: theme.id) }
            }
          }
        }
      }
      .padding(20)
    }
    .background(ds.colors.background)
    .navigationTitle("Themes")
    .toolbar {
      Button {
        manager.newCustomTheme(basedOn: manager.activeTheme)
      } label: {
        Label("New Theme", systemImage: "plus")
      }
    }
  }
}

private struct ThemeCard: View {
  let theme: DesignSystem
  let isActive: Bool
  let action: () -> Void

  var body: some View {
    Button(action: action) {
      VStack(alignment: .leading, spacing: 8) {
        HStack(spacing: 6) {
          swatch(theme.colors.accent)
          swatch(theme.colors.surface)
          swatch(theme.colors.textPrimary)
          swatch(theme.colors.success)
        }
        Text(theme.name).font(.headline)
        Text(theme.id).font(.caption).foregroundStyle(.secondary)
      }
      .padding(12)
      .frame(maxWidth: .infinity, alignment: .leading)
      .background(Color.gray.opacity(0.08))
      .clipShape(RoundedRectangle(cornerRadius: 10))
      .overlay(
        RoundedRectangle(cornerRadius: 10)
          .stroke(isActive ? Color.accentColor : Color.clear, lineWidth: 2))
    }
    .buttonStyle(.plain)
  }

  private func swatch(_ color: Color) -> some View {
    RoundedRectangle(cornerRadius: 4).fill(color).frame(width: 24, height: 24)
      .overlay(RoundedRectangle(cornerRadius: 4).stroke(Color.black.opacity(0.1)))
  }
}
