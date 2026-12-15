//
//  VolumeBeanieAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeBeanieAccessory: View {
    var body: some View {
        ZStack {
            VolumeShape(DomeShape(), material: Constants.wool, gloss: Constants.woolGloss)
                .frame(width: Constants.domeSize.width, height: Constants.domeSize.height)
                .offset(y: Constants.domeY)
            VolumeShape(RoundedRectangle(cornerRadius: Constants.cuffRadius), material: Constants.cuff, gloss: Constants.woolGloss)
                .frame(width: Constants.cuffSize.width, height: Constants.cuffSize.height)
            ForEach(Constants.ribs, id: \.self) { ribX in
                Capsule()
                    .fill(Constants.ribColor)
                    .frame(width: Constants.ribSize.width, height: Constants.ribSize.height)
                    .offset(x: ribX)
            }
            VolumeShape(Circle(), material: Constants.pompom, gloss: Constants.pompomGloss)
                .frame(width: Constants.pompomSize, height: Constants.pompomSize)
                .offset(y: Constants.pompomY)
        }
    }
}

private extension Constants {
    static let wool: VolumeMaterial = .init(
        light: .init(red: 0.55, green: 0.75, blue: 1),
        base: .init(red: 0.3, green: 0.52, blue: 0.9),
        shade: .init(red: 0.16, green: 0.32, blue: 0.66)
    )
    static let cuff: VolumeMaterial = .init(
        light: .init(red: 0.4, green: 0.6, blue: 0.92),
        base: .init(red: 0.2, green: 0.38, blue: 0.72),
        shade: .init(red: 0.1, green: 0.22, blue: 0.5)
    )
    static let pompom: VolumeMaterial = .init(light: .white, base: .init(white: 0.96), shade: .init(red: 0.78, green: 0.82, blue: 0.9))
    static let woolGloss: Double = 0.3
    static let pompomGloss: Double = 0.6
    static let ribColor: Color = .init(red: 0.12, green: 0.26, blue: 0.55).opacity(0.7)
    static let domeSize: CGSize = .init(width: 38, height: 20)
    static let domeY: CGFloat = -12
    static let cuffSize: CGSize = .init(width: 42, height: 9)
    static let cuffRadius: CGFloat = 4
    static let ribs: [CGFloat] = [-14, -7, 0, 7, 14]
    static let ribSize: CGSize = .init(width: 1.5, height: 5)
    static let pompomSize: CGFloat = 10
    static let pompomY: CGFloat = -24
}
