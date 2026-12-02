//
//  Typography.swift
//  DesignSystem
//
//  Unified semantic text styles whose concrete sizes may differ per platform,
//  with Dynamic Type support.
//

import SwiftUI

#if os(macOS)
import AppKit
#else
import UIKit
#endif

// https://developer.apple.com/design/human-interface-guidelines/ios/visual-design/typography/
public enum MacOSSystemTextStyle: String, Sendable {
  case largeTitle
  case title1
  case title2
  case title3
  case headline
  case subheadline
  case body
  case callout
  case footnote
  case caption1
  case caption2
}

public func dynamicSizeFor(_ size: ContentSizeCategory) -> DynamicSize {
  switch size {
  case .extraSmall:
    return .xSmall
  case .small:
    return .small
  case .medium:
    return .medium
  case .large:
    return .large
  case .extraLarge:
    return .xLarge
  case .extraExtraLarge:
    return .xxLarge
  case .extraExtraExtraLarge:
    return .xxxLarge
  case .accessibilityMedium:
    return .ax1
  case .accessibilityLarge:
    return .ax2
  case .accessibilityExtraLarge:
    return .ax3
  case .accessibilityExtraExtraLarge:
    return .ax4
  case .accessibilityExtraExtraExtraLarge:
    return .ax5
  @unknown default:
    return .large
  }
}

public enum DynamicSize: String, Codable, CaseIterable, Equatable, Sendable {
  //  Dynamic Type Sizes
  //  Dynamic Type provides additional flexibility by letting readers choose their preferred text size. Here are the weight, size, and leading values for each text style at different Dynamic Type sizes.
  case xSmall
  case small
  case medium
  /// Large is default
  case large
  case xLarge
  case xxLarge
  case xxxLarge

  //  Larger Accessibility Type Sizes
  //  In addition to the standard dynamic type sizes, the system offers a number of even larger sizes for users with accessibility needs. Here are the weight, size, and leading values for each text style at the larger accessibility type sizes.
  case ax1
  case ax2
  case ax3
  case ax4
  case ax5
}

/// Convenience for defining your own type-safe size sets.
/// Note: the size mapping currently applies to iOS Dynamic Type only.
/// https://developer.apple.com/design/human-interface-guidelines/ios/visual-design/typography/
public func defaultSizeMappingFor(_ textStyle: MacOSSystemTextStyle) -> SizeMapping {
  switch textStyle {
  case .largeTitle:
    return .init(
      sizes: [31, 32, 33, 34, 36, 38, 40, 44, 48, 52, 56, 60],
      leading: [38, 39, 40, 41, 43, 46, 48, 52, 57, 61, 66, 70])
  case .title1:
    return .init(
      sizes: [25, 26, 27, 28, 30, 32, 34, 38, 43, 48, 53, 58],
      leading: [31, 32, 33, 34, 37, 39, 41, 46, 51, 57, 62, 68])
  case .title2:
    return .init(
      sizes: [19, 20, 21, 22, 24, 26, 28, 34, 39, 44, 50, 56],
      leading: [24, 25, 26, 28, 30, 32, 34, 41, 47, 57, 59, 66])
  case .title3:
    return .init(
      sizes: [17, 18, 19, 20, 22, 24, 26, 31, 37, 43, 49, 55],
      leading: [22, 23, 24, 25, 28, 30, 32, 38, 44, 51, 58, 65])
  case .headline:
    return .init(
      sizes: [14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53],
      leading: [19, 20, 21, 22, 24, 26, 29, 34, 40, 48, 56, 62])
  case .body:
    return .init(
      sizes: [14, 15, 16, 17, 19, 21, 23, 28, 33, 40, 47, 53],
      leading: [19, 20, 21, 22, 24, 26, 29, 34, 40, 48, 56, 62])
  case .callout:
    return .init(
      sizes: [13, 14, 15, 16, 18, 20, 22, 26, 32, 38, 44, 51],
      leading: [18, 19, 20, 21, 23, 25, 28, 32, 39, 46, 52, 60])
  case .subheadline:
    return .init(
      sizes: [12, 13, 14, 15, 17, 19, 21, 25, 30, 36, 42, 49],
      leading: [16, 18, 19, 20, 22, 24, 28, 31, 37, 43, 50, 58])
  case .footnote:
    return .init(
      sizes: [12, 12, 12, 13, 15, 17, 19, 23, 27, 33, 38, 44],
      leading: [16, 16, 16, 18, 20, 22, 24, 28, 33, 40, 46, 52])
  case .caption1:
    return .init(
      sizes: [11, 11, 11, 12, 14, 16, 18, 22, 26, 32, 37, 43],
      leading: [13, 13, 13, 16, 19, 21, 23, 28, 32, 39, 44, 51])
  case .caption2:
    return .init(
      sizes: [11, 11, 11, 12, 14, 15, 17, 20, 24, 29, 34, 40],
      leading: [13, 13, 13, 13, 18, 20, 22, 25, 30, 35, 41, 48])
  }
}

