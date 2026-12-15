//
//  VolumeMaterial.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeMaterial {
    let light: Color
    let base: Color
    let shade: Color

    var fill: EllipticalGradient {
        .init(colors: [light, base, shade], center: Constants.lightCenter, startRadiusFraction: .zero, endRadiusFraction: Constants.reach)
    }
}

private extension Constants {
    static let lightCenter: UnitPoint = .init(x: 0.38, y: 0.3)
    static let reach: CGFloat = 0.95
}
