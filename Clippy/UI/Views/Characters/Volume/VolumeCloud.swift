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
            VolumeSun()
                .offset(Constants.sunOffset)
                .opacity(mood == .finished ? 1 : 0)
            VolumeShape(VolumeCloudShape(), material: mood == .failed ? Constants.rainyCloud : Constants.cloud, gloss: Constants.gloss)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeBlush()
                    .offset(x: Constants.eyesOffset.width + mirror * Constants.blushX, y: Constants.blushY)
            }
            VolumeEyePairView(.cloud, mood: mood)
                .offset(Constants.eyesOffset)
            HStack(spacing: Constants.dropSpacing) {
                ForEach(0..<Constants.dropCount, id: \.self) { _ in
                    VolumeWaterDrop()
                        .frame(width: Constants.dropSize.width, height: Constants.dropSize.height)
                }
            }
            .offset(y: Constants.rainY)
            .opacity(mood == .failed ? 1 : 0)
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
    static let rainyCloud: VolumeMaterial = .init(
        light: .init(red: 0.92, green: 0.93, blue: 0.95),
        base: .init(red: 0.76, green: 0.78, blue: 0.83),
        shade: .init(red: 0.52, green: 0.55, blue: 0.63)
    )
    static let gloss: Double = 0.6
    static let eyesOffset: CGSize = .init(width: 1, height: 2)
    static let blushX: CGFloat = 15
    static let blushY: CGFloat = 12
    static let shadowWidth: CGFloat = 50
    static let shadowY: CGFloat = 18
    static let sunOffset: CGSize = .init(width: 18, height: -20)
    static let dropCount: Int = 3
    static let dropSize: CGSize = .init(width: 4, height: 7)
    static let dropSpacing: CGFloat = 9
    static let rainY: CGFloat = 26
}