public enum Weight: String, Codable, Equatable {
  case ultraLight
  case thin
  case light
  case regular
  case medium
  case semibold
  case bold
  case heavy
  case black
}

// macOS Use SF Pro Text for text 19 points or smaller, and SF Pro Display for text 20 points or larger.

@MainActor
public protocol SystemTextStyle {
  var largeTitle: Fnt { get }
  var title1: Fnt { get }
  var title2: Fnt { get }
  var title3: Fnt { get }
  var body: Fnt { get }
  var headline: Fnt { get }
  var subheadline: Fnt { get }
  var callout: Fnt { get }
  var footnote: Fnt { get }
  var caption1: Fnt { get }
  var caption2: Fnt { get }
}

struct Availability<T: Codable>: Codable {
  let style: T
  let weights: [Weight]  // allowed font weights for this style, first is default and preferred
}

// returns wrappers for system font styles
// intentionally setting the base as 1 so that it is clear that it gets transformed when accessed publicly
@MainActor
extension SystemTextStyle {
  public var largeTitle: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .largeTitle))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular),
      sizeMapping: defaultSizeMappingFor(.largeTitle), weights: [.regular])
    #endif
  }
  public var title1: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .title1))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular), sizeMapping: defaultSizeMappingFor(.title1),
      weights: [.regular])
    #endif
  }

  public var title2: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .title2))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular), sizeMapping: defaultSizeMappingFor(.title2),
      weights: [.regular])
    #endif
  }

  public var title3: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .title3))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular), sizeMapping: defaultSizeMappingFor(.title3),
      weights: [.regular])
    #endif
  }

  public var body: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .body))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular), sizeMapping: defaultSizeMappingFor(.body),
      weights: [.regular])
    #endif
  }

  public var headline: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .headline))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular),
      sizeMapping: defaultSizeMappingFor(.headline), weights: [.bold])
    #endif
  }

  public var subheadline: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .subheadline))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular),
      sizeMapping: defaultSizeMappingFor(.subheadline), weights: [.regular])
    #endif
  }

  public var callout: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .callout))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular),
      sizeMapping: defaultSizeMappingFor(.callout), weights: [.regular])
    #endif
  }

  public var footnote: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .footnote))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular),
      sizeMapping: defaultSizeMappingFor(.footnote), weights: [.regular])
    #endif
  }

  public var caption1: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .caption1))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular),
      sizeMapping: defaultSizeMappingFor(.caption1), weights: [.regular])
    #endif
  }

  public var caption2: Fnt {
    #if os(iOS)
    return .init(base: .preferredFont(forTextStyle: .caption2))
    #else
    return Fnt(
      base: .systemFont(ofSize: 1, weight: .regular),
      sizeMapping: defaultSizeMappingFor(.caption2), weights: [.medium])
    #endif
  }
}

