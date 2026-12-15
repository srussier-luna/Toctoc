//
//  VolumeYarnBallAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeYarnBallAccessory: View {
    var body: some View {
        ZStack {
            Capsule()
                .fill(Constants.wool.base)
                .frame(width: Constants.threadSize.width, height: Constants.threadSize.height)
                .rotationEffect(.degrees(Constants.threadAngle))
                .offset(x: Constants.threadX, y: Constants.threadY)
            VolumeShape(Circle(), material: Constants.wool, gloss: Constants.gloss)
                .frame(width: Constants.diameter, height: Constants.diameter)
                .overlay {
                    ZStack {
                        ForEach(Constants.strandAngles, id: \.self) { angle in
                            strand(color: Constants.strandShade, angle: angle)
                                .offset(y: Constants.strandDepth)
                            strand(color: Constants.strandLight, angle: angle)
                        }
                    }
                    .frame(width: Constants.diameter, height: Constants.diameter)
                    .clipShape(.circle)
                }
        }
    }

    private func strand(color: Color, angle: Double) -> some View {
        Ellipse()
            .trim(from: Constants.strandTrimStart, to: Constants.strandTrimEnd)
            .stroke(color, style: .init(lineWidth: Constants.strandWidth, lineCap: .round))
            .frame(width: Constants.diameter * Constants.strandWidthRatio, height: Constants.diameter * Constants.strandHeightRatio)
            .rotationEffect(.degrees(angle))
    }
}

private extension Constants {
    static let wool: VolumeMaterial = .init(
        light: .init(red: 0.86, green: 0.7, blue: 1),
        base: .init(red: 0.64, green: 0.42, blue: 0.88),
        shade: .init(red: 0.4, green: 0.22, blue: 0.64)
    )
    static let gloss: Double = 0.4
    static let diameter: CGFloat = 32
    static let strandLight: Color = .init(red: 0.95, green: 0.88, blue: 1).opacity(0.75)
    static let strandShade: Color = .init(red: 0.3, green: 0.14, blue: 0.5).opacity(0.6)
    static let strandAngles: [Double] = [-35, 15, 60, 110]
    static let strandTrimStart: CGFloat = 0.05
    static let strandTrimEnd: CGFloat = 0.45
    static let strandWidth: CGFloat = 1.1
    static let strandDepth: CGFloat = 0.8
    static let strandWidthRatio: CGFloat = 0.85
    static let strandHeightRatio: CGFloat = 0.45
    static let threadSize: CGSize = .init(width: 14, height: 1.8)
    static let threadAngle: Double = 20
    static let threadX: CGFloat = 18
    static let threadY: CGFloat = 12
}
