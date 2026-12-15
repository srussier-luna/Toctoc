//
//  VolumeMuzzle.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeMuzzle: View {
    let material: VolumeMaterial
    let nose: VolumeMaterial
    let whiskerColor: Color

    var body: some View {
        ZStack {
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VStack(spacing: Constants.whiskerSpacing) {
                    ForEach(Constants.whiskerAngles, id: \.self) { angle in
                        Capsule()
                            .fill(whiskerColor)
                            .frame(width: Constants.whiskerSize.width, height: Constants.whiskerSize.height)
                            .rotationEffect(.degrees(angle * mirror))
                    }
                }
                .offset(x: mirror * Constants.whiskersX, y: Constants.whiskersY)
            }
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(Circle(), material: material, gloss: Constants.lobeGloss)
                    .frame(width: Constants.lobeSize, height: Constants.lobeSize)
                    .offset(x: mirror * Constants.lobeX)
            }
            VolumeShape(Ellipse(), material: nose, gloss: Constants.noseGloss)
                .frame(width: Constants.noseSize.width, height: Constants.noseSize.height)
                .offset(y: Constants.noseY)
        }
    }
}

private extension Constants {
    static let mirrors: [CGFloat] = [-1, 1]
    static let lobeSize: CGFloat = 16
    static let lobeX: CGFloat = 6.5
    static let lobeGloss: Double = 0.35
    static let noseSize: CGSize = .init(width: 10, height: 7)
    static let noseY: CGFloat = -5
    static let noseGloss: Double = 0.8
    static let whiskerAngles: [Double] = [-10, 2, 12]
    static let whiskerSize: CGSize = .init(width: 12, height: 1)
    static let whiskerSpacing: CGFloat = 2.5
    static let whiskersX: CGFloat = 18
    static let whiskersY: CGFloat = 2
}
