//
//  Constants.swift
//  DesignSystem
//
//  Layout constants: dimensions and grid/spacing values.
//

import Foundation

#if os(iOS)
import UIKit
#endif

public struct Dimensions: Codable, Equatable {
  public struct Axis: Codable, Equatable {
    public var min: CGFloat
    public var max: CGFloat
    public var ideal: CGFloat

    public init(min: CGFloat = 0, max: CGFloat = .infinity, ideal: CGFloat? = nil) {
      self.min = min
      self.max = max
      if let ideal {
        self.ideal = ideal
      } else {
        self.ideal = (min + max) / 2
      }
    }
  }

  public var width = Axis()
  public var height = Axis()

  public init(width: Axis = Axis(), height: Axis = Axis()) {
    self.width = width
    self.height = height
  }
}

public enum Step: Int, Codable, Equatable, CaseIterable {
  case none = 0
  case smallest = 1
  case smallest2 = 2
  case smallest3 = 3
  case small = 4
  case small2 = 5
  case small3 = 6
  case medium = 7
  case medium2 = 8
  case large = 9
  case large2 = 10
  case large3 = 11
  case largest = 12

  public func value(_ steps: Int) -> CGFloat {
    CGFloat(rawValue * steps)
  }
}

@MainActor
public struct Const: Codable, Equatable {

  public var multiplier: Int = 20
  public var steps = 4
  public var golden = 1.6180339887498948 as CGFloat

  public var columnWidth: CGFloat { CGFloat(steps * multiplier) }

  public var none: CGFloat { Step.none.value(steps) }
  public var smallest: CGFloat { Step.smallest.value(steps) }
  public var smallest2: CGFloat { Step.smallest2.value(steps) }
  public var smallest3: CGFloat { Step.smallest3.value(steps) }
  public var small: CGFloat { Step.small.value(steps) }
  public var small2: CGFloat { Step.small2.value(steps) }
  public var small3: CGFloat { Step.small3.value(steps) }
  public var medium: CGFloat { Step.medium.value(steps) }
  public var medium2: CGFloat { Step.medium2.value(steps) }
  public var large: CGFloat { Step.large.value(steps) }
  public var large2: CGFloat { Step.large2.value(steps) }
  public var large3: CGFloat { Step.large3.value(steps) }
  public var largest: CGFloat { Step.largest.value(steps) }

  public var rowHeight: CGFloat { small }

  public var stepValues: [Step: CGFloat] {
    [
      .none: 0,
      .smallest: self.smallest,
      .smallest2: self.smallest2,
      .smallest3: self.smallest3,
      .small: self.small,
      .small2: self.small2,
      .small3: self.small3,
      .medium: self.medium,
      .medium2: self.medium2,
      .large: self.large,
      .large2: self.large2,
      .large3: self.large3,
      .largest: self.largest,
    ]
  }

  public init() {

  }

  public func widthFor(columns: Int) -> CGFloat {
    columnWidth * CGFloat(columns)
  }

  public func col(_ i: Int) -> CGFloat {
    widthFor(columns: i)
  }
}
