//
//  ConstantsEditorView.swift
//  DesignSystem
//
//  Editing helpers for layout constants.
//

import SwiftUI

extension Const {
  var multiplierDouble: Double {
    get {
      Double(multiplier)
    }
    set {
      multiplier = Int(newValue)
    }
  }

  var stepsDouble: Double {
    get {
      Double(steps)
    }
    set {
      steps = Int(newValue)
    }
  }
}

struct ConstantsEditorView: View {
  @Binding var const: Const

  var body: some View {
    VStack {
      Slider(value: $const.multiplierDouble, in: 0...40) {
        Text("Multiplier: \(self.const.multiplier)")
      }
      Slider(value: $const.stepsDouble, in: 0...40) {
        Text("Steps: \(self.const.steps)")
      }
    }
  }
}

struct PreviewWrapper: View {
  @State var const = Const()

  var body: some View {
    ConstantsEditorView(const: $const)
  }
}

public struct ConstantsEditorView_Previews: PreviewProvider {

  public static var previews: some View {
    PreviewWrapper()
  }
}
