//
//  VolumeSweatBadge.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeSweatBadge: View {
    var body: some View {
        ZStack {
            VolumeWaterDrop()
                .frame(width: Constants.bigSize.width, height: Constants.bigSize.height)
                .rotationEffect(.degrees(Constants.bigAngle))
                .offset(Constants.bigOffset)
            VolumeWaterDrop()
                .frame(width: Constants.smallSize.width, height: Constants.smallSize.height)
                .rotationEffect(.degrees(Constants.smallAngle))
                .offset(Constants.smallOffset)
        }
    }
}

private extension Constants {
    static let bigSize: CGSize = .init(width: 8, height: 12)
    static let bigAngle: Double = 12
    static let bigOffset: CGSize = .init(width: -2.5, height: 1)
    static let smallSize: CGSize = .init(width: 5, height: 7.5)
    static let smallAngle: Double = 24
    static let smallOffset: CGSize = .init(width: 5, height: -4)
}
