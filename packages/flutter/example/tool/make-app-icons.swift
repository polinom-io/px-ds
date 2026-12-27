// Renders the iOS app icon from the official Polinom.io app icon SVGs, one 1024 px image per
// system appearance; Xcode makes every size from them. The Android icon is a vector,
// res/drawable. The logo files are only read: the corners are squared in memory, because iOS
// rounds them itself. macOS only, no third-party code. Run from the example folder:
//   swift tool/make-app-icons.swift
import AppKit

let logos = "../../../assets/logos/px"
let iconSet = "ios/Runner/Assets.xcassets/AppIcon.appiconset"
let pixels = 1024

func fail(_ message: String) -> Never {
  FileHandle.standardError.write("make-app-icons: \(message)\n".data(using: .utf8)!)
  exit(1)
}

for (source, output) in [("px-app-icon-light.svg", "icon-light.png"), ("px-app-icon.svg", "icon-dark.png")] {
  guard var svg = try? String(contentsOfFile: "\(logos)/\(source)", encoding: .utf8) else { fail("cannot read \(source)") }
  guard let corners = svg.range(of: "rx=\"28\"") else { fail("no rounded tile in \(source)") }
  svg.replaceSubrange(corners, with: "rx=\"0\"")
  guard
    let image = NSImage(data: Data(svg.utf8)),
    let context = CGContext(
      data: nil, width: pixels, height: pixels, bitsPerComponent: 8, bytesPerRow: 0,
      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)
  else { fail("cannot draw \(source)") }
  NSGraphicsContext.current = NSGraphicsContext(cgContext: context, flipped: false)
  image.draw(in: NSRect(x: 0, y: 0, width: pixels, height: pixels))
  guard
    let bitmap = context.makeImage(),
    let png = NSBitmapImageRep(cgImage: bitmap).representation(using: .png, properties: [:])
  else { fail("cannot encode \(output)") }
  do { try png.write(to: URL(fileURLWithPath: "\(iconSet)/\(output)")) } catch { fail("cannot write \(output)") }
}
