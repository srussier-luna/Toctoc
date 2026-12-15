//
//  VolumeStarfishAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeStarfishAccessory: View {
    var body: some View {
        ZStack {
            VolumeShape(VolumeStarfishShape(), material: Constants.skin, gloss: Constants.gloss)
            ForEach(Constants.bumps, id: \.width) { bump in
                VolumeShape(Circle(), material: Constants.bump, gloss: Constants.bumpGloss)
                    .frame(width: Constants.bumpSize, height: Constants.bumpSize)
                    .offset(bump)
            }
        }
        .frame(width: Constants.side, height: Constants.side)
    }
}

private extension Constants {
    static let skin: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.78, blue: 0.45),
        base: .init(red: 0.98, green: 0.52, blue: 0.2),
        shade: .init(red: 0.78, green: 0.3, blue: 0.1)
    )
    static let bump: VolumeMaterial = .init(
        light: .white,
        base: .init(red: 1, green: 0.88, blue: 0.7),
        shade: .init(red: 0.94, green: 0.64, blue: 0.4)
    )
    static let gloss: Double = 0.55
    static let bumpGloss: Double = 0.8
    static let side: CGFloat = 40
    static let bumpSize: CGFloat = 3
    static let bumps: [CGSize] = [
        .init(width: 0, height: -10),
        .init(width: 9.5, height: -3.1),
        .init(width: 5.9, height: 8.1),
        .init(width: -5.9, height: 8.2),
        .init(width: -9.5, height: -3),
        .init(width: 0.1, height: 0)
    ]
}
