#!/usr/bin/env swift
/// Generates the DMG background image (560×340 @2x = 1120×680 px).
/// Run once locally: swift scripts/make-dmg-background.swift
/// Output: scripts/dmg-background.png

import AppKit
import CoreGraphics
import CoreText

let width: CGFloat  = 1120   // 560 logical @2x
let height: CGFloat = 680    // 340 logical @2x

let colorSpace = CGColorSpaceCreateDeviceRGB()
let ctx = CGContext(
    data: nil,
    width:  Int(width),
    height: Int(height),
    bitsPerComponent: 8,
    bytesPerRow: 0,
    space: colorSpace,
    bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
)!

// ── Background gradient (deep space) ────────────────────────────────────────
let bgColors = [
    CGColor(red: 0.04, green: 0.04, blue: 0.10, alpha: 1),
    CGColor(red: 0.02, green: 0.02, blue: 0.07, alpha: 1),
]
let bgGradient = CGGradient(
    colorsSpace: colorSpace,
    colors: bgColors as CFArray,
    locations: [0, 1]
)!
ctx.drawLinearGradient(
    bgGradient,
    start: CGPoint(x: 0, y: height),
    end:   CGPoint(x: 0, y: 0),
    options: []
)

// ── Nebula blobs ─────────────────────────────────────────────────────────────
func drawNebula(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat,
                r: CGFloat, g: CGFloat, b: CGFloat, alpha: CGFloat) {
    let nebulaColors = [
        CGColor(red: r, green: g, blue: b, alpha: alpha),
        CGColor(red: r, green: g, blue: b, alpha: 0),
    ]
    let nebulaGrad = CGGradient(
        colorsSpace: colorSpace,
        colors: nebulaColors as CFArray,
        locations: [0, 1]
    )!
    ctx.saveGState()
    ctx.translateBy(x: cx, y: cy)
    ctx.scaleBy(x: 1, y: ry / rx)
    ctx.drawRadialGradient(
        nebulaGrad,
        startCenter: .zero, startRadius: 0,
        endCenter:   .zero, endRadius: rx,
        options: [.drawsBeforeStartLocation, .drawsAfterEndLocation]
    )
    ctx.restoreGState()
}

drawNebula(cx: width * 0.3,  cy: height * 0.6,  rx: 320, ry: 160, r: 0.15, g: 0.10, b: 0.45, alpha: 0.35)
drawNebula(cx: width * 0.75, cy: height * 0.35, rx: 280, ry: 140, r: 0.05, g: 0.20, b: 0.45, alpha: 0.30)
drawNebula(cx: width * 0.5,  cy: height * 0.5,  rx: 400, ry: 200, r: 0.10, g: 0.08, b: 0.30, alpha: 0.20)

// ── Stars (deterministic LCG) ─────────────────────────────────────────────────
var seed: UInt64 = 0xDEADBEEF_CAFEF00D
func lcg() -> CGFloat {
    seed = seed &* 6364136223846793005 &+ 1442695040888963407
    return CGFloat(seed >> 33) / CGFloat(1 << 31)
}

for _ in 0..<220 {
    let x       = lcg() * width
    let y       = lcg() * height
    let size    = lcg() * 1.4 + 0.4
    let opacity = lcg() * 0.55 + 0.15
    ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: opacity))
    ctx.fillEllipse(in: CGRect(x: x - size/2, y: y - size/2, width: size, height: size))
}

// Feature stars with colour
let featureStars: [(x: CGFloat, y: CGFloat, s: CGFloat, r: CGFloat, g: CGFloat, b: CGFloat)] = [
    (0.18, 0.72, 3.0, 0.70, 0.88, 1.00),
    (0.62, 0.22, 2.8, 1.00, 0.72, 0.40),
    (0.44, 0.55, 2.4, 0.78, 0.55, 1.00),
    (0.82, 0.68, 3.2, 0.85, 0.92, 1.00),
    (0.28, 0.38, 2.2, 1.00, 0.60, 0.70),
]
for fs in featureStars {
    ctx.setFillColor(CGColor(red: fs.r, green: fs.g, blue: fs.b, alpha: 0.90))
    let s = fs.s
    ctx.fillEllipse(in: CGRect(x: fs.x * width - s/2, y: fs.y * height - s/2, width: s, height: s))
}

// ── Arrow between icons ───────────────────────────────────────────────────────
// Icons at logical (140,170) and (420,170) → @2x (280,340) and (840,340) in CG coords (y from bottom)
let arrowY: CGFloat = 340
let arrowColor = CGColor(red: 1, green: 1, blue: 1, alpha: 0.28)
ctx.setStrokeColor(arrowColor)
ctx.setLineWidth(4)
ctx.setLineCap(.round)
ctx.move(to: CGPoint(x: 390, y: arrowY))
ctx.addLine(to: CGPoint(x: 740, y: arrowY))
ctx.strokePath()
ctx.setFillColor(arrowColor)
ctx.move(to: CGPoint(x: 768, y: arrowY))
ctx.addLine(to: CGPoint(x: 738, y: arrowY + 14))
ctx.addLine(to: CGPoint(x: 738, y: arrowY - 14))
ctx.closePath()
ctx.fillPath()

// ── Instruction text ──────────────────────────────────────────────────────────
let instrFont = CTFontCreateWithName("HelveticaNeue-Light" as CFString, 24, nil)
let instrAttrs: [CFString: Any] = [
    kCTFontAttributeName: instrFont,
    kCTForegroundColorAttributeName: CGColor(red: 1, green: 1, blue: 1, alpha: 0.45),
]
let instrStr = CFAttributedStringCreate(nil, "After installing, open FocusNotch from Applications" as CFString, instrAttrs as CFDictionary)!
let instrLine = CTLineCreateWithAttributedString(instrStr)
var ascent: CGFloat = 0, descent: CGFloat = 0, leading: CGFloat = 0
let instrWidth = CTLineGetTypographicBounds(instrLine, &ascent, &descent, &leading)
ctx.textPosition = CGPoint(x: (width - instrWidth) / 2, y: 55)
CTLineDraw(instrLine, ctx)

// ── Save PNG ──────────────────────────────────────────────────────────────────
let image = ctx.makeImage()!
let dest = CGImageDestinationCreateWithURL(
    URL(fileURLWithPath: "scripts/dmg-background.png") as CFURL,
    "public.png" as CFString,
    1, nil
)!
CGImageDestinationAddImage(dest, image, nil)
CGImageDestinationFinalize(dest)
print("✓ scripts/dmg-background.png written (\(Int(width))×\(Int(height)) px)")
