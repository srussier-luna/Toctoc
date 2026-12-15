//
//  VolumeCapAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeCapAccessory: View {
    var body: some View {
        ZStack {
            VolumeShape(DomeShape(), material: Constants.fabric, gloss: Constants.gloss)
                .frame(width: Constants.domeSize.width, height: Constants.domeSize.height)
                .offset(y: Constants.domeY)
            VolumeShape(Capsule(), material: Constants.brim, gloss: Constants.gloss)
                .frame(width: Constants.brimSize.width, height: Constants.brimSize.height)
            VolumeShape(Circle(), material: Constants.badge, gloss: Constants.badgeGloss)
                .frame(width: Constants.badgeSize, height: Constants.badgeSize)
                .overlay {
                    Text(Constants.letter)
                        .font(.system(size: Constants.letterSize, weight: .black, design: .rounded))
                        .foregroundStyle(Constants.letterColor)
                }
                .offset(y: Constants.badgeY)
        }
    }
}

private extension Constants {
    static let fabric: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.45, blue: 0.42),
        base: .init(red: 0.9, green: 0.18, blue: 0.18),
        shade: .init(red: 0.62, green: 0.08, blue: 0.1)
    )
    static let brim: VolumeMaterial = .init(
        light: .init(red: 0.86, green: 0.2, blue: 0.2),
        base: .init(red: 0.7, green: 0.09, blue: 0.11),
        shade: .init(red: 0.48, green: 0.04, blue: 0.06)
    )
    static let badge: VolumeMaterial = .init(light: .white, base: .init(white: 0.97), shade: .init(white: 0.78))
    static let gloss: Double = 0.45
    static let badgeGloss: Double = 0.7
    static let letterColor: Color = .init(red: 0.86, green: 0.15, blue: 0.16)
    static let letter: String = "T"
    static let letterSize: CGFloat = 10
    static let domeSize: CGSize = .init(width: 36, height: 18)
    static let domeY: CGFloat = -9
    static let brimSize: CGSize = .init(width: 42, height: 6)
    static let badgeSize: CGFloat = 12
    static let badgeY: CGFloat = -9
}
