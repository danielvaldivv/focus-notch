#!/usr/bin/env swift
/// Generates GalaxyBackground@1x (340×420) and @2x (680×840) PNGs.
/// Run: swift scripts/make-notch-background.swift
/// Output: Sources/FocusNotch/Resources/GalaxyBackground@1x.png
///         Sources/FocusNotch/Resources/GalaxyBackground@2x.png

import AppKit
import CoreGraphics

func render(scale: Int) {
    let logicalW: CGFloat = 340
    let logicalH: CGFloat = 420
    let w = logicalW * CGFloat(scale)
    let h = logicalH * CGFloat(scale)

    let cs = CGColorSpaceCreateDeviceRGB()
    let ctx = CGContext(
        data: nil, width: Int(w), height: Int(h),
        bitsPerComponent: 8, bytesPerRow: 0, space: cs,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!

    // Background — pure black
    ctx.setFillColor(CGColor(red: 0, green: 0, blue: 0, alpha: 1))
    ctx.fill(CGRect(x: 0, y: 0, width: w, height: h))

    // Nebula blobs
    func nebula(cx: CGFloat, cy: CGFloat, rx: CGFloat, ry: CGFloat,
                r: CGFloat, g: CGFloat, b: CGFloat, alpha: CGFloat) {
        let colors = [CGColor(red: r, green: g, blue: b, alpha: alpha),
                      CGColor(red: r, green: g, blue: b, alpha: 0)]
        let grad = CGGradient(colorsSpace: cs, colors: colors as CFArray, locations: [0,1])!
        ctx.saveGState()
        ctx.translateBy(x: cx * w, y: cy * h)
        ctx.scaleBy(x: 1, y: ry / rx)
        ctx.drawRadialGradient(grad,
            startCenter: .zero, startRadius: 0,
            endCenter: .zero, endRadius: rx * w,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])
        ctx.restoreGState()
    }

    nebula(cx: 0.25, cy: 0.55, rx: 0.55, ry: 0.35, r: 0.15, g: 0.10, b: 0.45, alpha: 0.06)
    nebula(cx: 0.78, cy: 0.30, rx: 0.50, ry: 0.30, r: 0.05, g: 0.18, b: 0.45, alpha: 0.05)
    nebula(cx: 0.50, cy: 0.50, rx: 0.70, ry: 0.45, r: 0.10, g: 0.08, b: 0.30, alpha: 0.04)

    // Stars — deterministic LCG
    var seed: UInt64 = 0xDEADBEEF_CAFEF00D
    func lcg() -> CGFloat {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return CGFloat(seed >> 33) / CGFloat(1 << 31)
    }
    for _ in 0..<90 {
        let x    = lcg() * w
        let y    = lcg() * h
        let sz   = lcg() * 1.2 + 0.4
        let op   = lcg() * 0.45 + 0.10
        ctx.setFillColor(CGColor(red: 1, green: 1, blue: 1, alpha: op))
        ctx.fillEllipse(in: CGRect(x: x - sz/2, y: y - sz/2, width: sz, height: sz))
    }

    // Feature stars with colour
    let stars: [(x: CGFloat, y: CGFloat, s: CGFloat, r: CGFloat, g: CGFloat, b: CGFloat)] = [
        (0.12, 0.22, 2.0, 0.70, 0.88, 1.00),
        (0.78, 0.15, 1.8, 1.00, 0.72, 0.40),
        (0.55, 0.65, 1.6, 0.78, 0.55, 1.00),
        (0.33, 0.40, 2.2, 0.85, 0.92, 1.00),
        (0.88, 0.55, 1.5, 1.00, 0.60, 0.70),
        (0.20, 0.78, 1.8, 0.95, 0.97, 1.00),
    ]
    for s in stars {
        ctx.setFillColor(CGColor(red: s.r, green: s.g, blue: s.b, alpha: 0.90))
        let sz = s.s * CGFloat(scale)
        ctx.fillEllipse(in: CGRect(x: s.x * w - sz/2, y: s.y * h - sz/2, width: sz, height: sz))
    }

    let image = ctx.makeImage()!
    let suffix = scale == 1 ? "" : "@\(scale)x"
    let url = URL(fileURLWithPath: "Sources/FocusNotch/Resources/GalaxyBackground\(suffix).png")
    let dest = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, image, nil)
    CGImageDestinationFinalize(dest)
    print("✓ \(url.lastPathComponent)  (\(Int(w))×\(Int(h)) px)")
}

try? FileManager.default.createDirectory(
    atPath: "Sources/FocusNotch/Resources",
    withIntermediateDirectories: true)

render(scale: 1)
render(scale: 2)
