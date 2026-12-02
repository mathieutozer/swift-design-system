//
//  StepsView.swift
//  DesignSystem
//
//  A control for visualizing and stepping layout constant values.
//

import SwiftUI

public struct StepsView: View {

  @Binding var constants: Const

  public var body: some View {
    VStack(spacing: 1) {
      ScrollView(.vertical) {
        VStack(spacing: constants.small) {
          ForEach(Step.allCases, id: \.self) { i in
            Rectangle()
              .frame(width: constants.stepValues[i], height: constants.stepValues[i])
              .overlay(
                Text("\(Int(constants.stepValues[i]!))")
                  .foregroundColor(.white)
              )
          }
        }
      }
    }
    .padding()
  }
}
