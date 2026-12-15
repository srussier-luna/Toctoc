//
//  VolumeWaterDrop.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeWaterDrop: View {
    var body: some View {
        VolumeShape(VolumeDropShape(), material: Constants.water, gloss: Constants.gloss)
    }
}

private extension Constants {
    static let water: VolumeMaterial = .init(
        light: .init(red: 0.78, green: 0.92, blue: 1),
        base: .init(red: 0.38, green: 0.68, blue: 0.98),
        shade: .init(red: 0.16, green: 0.42, blue: 0.82)
    )
    static let gloss: Double = 0.85
}
