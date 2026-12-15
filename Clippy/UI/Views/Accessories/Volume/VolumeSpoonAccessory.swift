//
//  VolumeSpoonAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeSpoonAccessory: View {
    var body: some View {
        ZStack {
            VolumeShape(Capsule(), material: Constants.silver, gloss: Constants.gloss)
                .frame(width: Constants.handleSize.width, height: Constants.handleSize.height)
                .offset(y: Constants.handleY)
            VolumeShape(Ellipse(), material: Constants.silver, gloss: Constants.gloss)
                .frame(width: Constants.tipSize.width, height: Constants.tipSize.height)
                .offset(y: Constants.tipY)
        }
    }
}

private extension Constants {
    static let silver: VolumeMaterial = .init(light: .white, base: .init(white: 0.8), shade: .init(white: 0.5))
    static let gloss: Double = 0.9
    static let handleSize: CGSize = .init(width: 3.5, height: 24)
    static let handleY: CGFloat = -12
    static let tipSize: CGSize = .init(width: 6, height: 9)
    static let tipY: CGFloat = -22
}
