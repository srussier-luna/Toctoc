//
//  VolumeTigerTail.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeTigerTail: View {
    let material: VolumeMaterial
    let stripeColor: Color
    let isWagging: Bool

    var body: some View {
        if isWagging {
            PhaseAnimator(Constants.wags) { wag in
                tail(angle: Constants.restAngle + wag * Constants.wagAngle)
            } animation: { _ in
                .easeInOut(duration: Constants.wagDuration)
            }
        } else {
            tail(angle: Constants.restAngle)
        }
    }

    private func tail(angle: Double) -> some View {
        VolumeShape(Capsule(), material: material, gloss: Constants.gloss)
            .overlay(alignment: .top) {
                Capsule()
                    .fill(stripeColor)
                    .frame(height: Constants.tipLength)
            }
            .frame(width: Constants.size.width, height: Constants.size.height)
            .rotationEffect(.degrees(angle), anchor: .bottom)
    }
}

private extension Constants {
    static let gloss: Double = 0.35
    static let size: CGSize = .init(width: 6, height: 28)
    static let tipLength: CGFloat = 7
    static let restAngle: Double = 28
    static let wags: [Double] = [-1, 1]
    static let wagAngle: Double = 10
    static let wagDuration: Double = 0.5
}
