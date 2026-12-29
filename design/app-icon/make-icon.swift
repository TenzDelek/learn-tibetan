// Draws the app icon: the kid sticker leaning into the frame on the brand gradient.
// Usage: swift make-icon.swift <kid.svg> <output.png>
// The kid is built from kid.spec.json with the trazo skill's build_sticker.mjs.
import AppKit

let arguments = CommandLine.arguments
guard arguments.count == 3, let kid = NSImage(contentsOf: URL(fileURLWithPath: arguments[1])) else {
    print("usage: swift make-icon.swift <kid.svg> <output.png>")
    exit(1)
}

let side: CGFloat = 1024
let space = CGColorSpace(name: CGColorSpace.sRGB)!
let context = CGContext(data: nil, width: Int(side), height: Int(side), bitsPerComponent: 8, bytesPerRow: 0,
                        space: space, bitmapInfo: CGImageAlphaInfo.noneSkipLast.rawValue)!
// Work with y pointing down, like the sticker's own canvas.
context.translateBy(x: 0, y: side)
context.scaleBy(x: 1, y: -1)

// The same three blues as Theme.gradient, deepest at the top-left.
let colors = [
    CGColor(srgbRed: 0.16, green: 0.52, blue: 0.92, alpha: 1),
    CGColor(srgbRed: 0.30, green: 0.64, blue: 0.96, alpha: 1),
    CGColor(srgbRed: 0.50, green: 0.78, blue: 0.98, alpha: 1),
]
let gradient = CGGradient(colorsSpace: space, colors: colors as CFArray, locations: [0, 0.55, 1])!
context.drawLinearGradient(gradient, start: .zero, end: CGPoint(x: side, y: side), options: [])

// Where the kid's face sits. The head is bigger than the frame leaves room for and tilted,
// so the kid looks like they have just leaned into the picture.
let unit: CGFloat = 6.1                         // icon pixels per sticker unit (the sticker is 256 wide)
let faceInSticker = CGPoint(x: 128, y: 123)     // the middle of the face on the sticker's canvas
let faceInIcon = CGPoint(x: 650, y: 690)
let tilt: CGFloat = -16 * .pi / 180

context.translateBy(x: faceInIcon.x, y: faceInIcon.y)
context.rotate(by: tilt)
context.scaleBy(x: unit, y: unit)
context.translateBy(x: -faceInSticker.x, y: -faceInSticker.y)
context.setShadow(offset: CGSize(width: 0, height: -18), blur: 50,
                  color: CGColor(srgbRed: 0.04, green: 0.25, blue: 0.55, alpha: 0.35))

let graphics = NSGraphicsContext(cgContext: context, flipped: true)
NSGraphicsContext.current = graphics
kid.draw(in: CGRect(x: 0, y: 0, width: 256, height: 256), from: .zero, operation: .sourceOver, fraction: 1,
         respectFlipped: true, hints: nil)
graphics.flushGraphics()

let image = NSBitmapImageRep(cgImage: context.makeImage()!)
try image.representation(using: .png, properties: [:])!.write(to: URL(fileURLWithPath: arguments[2]))
