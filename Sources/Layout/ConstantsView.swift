//
//  ConstantsView.swift
//  DesignSystem
//
//  Visualizes a set of layout constants.
//

import SwiftUI

/// Visualize a set of constants for layout.
public struct ConstantsView: View {

  @State var constants: Const

  public var body: some View {
    VStack {
      ConstantsEditorView(const: $constants)
      HStack {
        StepsView(constants: $constants)
          .frame(width: self.constants.widthFor(columns: 1))
        ScrollView(.horizontal) {
          HStack(spacing: 1) {
            ForEach(0...5, id: \.self) { i in
              ColumnView()
                .frame(width: constants.widthFor(columns: i))
                .overlay(
                  Text("Column \(i)")
                    .foregroundColor(.white)
                )
            }
          }
        }
      }
    }
    .padding()
  }
}

struct ColumnView: View {
  var body: some View {
    Rectangle()
  }
}

public struct ConstantsView_Previews: PreviewProvider {
  public static var previews: some View {
    ConstantsView(constants: .init())
  }
}
