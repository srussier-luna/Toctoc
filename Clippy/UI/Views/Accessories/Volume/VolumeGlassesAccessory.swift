//
//  VolumeGlassesAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeGlassesAccessory: View {
    var body: some View {
        ZStack {
            ForEach(Constants.mirrors, id: \.self) { mirror in
                Capsule()
                    .fill(Constants.frameColor)
                    .frame(width: Constants.templeSize.width, height: Constants.templeSize.height)
                    .offset(x: mirror * Constants.templeX, y: Constants.templeY)
                Circle()
                    .fill(
                        EllipticalGradient(
                            colors: [.white.opacity(Constants.glareOpacity), Constants.glassColor],
                            center: Constants.glareCenter,
                            startRadiusFraction: .zero,
                            endRadiusFraction: Constants.glareReach
                        )
                    )
                    .overlay {
                        Circle()
                            .strokeBorder(Constants.frameColor, lineWidth: Constants.frameWidth)
                    }
                    .overlay {
                        Circle()
                            .trim(from: Constants.shineStart, to: Constants.shineEnd)
                            .stroke(Constants.shineColor, style: .init(lineWidth: Constants.shineWidth, lineCap: .round))
                            .padding(Constants.shineInset)
                    }
                    .frame(width: Constants.lensSize, height: Constants.lensSize)
                    .offset(x: mirror * Constants.lensX)
            }
            Capsule()
                .fill(Constants.frameColor)
                .frame(width: Constants.bridgeSize.width, height: Constants.bridgeSize.height)
                .offset(y: Constants.bridgeY)
        }
    }
}

private extension Constants {
    static let mirrors: [CGFloat] = [-1, 1]
    static let frameColor: Color = .init(red: 0.12, green: 0.1, blue: 0.1)
    static let glassColor: Color = .init(red: 0.7, green: 0.85, blue: 1).opacity(0.12)
    static let glareOpacity: Double = 0.4
    static let glareCenter: UnitPoint = .init(x: 0.3, y: 0.25)
    static let glareReach: CGFloat = 0.55
    static let shineColor: Color = .white.opacity(0.55)
    static let shineStart: CGFloat = 0.55
    static let shineEnd: CGFloat = 0.7
    static let shineWidth: CGFloat = 0.9
    static let shineInset: CGFloat = 2.6
    static let frameWidth: CGFloat = 2
    static let lensSize: CGFloat = 19
    static let lensX: CGFloat = 10
    static let bridgeSize: CGSize = .init(width: 5, height: 2)
    static let bridgeY: CGFloat = -2
    static let templeSize: CGSize = .init(width: 6, height: 2)
    static let templeX: CGFloat = 21
    static let templeY: CGFloat = -3
}
