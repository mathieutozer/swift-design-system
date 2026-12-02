//
//  DefaultStyles.swift
//  DesignSystem
//
//  Default platform text styles and their mappings.
//

public enum iOSTextStyle: String, CaseIterable, Sendable {
  case headline
  case caption1
  // ...
}

#if os(iOS)
import UIKit

@MainActor
public struct iOSFontBook {
  public init() {}

  public var fontAccess: @MainActor (iOSTextStyle) -> Fnt {
    {
      style in
      switch style {
      case .caption1:
        return UIFont.preferredFont(forTextStyle: .caption1).fnt
      case .headline:
        return UIFont.preferredFont(forTextStyle: .headline).fnt
      }
    }
  }
}

extension UIFont {
  var fnt: Fnt {
    .init(base: self)
  }
}

#else
import Cocoa

public enum macOSTextStyle: String, CaseIterable, Sendable {
  case largeTitle
  case title1
  case title2
  case title3
  case headline
  case body
  case callout
  case subheadline
  case footnote
  case caption1
  case caption2
}

@MainActor
public struct macOSFontBook {
  public init() {}

  public var fontAccess: @MainActor (macOSTextStyle) -> Fnt {
    {
      style in
      switch style {
      case .largeTitle:
        return .init(systemFontWith: defaultSizeMappingFor(.largeTitle), weights: [.regular])
      case .title1:
        return .init(systemFontWith: defaultSizeMappingFor(.title1), weights: [.regular])
      case .title2:
        return .init(systemFontWith: defaultSizeMappingFor(.title2), weights: [.regular])
      case .title3:
        return .init(systemFontWith: defaultSizeMappingFor(.title3), weights: [.regular])
      case .headline:
        return .init(systemFontWith: defaultSizeMappingFor(.headline), weights: [.bold])
      case .body:
        return .init(systemFontWith: defaultSizeMappingFor(.body), weights: [.regular])
      case .callout:
        return .init(systemFontWith: defaultSizeMappingFor(.callout), weights: [.regular])
      case .subheadline:
        return .init(systemFontWith: defaultSizeMappingFor(.subheadline), weights: [.regular])
      case .footnote:
        return .init(systemFontWith: defaultSizeMappingFor(.footnote), weights: [.regular])
      case .caption1:
        return .init(systemFontWith: defaultSizeMappingFor(.caption1), weights: [.medium])
      case .caption2:
        return .init(systemFontWith: defaultSizeMappingFor(.caption2), weights: [.regular])
      }
    }
  }
}

#endif
