//
//  VolumeBowTieAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeBowTieAccessory: View {
    var body: some View {
        ZStack {
            VolumeShape(BowTieShape(), material: Constants.satin, gloss: Constants.gloss)
                .frame(width: Constants.size.width, height: Constants.size.height)
            VolumeShape(RoundedRectangle(cornerRadius: Constants.knotRadius), material: Constants.knot, gloss: Constants.gloss)
                .frame(width: Constants.knotSize.width, height: Constants.knotSize.height)
        }
    }
}

private extension Constants {
    static let satin: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.5, blue: 0.62),
        base: .init(red: 0.88, green: 0.2, blue: 0.36),
        shade: .init(red: 0.6, green: 0.08, blue: 0.2)
    )
    static let knot: VolumeMaterial = .init(
        light: .init(red: 0.9, green: 0.3, blue: 0.44),
        base: .init(red: 0.7, green: 0.12, blue: 0.26),
        shade: .init(red: 0.48, green: 0.05, blue: 0.16)
    )
    static let gloss: Double = 0.6
    static let size: CGSize = .init(width: 26, height: 14)
    static let knotSize: CGSize = .init(width: 7, height: 9)
    static let knotRadius: CGFloat = 2.5
}
