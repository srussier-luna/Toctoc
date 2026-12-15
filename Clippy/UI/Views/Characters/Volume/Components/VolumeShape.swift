//
//  VolumeShape.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeShape<S: Shape>: View {
    let shape: S
    let material: VolumeMaterial
    let gloss: Double

    init(_ shape: S, material: VolumeMaterial, gloss: Double = 0.5) {
        self.shape = shape
        self.material = material
        self.gloss = gloss
    }

    var body: some View {
        shape
            .fill(material.fill)
            .overlay {
                shape.fill(.linearGradient(colors: [.clear, material.shade.opacity(Constants.occlusionOpacity)], startPoint: .center, endPoint: .bottom))
            }
            .overlay {
                shape.fill(
                    EllipticalGradient(
                        colors: [.white.opacity(gloss), .white.opacity(.zero)],
                        center: Constants.glossCenter,
                        startRadiusFraction: .zero,
                        endRadiusFraction: Constants.glossReach
                    )
                )
            }
            .overlay {
                shape.stroke(material.shade.opacity(Constants.rimOpacity), lineWidth: Constants.rimWidth)
            }
    }
}

private extension Constants {
    static let occlusionOpacity: Double = 0.45
    static let glossCenter: UnitPoint = .init(x: 0.34, y: 0.22)
    static let glossReach: CGFloat = 0.32
    static let rimOpacity: Double = 0.55
    static let rimWidth: CGFloat = 0.6
}
