import XCTest

@testable import DesignSystem

/// In-memory ThemeStore for deterministic tests.
final class MemoryThemeStore: ThemeStore, @unchecked Sendable {
  var customs: [String: DesignSystemData] = [:]
  var selected: String?
  func loadCustomThemes() -> [DesignSystemData] { Array(customs.values) }
  func saveCustomTheme(_ data: DesignSystemData) { customs[data.id] = data }
  func deleteCustomTheme(id: String) { customs[id] = nil }
  func loadSelectedThemeID() -> String? { selected }
  func saveSelectedThemeID(_ id: String) { selected = id }
}

@MainActor
final class ThemeManagerTests: XCTestCase {
  func testStartsOnFirstBuiltInWhenNoSelection() {
    let m = ThemeManager(builtIn: DesignSystem.all, store: nil)
    XCTAssertEqual(m.activeTheme.id, DesignSystem.all.first?.id)
    XCTAssertEqual(m.availableThemes.count, DesignSystem.all.count)
  }

  func testSelectSwitchesActiveTheme() {
    let m = ThemeManager(builtIn: DesignSystem.all, store: nil)
    m.select(id: "vibrant")
    XCTAssertEqual(m.activeTheme.id, "vibrant")
  }

  func testNewCustomThemeIsAddedAndSelected() {
    let m = ThemeManager(builtIn: DesignSystem.all, store: nil)
    let count = m.customThemes.count
    let theme = m.newCustomTheme(basedOn: DesignSystem.macOS)
    XCTAssertEqual(m.customThemes.count, count + 1)
    XCTAssertTrue(theme.id.hasPrefix("custom-"))
    XCTAssertEqual(m.activeTheme.id, theme.id)
  }

  func testDeleteRemovesCustomButNotBuiltIn() {
    let m = ThemeManager(builtIn: DesignSystem.all, store: nil)
    let theme = m.newCustomTheme(basedOn: DesignSystem.macOS)
    m.delete(id: theme.id)
    XCTAssertFalse(m.customThemes.contains { $0.id == theme.id })
    let builtInCount = m.builtInThemes.count
    m.delete(id: "macOS")  // built-in: no-op
    XCTAssertEqual(m.builtInThemes.count, builtInCount)
  }

  func testEditingBuiltInForksAndDoesNotMutateSingleton() {
    let originalAccent = DesignSystem.macOS.colors.accent
    let m = ThemeManager(builtIn: DesignSystem.all, store: nil)
    m.select(id: "macOS")
    m.beginEditing()
    XCTAssertTrue(m.isEditing)
    XCTAssertTrue(m.activeTheme.id.hasPrefix("custom-"))  // forked
    m.activeTheme.colors.accent = .red
    m.commitEditing()
    XCTAssertFalse(m.isEditing)
    // The shared built-in singleton is untouched.
    XCTAssertEqual(DesignSystem.macOS.colors.accent, originalAccent)
  }

  func testCancelEditingRevertsCustomTheme() {
    let m = ThemeManager(builtIn: DesignSystem.all, store: nil)
    let theme = m.newCustomTheme(basedOn: DesignSystem.macOS)
    m.beginEditing()
    let before = theme.spacing.base
    m.activeTheme.spacing.base = before + 4
    m.cancelEditing()
    XCTAssertEqual(m.activeTheme.spacing.base, before, accuracy: 0.001)
  }

  func testFileThemeStoreRoundTrips() throws {
    let dir = URL(fileURLWithPath: NSTemporaryDirectory())
      .appendingPathComponent("ds-test-\(UUID().uuidString)")
    let defaults = UserDefaults(suiteName: "ds-test-\(UUID().uuidString)")!
    let store = FileThemeStore(directory: dir, defaults: defaults)

    let m1 = ThemeManager(builtIn: DesignSystem.all, store: store)
    let theme = m1.newCustomTheme(basedOn: DesignSystem.vibrant)
    m1.select(id: theme.id)

    // A fresh manager backed by the same store sees the custom theme + selection.
    let m2 = ThemeManager(builtIn: DesignSystem.all, store: store)
    XCTAssertTrue(m2.customThemes.contains { $0.id == theme.id })
    XCTAssertEqual(m2.activeTheme.id, theme.id)
  }
}