public struct SizeMapping: Codable, Equatable, Sendable {
  public var sizes: [Int]
  public var leading: [Int]

  public init(sizes: [Int], leading: [Int]) {
    self.sizes = sizes
    self.leading = leading
  }
}

extension Weight {
  #if os(macOS)
  var systemWeight: NSFont.Weight {
    switch self {
    case .regular:
      return .regular
    case .ultraLight:
      return .ultraLight
    case .thin:
      return .thin
    case .light:
      return .light
    case .medium:
      return .medium
    case .semibold:
      return .semibold
    case .bold:
      return .bold
    case .heavy:
      return .heavy
    case .black:
      return .black
    }
  }
  #endif
}

/* This key is used with a trait dictionary to get the normalized weight value as an NSNumber. The valid value range is from -1.0 to 1.0. The value of 0.0 corresponds to the regular or medium font weight.
*/
// APPKIT_EXTERN NSFontDescriptorTraitKey NSFontWeightTrait;

public func indexOf(_ dynamicSize: DynamicSize) -> Int {
  switch dynamicSize {
  case .xSmall:
    return 0
  case .small:
    return 1
  case .medium:
    return 2
  case .large:
    return 3
  case .xLarge:
    return 4
  case .xxLarge:
    return 5
  case .xxxLarge:
    return 6
  case .ax1:
    return 7
  case .ax2:
    return 8
  case .ax3:
    return 9
  case .ax4:
    return 10
  case .ax5:
    return 11
  }
}

public struct Fnt {
  // used as the base, is sized appropriately elsewhere
  private let useBaseDirect: Bool
  private let useSystemFont: Bool
  // if set, kerning will be applied
  public let kerning: CGFloat?

  private let name: String
  private let sizeMapping: SizeMapping
  // allowed weights, ordered by preference (ie first is default for this text style)
  private let weights: [Weight]

  #if os(macOS)
  @MainActor
  private let base: NSFont
  @MainActor
  public func font(_ size: DynamicSize) -> NSFont? {
    if useBaseDirect {
      return base
    }

    let size = sizeMapping.sizes[indexOf(size)]

    if useSystemFont {
      return NSFont.systemFont(
        ofSize: CGFloat(size), weight: (weights.first ?? .regular).systemWeight)
    }

    let font = NSFont(name: name, size: CGFloat(size))
    return font
  }

  @MainActor
  public init(base: NSFont, sizeMapping: SizeMapping, weights: [Weight]) {
    self.base = base
    self.name = base.fontName
    self.sizeMapping = sizeMapping
    self.weights = weights
    self.useBaseDirect = false
    self.kerning = nil
    self.useSystemFont = false
  }

  @MainActor
  public init(
    systemFontWith sizeMapping: SizeMapping,
    weights: [Weight],
    kerning: CGFloat? = nil
  ) {
    self.kerning = kerning
    self.useBaseDirect = false
    self.useSystemFont = true
    self.base = NSFont.systemFont(ofSize: 1, weight: .regular)  // doesn't get used
    self.name = base.fontName
    self.sizeMapping = sizeMapping
    self.weights = weights
  }

  #else

  private let base: UIFont
  public func font(_ size: DynamicSize) -> UIFont? {
    if useBaseDirect {
      return base
    }

    if useSystemFont {
      // use the system font with the custom size mapping
      // iOS yells at you if you try to access the system font by name telling you to use 'proper' apis
      return UIFont.systemFont(
        ofSize: CGFloat(sizeMapping.sizes[indexOf(size)]), weight: weights[0].uiFontWeight)
    }

    let size = sizeMapping.sizes[indexOf(size)]
    let font = UIFont(name: name, size: CGFloat(size))
    return font
  }

