//
//  ThemeManager.swift
//  DesignSystem
//
//  A dependency-free, observable holder for the active theme plus built-in
//  and custom themes, with editing (snapshot/revert) and pluggable persistence.
//

import Foundation
import SwiftUI

// MARK: - Persistence

/// Pluggable persistence for custom themes + the selected theme id.
/// Keeps `ThemeManager` free of any filesystem assumptions.
public protocol ThemeStore: Sendable {
  func loadCustomThemes() -> [DesignSystemData]
  func saveCustomTheme(_ data: DesignSystemData)
  func deleteCustomTheme(id: String)
  func loadSelectedThemeID() -> String?
  func saveSelectedThemeID(_ id: String)
}

/// Stores custom themes as JSON files in a directory and the selected id in
/// `UserDefaults`. Suitable for app use (Application Support) or tests (temp dir).
public struct FileThemeStore: ThemeStore {
  private let directory: URL
  // UserDefaults is thread-safe but not marked Sendable; the store is itself stateless.
  nonisolated(unsafe) private let defaults: UserDefaults
  private let selectionKey: String

  /// Create a store rooted at an explicit directory (used by tests).
  public init(
    directory: URL,
    defaults: UserDefaults = .standard,
    selectionKey: String = "DesignSystem.selectedThemeID"
  ) {
    self.directory = directory
    self.defaults = defaults
    self.selectionKey = selectionKey
    try? FileManager.default.createDirectory(at: directory, withIntermediateDirectories: true)
  }

  /// Convenience: root under Application Support/<appIdentifier>/Themes.
  public init(appIdentifier: String, defaults: UserDefaults = .standard) {
    let base =
      FileManager.default
      .urls(for: .applicationSupportDirectory, in: .userDomainMask)
      .first ?? URL(fileURLWithPath: NSTemporaryDirectory())
    let dir = base.appendingPathComponent(appIdentifier).appendingPathComponent("Themes")
    self.init(
      directory: dir,
      defaults: defaults,
      selectionKey: "\(appIdentifier).selectedThemeID")
  }

  public func loadCustomThemes() -> [DesignSystemData] {
    let urls =
      (try? FileManager.default.contentsOfDirectory(
        at: directory, includingPropertiesForKeys: nil)) ?? []
    let decoder = JSONDecoder()
    return
      urls
      .filter { $0.pathExtension == "json" }
      .compactMap { try? decoder.decode(DesignSystemData.self, from: Data(contentsOf: $0)) }
  }

  public func saveCustomTheme(_ data: DesignSystemData) {
    let encoder = JSONEncoder()
    encoder.outputFormatting = [.prettyPrinted, .sortedKeys]
    guard let encoded = try? encoder.encode(data) else { return }
    try? encoded.write(to: directory.appendingPathComponent("\(data.id).json"))
  }

  public func deleteCustomTheme(id: String) {
    try? FileManager.default.removeItem(at: directory.appendingPathComponent("\(id).json"))
  }

  public func loadSelectedThemeID() -> String? {
    defaults.string(forKey: selectionKey)
  }

  public func saveSelectedThemeID(_ id: String) {
    defaults.set(id, forKey: selectionKey)
  }
}

// MARK: - ThemeManager

/// Observable holder for the active theme + built-in/custom themes.
///
/// Built-in themes are immutable shared singletons and are never edited in
/// place. Editing forks the active theme into a custom copy so the originals
/// stay intact.
@MainActor
@Observable
public final class ThemeManager {
  public private(set) var activeTheme: DesignSystem
  public private(set) var builtInThemes: [DesignSystem]
  public private(set) var customThemes: [DesignSystem]
  public private(set) var isEditing: Bool = false

  /// Built-in themes followed by custom themes.
  public var availableThemes: [DesignSystem] { builtInThemes + customThemes }

  private let store: ThemeStore?
  private var editingSnapshot: DesignSystemData?

  public init(builtIn: [DesignSystem] = DesignSystem.all, store: ThemeStore? = nil) {
    self.builtInThemes = builtIn
    self.store = store
    let loaded = (store?.loadCustomThemes() ?? []).map { DesignSystem.from(data: $0) }
    self.customThemes = loaded
    let all = builtIn + loaded
    let selectedID = store?.loadSelectedThemeID()
    self.activeTheme =
      all.first { $0.id == selectedID } ?? builtIn.first ?? DesignSystem.platformDefault
  }

  private func isBuiltIn(_ id: String) -> Bool {
    builtInThemes.contains { $0.id == id }
  }

  public func select(id: String) {
    guard let theme = availableThemes.first(where: { $0.id == id }) else { return }
    activeTheme = theme
    store?.saveSelectedThemeID(id)
  }

  /// Create a custom, editable copy of `base`, add it, persist it, and select it.
  @discardableResult
  public func newCustomTheme(basedOn base: DesignSystem) -> DesignSystem {
    let theme = Self.fork(base)
    customThemes.append(theme)
    store?.saveCustomTheme(theme.toData())
    select(id: theme.id)
    return theme
  }

  /// Duplicate any theme (built-in or custom) into a new custom theme.
  public func duplicate(id: String) {
    guard let theme = availableThemes.first(where: { $0.id == id }) else { return }
    newCustomTheme(basedOn: theme)
  }

  /// Delete a custom theme. Built-ins are protected (no-op).
  public func delete(id: String) {
    guard !isBuiltIn(id) else { return }
    customThemes.removeAll { $0.id == id }
    store?.deleteCustomTheme(id: id)
    if activeTheme.id == id {
      activeTheme = builtInThemes.first ?? DesignSystem.platformDefault
      store?.saveSelectedThemeID(activeTheme.id)
    }
  }

  /// Begin editing. If the active theme is built-in, fork it into a custom
  /// theme first so the shared singleton is never mutated.
  public func beginEditing() {
    if isBuiltIn(activeTheme.id) {
      newCustomTheme(basedOn: activeTheme)
    }
    editingSnapshot = activeTheme.toData()
    isEditing = true
  }

  /// Persist the current (mutated) custom theme and end editing.
  public func commitEditing() {
    store?.saveCustomTheme(activeTheme.toData())
    if let idx = customThemes.firstIndex(where: { $0.id == activeTheme.id }) {
      customThemes[idx] = activeTheme
    }
    editingSnapshot = nil
    isEditing = false
  }

  /// Revert edits to the snapshot taken at `beginEditing` and end editing.
  public func cancelEditing() {
    if let snapshot = editingSnapshot {
      let restored = DesignSystem.from(data: snapshot)
      if let idx = customThemes.firstIndex(where: { $0.id == restored.id }) {
        customThemes[idx] = restored
      }
      activeTheme = restored
    }
    editingSnapshot = nil
    isEditing = false
  }

  /// Build a fresh, uniquely-identified custom copy of a theme.
  private static func fork(_ base: DesignSystem) -> DesignSystem {
    DesignSystem(
      id: "custom-\(UUID().uuidString.prefix(8))",
      name: isDefaultName(base.name) ? "Custom Theme" : "\(base.name) Custom",
      colors: base.colors.copy(),
      typography: base.typography.copy(),
      spacing: base.spacing.copy(),
      radius: base.radius.copy(),
      shadows: base.shadows.copy())
  }

  private static func isDefaultName(_ name: String) -> Bool {
    ["macOS", "iOS", "iPad", "visionOS", "Compact", "Vibrant", "Editorial"].contains(name)
  }
}
