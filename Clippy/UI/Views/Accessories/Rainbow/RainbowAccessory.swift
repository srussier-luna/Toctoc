//
//  RainbowAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct RainbowAccessory: View {
    var body: some View {
        ZStack {
            ForEach(Constants.bands.indices, id: \.self) { index in
                Circle()
                    .trim(from: Constants.trimStart, to: Constants.trimEnd)
                    .stroke(Constants.bands[index], style: .init(lineWidth: Constants.bandWidth, lineCap: .round))
                    .frame(width: diameter(at: index), height: diameter(at: index))
            }
            ForEach(Constants.puffOffsets, id: \.self) { offsetX in
                Capsule()
                    .fill(.white)
                    .frame(width: Constants.puffSize.width, height: Constants.puffSize.height)
                    .shadow(color: Constants.puffShadow, radius: Constants.puffShadowRadius)
                    .offset(x: offsetX, y: Constants.puffY)
            }
        }
        .offset(y: Constants.centerOffset)
    }

    private func diameter(at index: Int) -> CGFloat {
        Constants.outerDiameter - CGFloat(index) * Constants.bandWidth * 2
    }
}

private extension Constants {
    static let bands: [Color] = [
        .init(red: 0.98, green: 0.36, blue: 0.36),
        .init(red: 1, green: 0.74, blue: 0.3),
        .init(red: 0.46, green: 0.8, blue: 0.44),
        .init(red: 0.38, green: 0.62, blue: 0.98)
    ]
    static let outerDiameter: CGFloat = 44
    static let bandWidth: CGFloat = 4
    static let trimStart: CGFloat = 0.5
    static let trimEnd: CGFloat = 1
    static let puffOffsets: [CGFloat] = [-19, 19]
    static let puffSize: CGSize = .init(width: 12, height: 7)
    static let puffY: CGFloat = 0
    static let puffShadow: Color = .black.opacity(0.15)
    static let puffShadowRadius: CGFloat = 1
    static let centerOffset: CGFloat = 8
}
