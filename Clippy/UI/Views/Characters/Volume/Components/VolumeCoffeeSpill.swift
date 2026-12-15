//
//  VolumeCoffeeSpill.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeCoffeeSpill: View {
    var body: some View {
        ZStack {
            VolumeShape(Ellipse(), material: Constants.coffee, gloss: Constants.gloss)
                .frame(width: Constants.puddleSize.width, height: Constants.puddleSize.height)
            VolumeShape(Ellipse(), material: Constants.coffee, gloss: Constants.gloss)
                .frame(width: Constants.splashSize.width, height: Constants.splashSize.height)
                .offset(Constants.splashOffset)
            ForEach(Constants.drops, id: \.self) { drop in
                VolumeShape(VolumeDropShape(), material: Constants.coffee, gloss: Constants.dropGloss)
                    .frame(width: Constants.dropSize.width, height: Constants.dropSize.height)
                    .rotationEffect(.degrees(drop.angle))
                    .offset(drop.offset)
            }
        }
    }
}

private extension Constants {
    static let coffee: VolumeMaterial = .init(
        light: .init(red: 0.66, green: 0.45, blue: 0.29),
        base: .init(red: 0.42, green: 0.26, blue: 0.15),
        shade: .init(red: 0.25, green: 0.14, blue: 0.08)
    )
    static let gloss: Double = 0.55
    static let dropGloss: Double = 0.7
    static let puddleSize: CGSize = .init(width: 24, height: 5)
    static let splashSize: CGSize = .init(width: 7, height: 2.5)
    static let splashOffset: CGSize = .init(width: 13, height: 1)
    static let dropSize: CGSize = .init(width: 3.5, height: 5.5)
    static let drops: [WaterDrop] = [
        .init(offset: .init(width: 5, height: -9), angle: 0),
        .init(offset: .init(width: 9, height: -17), angle: 10)
    ]
}
