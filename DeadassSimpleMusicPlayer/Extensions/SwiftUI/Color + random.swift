//
//  Color + random.swift
//  DeadassSimpleMusicPlayer
//
//  Created by Ky on 2026-11-28.
//

import SwiftUI



public extension Color {
    
    static func random() -> Self {
        randomOklab()
    }
    
    
    static func randomOklab(
        lightness: ClosedRange<Double> = 0...1,
        chroma: ClosedRange<Double> = 0...0.33
    ) -> Color {
        let inGamut = 0.0...1.0
        while true {
            let L = Double.random(in: lightness)
            let C = Double.random(in: chroma)
            let hue = Double.random(in: 0..<(2 * .pi))
            let rgb = oklabToLinearSRGB(L: L, a: C * cos(hue), b: C * sin(hue))
            guard inGamut.contains(rgb.r),
                  inGamut.contains(rgb.g),
                  inGamut.contains(rgb.b)
                    else { continue }
            return Color(.sRGBLinear, red: rgb.r, green: rgb.g, blue: rgb.b)
        }
    }
}



private func oklabToLinearSRGB(L: Double, a: Double, b: Double) -> (r: Double, g: Double, b: Double) {
    let l = pow(L + 0.3963377774 * a + 0.2158037573 * b, 3)
    let m = pow(L - 0.1055613458 * a - 0.0638541728 * b, 3)
    let s = pow(L - 0.0894841775 * a - 1.2914855480 * b, 3)
    return (
        r:  4.0767416621 * l - 3.3077115913 * m + 0.2309699292 * s,
        g: -1.2684380046 * l + 2.6097574011 * m - 0.3413193965 * s,
        b: -0.0041960863 * l - 0.7034186147 * m + 1.7076147010 * s
    )
}
