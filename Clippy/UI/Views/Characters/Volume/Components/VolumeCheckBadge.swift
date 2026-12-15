//
//  VolumeCheckBadge.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeCheckBadge: View {
    var body: some View {
        VolumeShape(Circle(), material: Constants.green, gloss: Constants.gloss)
            .frame(width: Constants.size, height: Constants.size)
            .overlay {
                VolumeCheckShape()
                    .stroke(.white, style: .init(lineWidth: Constants.checkWidth, lineCap: .round, lineJoin: .round))
                    .frame(width: Constants.checkSize.width, height: Constants.checkSize.height)
                    .offset(y: Constants.checkY)
            }
    }
}

private extension Constants {
    static let green: VolumeMaterial = .init(
        light: .init(red: 0.6, green: 0.95, blue: 0.55),
        base: .init(red: 0.24, green: 0.76, blue: 0.32),
        shade: .init(red: 0.08, green: 0.5, blue: 0.18)
    )
    static let gloss: Double = 0.6
    static let size: CGFloat = 15
    static let checkSize: CGSize = .init(width: 7.5, height: 5.5)
    static let checkWidth: CGFloat = 2.2
    static let checkY: CGFloat = 0.3
}
