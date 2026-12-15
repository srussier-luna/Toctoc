//
//  VolumePlantFlower.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumePlantFlower: View {
    var body: some View {
        ZStack {
            ForEach(Constants.petalAngles, id: \.self) { angle in
                VolumeShape(Ellipse(), material: Constants.petal, gloss: Constants.gloss)
                    .frame(width: Constants.petalSize.width, height: Constants.petalSize.height)
                    .offset(y: Constants.petalY)
                    .rotationEffect(.degrees(angle))
            }
            VolumeShape(Circle(), material: Constants.heart, gloss: Constants.heartGloss)
                .frame(width: Constants.heartSize, height: Constants.heartSize)
        }
    }
}

private extension Constants {
    static let petal: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.82, blue: 0.9),
        base: .init(red: 1, green: 0.5, blue: 0.68),
        shade: .init(red: 0.82, green: 0.26, blue: 0.46)
    )
    static let heart: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.96, blue: 0.62),
        base: .init(red: 1, green: 0.82, blue: 0.2),
        shade: .init(red: 0.86, green: 0.58, blue: 0.06)
    )
    static let gloss: Double = 0.5
    static let heartGloss: Double = 0.7
    static let petalAngles: [Double] = [0, 72, 144, 216, 288]
    static let petalSize: CGSize = .init(width: 5.5, height: 7)
    static let petalY: CGFloat = -3.5
    static let heartSize: CGFloat = 4.5
}
