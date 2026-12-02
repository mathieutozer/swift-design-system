//
//  main.swift
//  DesignSystemCSSExport
//
//  Writes a CSS custom-property stylesheet for every built-in theme.
//  Usage: swift run DesignSystemCSSExport [output-directory]
//  Default output directory: themes/css
//

import DesignSystem
import Foundation

MainActor.assumeIsolated {
  let outDir = CommandLine.arguments.dropFirst().first ?? "themes/css"
  let dirURL = URL(fileURLWithPath: outDir, isDirectory: true)
  do {
    try FileManager.default.createDirectory(at: dirURL, withIntermediateDirectories: true)
  } catch {
    FileHandle.standardError.write(Data("Failed to create \(outDir): \(error)\n".utf8))
    exit(1)
  }

  for theme in DesignSystem.all {
    let css = theme.toCSS()
    let fileURL = dirURL.appendingPathComponent("\(theme.id).css")
    do {
      try css.write(to: fileURL, atomically: true, encoding: .utf8)
      print("wrote \(fileURL.path)")
    } catch {
      FileHandle.standardError.write(Data("Failed to write \(fileURL.path): \(error)\n".utf8))
      exit(1)
    }
  }
}
