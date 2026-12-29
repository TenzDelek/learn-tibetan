// Draws the app icon: the letter ཀ in white on the brand gradient.
// Usage: swift make-icon.swift <NotoSerifTibetan.ttf> <output.png>
import AppKit
import CoreText

let arguments = CommandLine.arguments
guard arguments.count == 3 else {
    print("usage: swift make-icon.swift <font.ttf> <output.png>")
    exit(1)
}
CTFontManagerRegisterFontsForURL(URL(fileURLWithPath: arguments[1]) as CFURL, .process, nil)

let side = 1024
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: side, height: side, bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!

// The same three blues as Theme.gradient, dark at the top-left.
let colors = [
    CGColor(srgbRed: 0.09, green: 0.22, blue: 0.62, alpha: 1),
    CGColor(srgbRed: 0.18, green: 0.42, blue: 1, alpha: 1),
    CGColor(srgbRed: 0.55, green: 0.8, blue: 1, alpha: 1),
]
let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 0.55, 1])!
context.drawLinearGradient(gradient, start: CGPoint(x: 0, y: side), end: CGPoint(x: side, y: 0), options: [])

let font = CTFontCreateWithName("NotoSerifTibetan-Regular" as CFString, 600, nil)
let text = NSAttributedString(string: "ཀ", attributes: [
    .font: font,
    .foregroundColor: NSColor.white,
])
let line = CTLineCreateWithAttributedString(text)
let bounds = CTLineGetBoundsWithOptions(line, .useGlyphPathBounds)
context.setShadow(offset: CGSize(width: 0, height: -14), blur: 44,
                  color: CGColor(srgbRed: 0.04, green: 0.12, blue: 0.4, alpha: 0.4))
context.textPosition = CGPoint(x: (CGFloat(side) - bounds.width) / 2 - bounds.minX,
                               y: (CGFloat(side) - bounds.height) / 2 - bounds.minY)
CTLineDraw(line, context)

let image = NSBitmapImageRep(cgImage: context.makeImage()!)
try image.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: arguments[2]))
