//
//  VolumeOtterWater.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeOtterWater: View {
    var body: some View {
        Ellipse()
            .fill(.linearGradient(colors: Constants.waterColors, startPoint: .top, endPoint: .bottom))
            .overlay {
                Ellipse()
                    .trim(from: Constants.surfaceTrimStart, to: Constants.surfaceTrimEnd)
                    .stroke(Constants.foamColor, style: .init(lineWidth: Constants.foamWidth, lineCap: .round))
                    .padding(Constants.foamInset)
            }
            .overlay {
                HStack(spacing: Constants.rippleSpacing) {
                    ForEach(0..<Constants.rippleCount, id: \.self) { _ in
                        Capsule()
                            .fill(Constants.rippleColor)
                            .frame(width: Constants.rippleSize.width, height: Constants.rippleSize.height)
                    }
                }
                .offset(y: Constants.rippleY)
            }
            .overlay {
                Ellipse()
                    .stroke(Constants.edgeColor, lineWidth: Constants.edgeWidth)
            }
            .frame(width: Constants.size.width, height: Constants.size.height)
    }
}

private extension Constants {
    static let size: CGSize = .init(width: 60, height: 16)
    static let waterColors: [Color] = [
        .init(red: 0.6, green: 0.84, blue: 1).opacity(0.45),
        .init(red: 0.3, green: 0.6, blue: 0.95).opacity(0.75),
        .init(red: 0.16, green: 0.42, blue: 0.84).opacity(0.85)
    ]
    static let surfaceTrimStart: CGFloat = 0.55
    static let surfaceTrimEnd: CGFloat = 0.95
    static let foamColor: Color = .white.opacity(0.8)
    static let foamWidth: CGFloat = 1.2
    static let foamInset: CGFloat = 1.5
    static let rippleColor: Color = .white.opacity(0.5)
    static let rippleSize: CGSize = .init(width: 7, height: 1.2)
    static let rippleCount: Int = 3
    static let rippleSpacing: CGFloat = 7
    static let rippleY: CGFloat = 3.5
    static let edgeColor: Color = .init(red: 0.14, green: 0.38, blue: 0.75).opacity(0.45)
    static let edgeWidth: CGFloat = 0.6
}