  public init(
    base: UIFont,
    sizeMapping: SizeMapping,
    weights: [Weight],
    kerning: CGFloat? = nil
  ) {
    self.kerning = kerning
    self.name = base.fontName
    self.base = base
    self.sizeMapping = sizeMapping
    self.weights = weights
    self.useBaseDirect = false
    self.useSystemFont = false
  }

  // iOS: use the system font size directly.
  public init(base: UIFont, kerning: CGFloat? = nil) {
    self.kerning = kerning
    self.useBaseDirect = true
    self.useSystemFont = false
    self.base = base
    self.name = base.fontName
    self.sizeMapping = defaultSizeMappingFor(.largeTitle)
    self.weights = [.regular]
  }

  public init(systemFontWith sizeMapping: SizeMapping, weights: [Weight], kerning: CGFloat? = nil) {
    self.kerning = kerning
    self.useBaseDirect = false
    self.useSystemFont = true
    self.base = UIFont.systemFont(ofSize: 1, weight: .regular)  // doesn't get used
    self.name = base.fontName
    self.sizeMapping = sizeMapping
    self.weights = weights
  }

  #endif
}

// Call-site API. A new font must be added as a text style limited to certain weights, with a
// complete set of Dynamic Type sizes specified explicitly and tied to a specific size category.
public struct FontAccess<T>: Equatable, Sendable where T: Sendable {
  public static func == (lhs: FontAccess<T>, rhs: FontAccess<T>) -> Bool {
    lhs.sizeCategory == rhs.sizeCategory
  }

  public var sizeCategory: DynamicSize
  var font: @MainActor (_ textStyle: T) -> Fnt

  @MainActor
  public func kerning(for textStyle: T) -> CGFloat {
    let fnt = self.font(textStyle)
    if fnt.kerning != nil {
      return fnt.kerning!
    }
    return 0
  }

  // assume regular or whatever is first in the fnt weight allowances
  #if os(macOS)
  @MainActor
  public subscript(textStyle: T) -> NSFont {
    let fnt = self.font(textStyle)
    if let fontWithWeight = fnt.font(.large) {
      return fontWithWeight
    }
    return .boldSystemFont(ofSize: 10)
  }
  #else

  @MainActor
  public subscript(textStyle: T) -> UIFont {
    let fnt = self.font(textStyle)
    if let fontWithWeight = fnt.font(sizeCategory) {
      return fontWithWeight
    }
    return .boldSystemFont(ofSize: 10)
  }

  #endif

  @MainActor
  public subscript(textStyle: T) -> Font {
    let fnt = self.font(textStyle)
    if let fontWithWeight = fnt.font(sizeCategory) {
      return Font(fontWithWeight)
    }
    return .body
  }

  @MainActor
  public subscript(textStyle: T) -> FontModifier {
    let fnt = self.font(textStyle)
    if let fontWithWeight = fnt.font(sizeCategory) {
      let font = Font(fontWithWeight)
      let modifier = FontModifier(font: font)
      return modifier
    }
    return FontModifier(font: .subheadline)
  }

  public init(_ sizeCategory: DynamicSize, font: @MainActor @escaping (T) -> Fnt) {
    self.sizeCategory = sizeCategory
    self.font = font
  }

  public init(_ sizeCategory: ContentSizeCategory, font: @MainActor @escaping (T) -> Fnt) {
    self.sizeCategory = DynamicSize(sizeCategory: sizeCategory)
    self.font = font
  }
}

public struct FontModifier: ViewModifier {
  let font: Font
  public init(font: Font) {
    self.font = font
  }
  public func body(content: Content) -> some View {
    content
      .font(font)
  }
}

// func getScaledFont(forFont name: String, textStyle: NSFontTextStyle) -> NSFont {
//  NSFont
//    let userFont =  UIFontDescriptor.preferredFontDescriptor(withTextStyle: textStyle)
//    let pointSize = userFont.pointSize
//    guard let customFont = UIFont(name: name, size: pointSize) else {
//        fatalError("""
//    Failed to load the "\(name)" font.
//    Make sure the font file is included in the project and the font name is spelled correctly.
//    """
//        )
//    }
//    return UIFontMetrics.default.scaledFont(for: customFont)
// }

