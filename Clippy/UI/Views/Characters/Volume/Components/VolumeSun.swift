//
//  VolumeSun.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeSun: View {
    var body: some View {
        ZStack {
            ForEach(Constants.rayAngles, id: \.self) { angle in
                VolumeShape(Capsule(), material: Constants.ray, gloss: Constants.rayGloss)
                    .frame(width: Constants.raySize.width, height: Constants.raySize.height)
                    .offset(y: -Constants.rayReach)
                    .rotationEffect(.degrees(angle))
            }
            VolumeShape(Circle(), material: Constants.sun, gloss: Constants.gloss)
                .frame(width: Constants.size, height: Constants.size)
        }
    }
}

private extension Constants {
    static let sun: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.98, blue: 0.7),
        base: .init(red: 1, green: 0.84, blue: 0.2),
        shade: .init(red: 0.95, green: 0.58, blue: 0.08)
    )
    static let ray: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.92, blue: 0.5),
        base: .init(red: 1, green: 0.76, blue: 0.16),
        shade: .init(red: 0.92, green: 0.54, blue: 0.06)
    )
    static let gloss: Double = 0.75
    static let rayGloss: Double = 0.4
    static let size: CGFloat = 18
    static let rayAngles: [Double] = [0, 45, 90, 135, 180, 225, 270, 315]
    static let raySize: CGSize = .init(width: 2.6, height: 5)
    static let rayReach: CGFloat = 13
}
