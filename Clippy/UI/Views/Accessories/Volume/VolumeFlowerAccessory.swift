//
//  VolumeFlowerAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeFlowerAccessory: View {
    var body: some View {
        ZStack {
            ForEach(Constants.petalAngles, id: \.self) { angle in
                VolumeShape(Ellipse(), material: Constants.petal, gloss: Constants.gloss)
                    .frame(width: Constants.petalSize.width, height: Constants.petalSize.height)
                    .offset(y: Constants.petalY)
                    .rotationEffect(.degrees(angle))
            }
            VolumeShape(Circle(), material: Constants.heart, gloss: Constants.gloss)
                .frame(width: Constants.heartSize, height: Constants.heartSize)
        }
    }
}

private extension Constants {
    static let petal: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.8, blue: 0.88),
        base: .init(red: 1, green: 0.52, blue: 0.68),
        shade: .init(red: 0.82, green: 0.3, blue: 0.48)
    )
    static let heart: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.95, blue: 0.6),
        base: .init(red: 1, green: 0.82, blue: 0.22),
        shade: .init(red: 0.85, green: 0.6, blue: 0.08)
    )
    static let gloss: Double = 0.55
    static let petalAngles: [Double] = [0, 72, 144, 216, 288]
    static let petalSize: CGSize = .init(width: 6, height: 8)
    static let petalY: CGFloat = -4
    static let heartSize: CGFloat = 5
}
