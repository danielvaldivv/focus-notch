#!/usr/bin/env swift
/// Generates FocusNotch app icon at all required macOS sizes.
/// Run: swift scripts/make-app-icon.swift
/// Output: FocusNotch/Assets.xcassets/AppIcon.appiconset/

import AppKit
import CoreGraphics

let outputDir = "FocusNotch/Assets.xcassets/AppIcon.appiconset"

// All required sizes (logical size × scale)
let sizes: [(logical: Int, scale: Int)] = [
    (16, 1), (16, 2),
    (32, 1), (32, 2),
    (128, 1), (128, 2),
    (256, 1), (256, 2),
    (512, 1), (512, 2),
]

func renderIcon(size: Int) -> CGImage {
    let w = CGFloat(size)
    let h = CGFloat(size)
    let cs = CGColorSpaceCreateDeviceRGB()

    let ctx = CGContext(
        data: nil, width: size, height: size,
        bitsPerComponent: 8, bytesPerRow: 0, space: cs,
        bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue
    )!

    // ── Deep space background gradient ───────────────────────────────────────
    let bgColors = [
        CGColor(red: 0.03, green: 0.02, blue: 0.10, alpha: 1),
        CGColor(red: 0.01, green: 0.01, blue: 0.06, alpha: 1),
    ]
    let bgGrad = CGGradient(colorsSpace: cs, colors: bgColors as CFArray, locations: [0, 1])!
    ctx.drawLinearGradient(bgGrad,
        start: CGPoint(x: 0, y: h), end: CGPoint(x: w, y: 0), options: [])

    // ── Very subtle center glow — just a hint of depth ───────────────────────
    let glowColors = [
        CGColor(red: 0.25, green: 0.15, blue: 0.55, alpha: 0.18),
        CGColor(red: 0.0,  green: 0.0,  blue: 0.0,  alpha: 0),
    ]
    let glowGrad = CGGradient(colorsSpace: cs, colors: glowColors as CFArray, locations: [0, 1])!
    ctx.drawRadialGradient(glowGrad,
        startCenter: CGPoint(x: w * 0.5, y: h * 0.5), startRadius: 0,
        endCenter:   CGPoint(x: w * 0.5, y: h * 0.5), endRadius: w * 0.5,
        options: [.drawsAfterEndLocation])

    // ── Star field — deterministic LCG ────────────────────────────────────────
    var seed: UInt64 = 0xDEADBEEF_CAFEF00D
    func lcg() -> CGFloat {
        seed = seed &* 6364136223846793005 &+ 1442695040888963407
        return CGFloat(seed >> 33) / CGFloat(1 << 31)
    }

    // Small background stars — brighter, slightly larger
    let starCount = max(70, size / 5)
    for _ in 0..<starCount {
        let x  = lcg() * w
        let y  = lcg() * h
        let sz = (lcg() * 1.6 + 0.6) * CGFloat(size) / 512
        let op = lcg() * 0.50 + 0.30
        ctx.setFillColor(CGColor(red: 0.88, green: 0.93, blue: 1.0, alpha: op))
        ctx.fillEllipse(in: CGRect(x: x - sz/2, y: y - sz/2, width: sz, height: sz))
    }

    // ── Feature stars — bright pastel colours, sharp and minimal ─────────────
    let s = CGFloat(size) / 512
    let featureStars: [(x: CGFloat, y: CGFloat, sz: CGFloat,
                        r: CGFloat, g: CGFloat, b: CGFloat, glow: CGFloat)] = [
        // Brightest star — off-center upper-left
        (0.32, 0.68, 10.0, 0.92, 0.96, 1.00, 32),
        // Second bright — lower-right
        (0.72, 0.28,  7.5, 0.55, 0.88, 1.00, 22),
        // Lavender — top-right corner
        (0.82, 0.76,  6.0, 0.88, 0.62, 1.00, 18),
        // Mint — lower-left
        (0.18, 0.22,  5.5, 0.40, 1.00, 0.78, 16),
        // Rose — right edge
        (0.88, 0.50,  5.0, 1.00, 0.55, 0.72, 15),
        // Gold — bottom center
        (0.55, 0.15,  4.5, 1.00, 0.88, 0.45, 13),
        // Teal — upper center
        (0.45, 0.82,  4.0, 0.30, 0.95, 0.80, 12),
        // Peach — left mid
        (0.12, 0.45,  3.5, 1.00, 0.78, 0.55, 10),
        // Ice blue small
        (0.65, 0.62,  3.0, 0.60, 0.85, 1.00,  9),
        // Warm white small
        (0.38, 0.38,  2.5, 1.00, 0.96, 0.88,  7),
    ]

    for fs in featureStars {
        let px = fs.x * w
        let py = fs.y * h
        let sz = fs.sz * s
        let glow = fs.glow * s

        // Glow halo
        let glowColors = [
            CGColor(red: fs.r, green: fs.g, blue: fs.b, alpha: 0.35),
            CGColor(red: fs.r, green: fs.g, blue: fs.b, alpha: 0),
        ]
        let glowGrad = CGGradient(colorsSpace: cs, colors: glowColors as CFArray, locations: [0, 1])!
        ctx.drawRadialGradient(glowGrad,
            startCenter: CGPoint(x: px, y: py), startRadius: 0,
            endCenter: CGPoint(x: px, y: py), endRadius: glow,
            options: [.drawsBeforeStartLocation, .drawsAfterEndLocation])

        // Star core
        ctx.setFillColor(CGColor(red: fs.r, green: fs.g, blue: fs.b, alpha: 0.95))
        ctx.fillEllipse(in: CGRect(x: px - sz/2, y: py - sz/2, width: sz, height: sz))

        // Diffraction spikes on all feature stars
        let spike = glow * 1.1
        let spikeAlpha = sz > 5 * s ? 0.45 : 0.25
        ctx.setStrokeColor(CGColor(red: fs.r, green: fs.g, blue: fs.b, alpha: spikeAlpha))
        ctx.setLineWidth(max(0.5, s * 0.7))
        ctx.move(to: CGPoint(x: px - spike, y: py))
        ctx.addLine(to: CGPoint(x: px + spike, y: py))
        ctx.move(to: CGPoint(x: px, y: py - spike))
        ctx.addLine(to: CGPoint(x: px, y: py + spike))
        ctx.strokePath()
    }

    // ── Subtle vignette ───────────────────────────────────────────────────────
    let vigColors = [
        CGColor(red: 0, green: 0, blue: 0, alpha: 0),
        CGColor(red: 0, green: 0, blue: 0, alpha: 0.55),
    ]
    let vigGrad = CGGradient(colorsSpace: cs, colors: vigColors as CFArray, locations: [0.55, 1])!
    ctx.drawRadialGradient(vigGrad,
        startCenter: CGPoint(x: w/2, y: h/2), startRadius: 0,
        endCenter: CGPoint(x: w/2, y: h/2), endRadius: w * 0.72,
        options: [.drawsAfterEndLocation])

    return ctx.makeImage()!
}

// Generate all sizes
for (logical, scale) in sizes {
    let px = logical * scale
    let image = renderIcon(size: px)
    let suffix = scale == 1 ? "" : "@\(scale)x"
    let filename = "icon_\(logical)x\(logical)\(suffix).png"
    let url = URL(fileURLWithPath: "\(outputDir)/\(filename)")
    let dest = CGImageDestinationCreateWithURL(url as CFURL, "public.png" as CFString, 1, nil)!
    CGImageDestinationAddImage(dest, image, nil)
    CGImageDestinationFinalize(dest)
    print("✓ \(filename)  (\(px)×\(px) px)")
}

print("\nDone! All icons saved to \(outputDir)/")
