//
//  VolumeCloud.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeCloud: View {
    let mood: Mood

    var body: some View {
        ZStack {
            VolumeContactShadow(width: Constants.shadowWidth)
                .offset(y: Constants.shadowY)
            VolumeShape(VolumeCloudShape(), material: Constants.cloud, gloss: Constants.gloss)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeBlush()
                    .offset(x: Constants.eyesOffset.width + mirror * Constants.blushX, y: Constants.blushY)
            }
            VolumeEyePairView(mood: mood)
                .offset(Constants.eyesOffset)
        }
        .frame(width: Constants.size.width, height: Constants.size.height)
    }
}

private extension Constants {
    static let size: CGSize = .init(width: 60, height: 64)
    static let mirrors: [CGFloat] = [-1, 1]
    static let cloud: VolumeMaterial = .init(
        light: .white,
        base: .init(red: 0.97, green: 0.97, blue: 0.99),
        shade: .init(red: 0.76, green: 0.8, blue: 0.9)
    )
    static let gloss: Double = 0.6
    static let eyesOffset: CGSize = .init(width: 1, height: 2)
    static let blushX: CGFloat = 15
    static let blushY: CGFloat = 12
    static let shadowWidth: CGFloat = 50
    static let shadowY: CGFloat = 18
}
