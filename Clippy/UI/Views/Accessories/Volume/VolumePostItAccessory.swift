//
//  VolumePostItAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumePostItAccessory: View {
    var body: some View {
        ZStack {
            VolumeShape(VolumePostItShape(fold: Constants.fold), material: Constants.paper, gloss: Constants.gloss)
                .frame(width: Constants.side, height: Constants.side)
            Rectangle()
                .fill(Constants.stripColor)
                .frame(width: Constants.side, height: Constants.stripHeight)
                .offset(y: Constants.stripY)
            VStack(alignment: .leading, spacing: Constants.lineSpacing) {
                ForEach(Constants.lineWidths, id: \.self) { width in
                    Capsule()
                        .fill(Constants.lineColor)
                        .frame(width: width, height: Constants.lineHeight)
                }
            }
            .offset(x: Constants.linesX, y: Constants.linesY)
            VolumeShape(TriangleShape(), material: Constants.curl, gloss: Constants.curlGloss)
                .frame(width: Constants.fold * Constants.diagonal, height: Constants.fold * Constants.diagonal / 2)
                .rotationEffect(.degrees(Constants.curlAngle))
                .offset(x: Constants.curlOffset, y: Constants.curlOffset)
        }
    }
}

private extension Constants {
    static let paper: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.97, blue: 0.68),
        base: .init(red: 1, green: 0.88, blue: 0.3),
        shade: .init(red: 0.9, green: 0.7, blue: 0.12)
    )
    static let curl: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.94, blue: 0.6),
        base: .init(red: 0.96, green: 0.8, blue: 0.26),
        shade: .init(red: 0.82, green: 0.6, blue: 0.1)
    )
    static let gloss: Double = 0.35
    static let curlGloss: Double = 0.6
    static let side: CGFloat = 36
    static let fold: CGFloat = 9
    static let diagonal: CGFloat = 2.squareRoot()
    static let curlAngle: Double = -45
    static let curlOffset: CGFloat = side / 2 - fold * 3 / 4
    static let stripColor: Color = .init(red: 0.98, green: 0.78, blue: 0.2).opacity(0.75)
    static let stripHeight: CGFloat = 7
    static let stripY: CGFloat = -14.5
    static let lineColor: Color = .init(red: 0.55, green: 0.45, blue: 0.2).opacity(0.55)
    static let lineWidths: [CGFloat] = [22, 18, 12]
    static let lineHeight: CGFloat = 2.4
    static let lineSpacing: CGFloat = 4
    static let linesX: CGFloat = -2
    static let linesY: CGFloat = 4
}
