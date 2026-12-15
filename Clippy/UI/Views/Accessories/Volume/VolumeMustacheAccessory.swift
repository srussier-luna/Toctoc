//
//  VolumeMustacheAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeMustacheAccessory: View {
    var body: some View {
        VolumeShape(MustacheShape(), material: Constants.hair, gloss: Constants.gloss)
            .frame(width: Constants.size.width, height: Constants.size.height)
    }
}

private extension Constants {
    static let hair: VolumeMaterial = .init(
        light: .init(red: 0.5, green: 0.34, blue: 0.22),
        base: .init(red: 0.26, green: 0.15, blue: 0.09),
        shade: .init(red: 0.12, green: 0.07, blue: 0.04)
    )
    static let gloss: Double = 0.4
    static let size: CGSize = .init(width: 32, height: 11)
}
