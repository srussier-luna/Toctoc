//
//  YarnBallAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct YarnBallAccessory: View {
    var body: some View {
        ZStack {
            Circle()
                .fill(.radialGradient(colors: Constants.ballColors, center: Constants.lightCenter, startRadius: .zero, endRadius: Constants.diameter))
                .frame(width: Constants.diameter, height: Constants.diameter)
            ForEach(Constants.strandAngles, id: \.self) { angle in
                Ellipse()
                    .trim(from: Constants.strandTrimStart, to: Constants.strandTrimEnd)
                    .stroke(Constants.strandColor, style: .init(lineWidth: Constants.strandWidth, lineCap: .round))
                    .frame(width: Constants.diameter * Constants.strandWidthRatio, height: Constants.diameter * Constants.strandHeightRatio)
                    .rotationEffect(.degrees(angle))
            }
            Capsule()
                .fill(Constants.strandColor)
                .frame(width: Constants.threadSize.width, height: Constants.threadSize.height)
                .rotationEffect(.degrees(Constants.threadAngle))
                .offset(x: Constants.threadX, y: Constants.threadY)
        }
    }
}

private extension Constants {
    static let diameter: CGFloat = 32
    static let ballColors: [Color] = [.init(red: 0.78, green: 0.56, blue: 0.95), .init(red: 0.5, green: 0.3, blue: 0.75)]
    static let lightCenter: UnitPoint = .init(x: 0.35, y: 0.3)
    static let strandColor: Color = .init(red: 0.88, green: 0.74, blue: 1)
    static let strandAngles: [Double] = [-35, 15, 60]
    static let strandTrimStart: CGFloat = 0.05
    static let strandTrimEnd: CGFloat = 0.45
    static let strandWidth: CGFloat = 1.6
    static let strandWidthRatio: CGFloat = 0.8
    static let strandHeightRatio: CGFloat = 0.45
    static let threadSize: CGSize = .init(width: 14, height: 1.8)
    static let threadAngle: Double = 20
    static let threadX: CGFloat = 18
    static let threadY: CGFloat = 12
}
