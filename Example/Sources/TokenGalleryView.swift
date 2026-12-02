//
//  TokenGalleryView.swift
//  DesignSystemExample
//

import DesignSystem
import SwiftUI

struct TokenGalleryView: View {
  var body: some View {
    // ThemePreviewView (from the DesignSystem package) renders cards, semantic
    // colors, and the text hierarchy using the active theme via @Environment(\.design).
    ThemePreviewView()
      .navigationTitle("Token Gallery")
  }
}