// SwiftUI helpers.
extension DynamicSize {
  public init(sizeCategory: ContentSizeCategory) {
    switch sizeCategory {
    case .extraSmall:
      self = .xSmall
    case .small:
      self = .small
    case .medium:
      self = .medium
    case .large:
      self = .large
    case .extraLarge:
      self = .xLarge
    case .extraExtraLarge:
      self = .xxLarge
    case .extraExtraExtraLarge:
      self = .xxxLarge
    case .accessibilityMedium:
      self = .ax1
    case .accessibilityLarge:
      self = .ax2
    case .accessibilityExtraLarge:
      self = .ax3
    case .accessibilityExtraExtraLarge:
      self = .ax4
    case .accessibilityExtraExtraExtraLarge:
      self = .ax5
    @unknown default:
      // A category added by a newer OS: fall back to the default size.
      self = .large
    }
  }
}

#if os(iOS)

extension Weight {
  public var uiFontWeight: UIFont.Weight {
    switch self {
    case .bold:
      return .bold
    case .ultraLight:
      return .ultraLight
    case .thin:
      return .thin
    case .light:
      return .light
    case .regular:
      return .regular
    case .medium:
      return .medium
    case .semibold:
      return .semibold
    case .heavy:
      return .heavy
    case .black:
      return .black
    }
  }
}

#endif

public struct FontExample {
  #if os(iOS)
  let font: UIFont
  #else
  let font: NSFont
  #endif
  let string: String
  let name: String

  #if os(iOS)
  public init(font: UIFont, string: String, name: String) {
    self.font = font
    self.string = string
    self.name = name
  }
  #else
  public init(font: NSFont, string: String, name: String) {
    self.font = font
    self.string = string
    self.name = name
  }
  #endif
}

public struct ExamplesView: View {
  let examples: [FontExample]
  public var body: some View {
    List(examples, id: \.name) { example in
      FontExampleView(fontExample: example)
    }
  }

  public init(examples: [FontExample]) {
    self.examples = examples
  }
}

public struct FontExampleView: View {
  let fontExample: FontExample

  public var body: some View {
    VStack(alignment: .leading) {
      Text(fontExample.string)
        .font(Font(fontExample.font))
      Text(fontExample.name)
        .font(.caption)
    }
  }
}

#if os(iOS)
@MainActor
func exampleFor(_ style: iOSTextStyle, size: ContentSizeCategory) -> FontExample {
  //  for family in UIFont.familyNames.sorted() {
  //    let names = UIFont.fontNames(forFamilyName: family)
  //    print("Family: \(family) Font names: \(names)")
  //  }

  let fontbook = iOSFontBook()
  let access = FontAccess<iOSTextStyle>(
    .init(sizeCategory: size), font: fontbook.fontAccess)
  return FontExample(font: access[style], string: style.rawValue, name: style.rawValue)
}

#else

@MainActor
func exampleFor(_ style: macOSTextStyle, size: ContentSizeCategory) -> FontExample {
  let fontbook = macOSFontBook()
  let access = FontAccess<macOSTextStyle>(
    .init(sizeCategory: size), font: fontbook.fontAccess)
  return FontExample(font: access[style], string: style.rawValue, name: style.rawValue)
}
#endif

struct Typography_Previews: PreviewProvider {

  @Environment(\.sizeCategory) static var sizeCategory

  static var previews: some View {
    #if os(iOS)
    return ExamplesView(
      examples: iOSTextStyle.allCases.map({ exampleFor($0, size: sizeCategory) }))
    #else
    return ExamplesView(
      examples: macOSTextStyle.allCases.map({ exampleFor($0, size: sizeCategory) }))
    #endif
  }
}
