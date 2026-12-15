//
//  StarfishAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct StarfishAccessory: View {
    var body: some View {
        ZStack {
            StarShape(points: Constants.points, innerRatio: Constants.innerRatio)
                .fill(.radialGradient(colors: Constants.bodyColors, center: .center, startRadius: .zero, endRadius: Constants.radius))
                .overlay {
                    StarShape(points: Constants.points, innerRatio: Constants.innerRatio)
                        .stroke(Constants.outlineColor, style: .init(lineWidth: Constants.outlineWidth, lineJoin: .round))
                }
            ForEach(Constants.dotOffsets, id: \.width) { offset in
                Circle()
                    .fill(Constants.dotColor)
                    .frame(width: Constants.dotSize, height: Constants.dotSize)
                    .offset(offset)
            }
        }
        .frame(width: Constants.side, height: Constants.side)
    }
}

private extension Constants {
    static let side: CGFloat = 40
    static let points: Int = 5
    static let innerRatio: CGFloat = 0.48
    static let radius: CGFloat = 20
    static let bodyColors: [Color] = [.init(red: 1, green: 0.7, blue: 0.35), .init(red: 0.96, green: 0.45, blue: 0.2)]
    static let outlineColor: Color = .init(red: 0.78, green: 0.32, blue: 0.14)
    static let outlineWidth: CGFloat = 1.2
    static let dotColor: Color = .init(red: 1, green: 0.88, blue: 0.7)
    static let dotSize: CGFloat = 2.4
    static let dotOffsets: [CGSize] = [
        .init(width: 0, height: -9),
        .init(width: 8.6, height: -2.8),
        .init(width: 5.3, height: 7.3),
        .init(width: -5.3, height: 7.4),
        .init(width: -8.6, height: -2.7),
        .init(width: 0.1, height: 0)
    ]
}
