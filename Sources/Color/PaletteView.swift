//
//  PaletteView.swift
//  DesignSystem
//
//  A view to visualize a color system represented by a `Palette`.
//

import SwiftUI

/// A view to visualize a color system represented by a `Palette`.
public struct PaletteView: View {

  let colors: [PaletteColor]

  public init(colors: [PaletteColor]) {
    self.colors = colors
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 15) {
      ForEach(colors) { color in
        PaletteColorView(color: color)
      }
    }
  }
}

public struct PaletteColorView: View {
  let color: PaletteColor
  let swatchHeight = 60 as CGFloat

  public init(color: PaletteColor) {
    self.color = color
  }

  public var body: some View {
    VStack(alignment: .leading, spacing: 5) {
      Text(color.name)
        .font(.headline)
      HStack {
        VStack(spacing: 4) {
          Rectangle()
            .frame(height: swatchHeight)
            .foregroundColor(Color(color.color(InterfaceStyle.light)))
          ColorInfo(
            color: color,
            style: .light
          )
        }
        VStack(spacing: 4) {
          Rectangle()
            .frame(height: swatchHeight)
            .foregroundColor(Color(color.color(InterfaceStyle.dark)))
          ColorInfo(
            color: color,
            style: .dark
          )
        }
      }
      Text(color.usedFor)
        .font(.subheadline)
    }
  }
}

struct ColorInfo: View {
  let color: PaletteColor
  let style: InterfaceStyle
  var body: some View {
    Text("\(color.info(style))")
      .font(.system(.footnote, design: .monospaced))
  }
}

public struct ColorView_Previews: PreviewProvider {
  public static var previews: some View {
    PaletteView(
      colors: MacOsColorName.colorsLib.map({ $0.value })
    )
    .previewLayout(.sizeThatFits)
    .padding()
    .background(Color(.lightGray))
  }
}
