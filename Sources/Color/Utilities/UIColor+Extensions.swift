//
//  UIColor+Extensions.swift
//  DesignSystem
//
//  Hex conversion helpers for UIColor (iOS).
//

#if os(iOS)

import UIKit

extension UIColor {
  func hex() -> String {
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    getRed(&r, green: &g, blue: &b, alpha: &a)
    let rgb: Int = (Int)(r * 255) << 16 | (Int)(g * 255) << 8 | (Int)(b * 255) << 0
    return String(format: "#%06x", rgb)
  }
}

extension String {

  var color: UIColor {
    let hex = trimmingCharacters(in: CharacterSet.alphanumerics.inverted)

    if #available(iOS 13, *) {
      guard let int = Scanner(string: hex).scanInt32(representation: .hexadecimal) else {
        return #colorLiteral(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
      }

      let a: Int32
      let r: Int32
      let g: Int32
      let b: Int32
      switch hex.count {
      case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)  // RGB (12-bit)
      case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)  // RGB (24-bit)
      case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)  // ARGB (32-bit)
      default: (a, r, g, b) = (255, 0, 0, 0)
      }

      return UIColor(
        red: CGFloat(r) / 255.0, green: CGFloat(g) / 255.0, blue: CGFloat(b) / 255.0,
        alpha: CGFloat(a) / 255.0)

    } else {
      var int = UInt32()

      Scanner(string: hex).scanHexInt32(&int)
      let a: UInt32
      let r: UInt32
      let g: UInt32
      let b: UInt32
      switch hex.count {
      case 3: (a, r, g, b) = (255, (int >> 8) * 17, (int >> 4 & 0xF) * 17, (int & 0xF) * 17)  // RGB (12-bit)
      case 6: (a, r, g, b) = (255, int >> 16, int >> 8 & 0xFF, int & 0xFF)  // RGB (24-bit)
      case 8: (a, r, g, b) = (int >> 24, int >> 16 & 0xFF, int >> 8 & 0xFF, int & 0xFF)  // ARGB (32-bit)
      default: (a, r, g, b) = (255, 0, 0, 0)
      }

      return UIColor(
        red: CGFloat(r) / 255.0, green: CGFloat(g) / 255.0, blue: CGFloat(b) / 255.0,
        alpha: CGFloat(a) / 255.0)
    }
  }
}

extension UIColor {
  convenience init(hexString: String, alpha: CGFloat = 1.0) {
    var hexString: String = hexString.trimmingCharacters(in: CharacterSet.whitespacesAndNewlines)
    if hexString.hasPrefix("#") {
      hexString = String(hexString.dropFirst())
    }
    let scanner = Scanner(string: hexString)
    var color: UInt64 = 0
    scanner.scanHexInt64(&color)
    let mask = 0x0000_00FF
    let r = Int(color >> 16) & mask
    let g = Int(color >> 8) & mask
    let b = Int(color) & mask
    let red = CGFloat(r) / 255.0
    let green = CGFloat(g) / 255.0
    let blue = CGFloat(b) / 255.0
    self.init(red: red, green: green, blue: blue, alpha: alpha)
  }
  func toHexString() -> String {
    var r: CGFloat = 0
    var g: CGFloat = 0
    var b: CGFloat = 0
    var a: CGFloat = 0
    getRed(&r, green: &g, blue: &b, alpha: &a)
    let rgb: Int = (Int)(r * 255) << 16 | (Int)(g * 255) << 8 | (Int)(b * 255) << 0
    return String(format: "#%06x", rgb)
  }
}

#endif
