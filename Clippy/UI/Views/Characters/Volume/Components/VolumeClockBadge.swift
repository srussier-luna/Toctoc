//
//  VolumeClockBadge.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeClockBadge: View {
    var body: some View {
        ZStack {
            ForEach(Constants.bellAngles, id: \.self) { angle in
                VolumeShape(Circle(), material: Constants.casing, gloss: Constants.gloss)
                    .frame(width: Constants.bellSize, height: Constants.bellSize)
                    .offset(y: -Constants.bellReach)
                    .rotationEffect(.degrees(angle))
            }
            VolumeShape(Circle(), material: Constants.casing, gloss: Constants.gloss)
                .frame(width: Constants.size, height: Constants.size)
            VolumeShape(Circle(), material: Constants.face, gloss: Constants.faceGloss)
                .frame(width: Constants.faceSize, height: Constants.faceSize)
            Capsule()
                .fill(Constants.handColor)
                .frame(width: Constants.handWidth, height: Constants.hourLength)
                .offset(y: -Constants.hourLength / 2)
            Capsule()
                .fill(Constants.handColor)
                .frame(width: Constants.handWidth, height: Constants.minuteLength)
                .offset(y: -Constants.minuteLength / 2)
                .rotationEffect(.degrees(Constants.minuteAngle))
            Circle()
                .fill(Constants.handColor)
                .frame(width: Constants.pinSize, height: Constants.pinSize)
        }
    }
}

private extension Constants {
    static let casing: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.78, blue: 0.5),
        base: .init(red: 0.98, green: 0.55, blue: 0.2),
        shade: .init(red: 0.78, green: 0.34, blue: 0.08)
    )
    static let face: VolumeMaterial = .init(light: .white, base: .init(white: 0.97), shade: .init(white: 0.8))
    static let gloss: Double = 0.6
    static let faceGloss: Double = 0.4
    static let size: CGFloat = 15
    static let faceSize: CGFloat = 11
    static let bellAngles: [Double] = [-42, 42]
    static let bellSize: CGFloat = 5
    static let bellReach: CGFloat = 7
    static let handColor: Color = .init(red: 0.2, green: 0.14, blue: 0.12)
    static let handWidth: CGFloat = 1.3
    static let hourLength: CGFloat = 3.5
    static let minuteLength: CGFloat = 4.5
    static let minuteAngle: Double = 110
    static let pinSize: CGFloat = 2
}
