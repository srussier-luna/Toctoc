//
//  VolumeCloudShape.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeCloudShape: Shape {
    func path(in rect: CGRect) -> Path {
        let base: CGRect = Constants.base.offsetBy(dx: rect.midX, dy: rect.midY)
        let body: Path = .init(roundedRect: base, cornerRadius: base.height / 2)
        return Constants.puffs.reduce(body) { cloud, puff in
            cloud.union(Path(ellipseIn: puff.offsetBy(dx: rect.midX, dy: rect.midY)))
        }
    }
}

private extension Constants {
    static let base: CGRect = .init(x: -29, y: -3, width: 58, height: 20)
    static let puffs: [CGRect] = [
        .init(x: -25.5, y: -12.5, width: 27, height: 27),
        .init(x: -12.5, y: -22.5, width: 33, height: 33),
        .init(x: 5.5, y: -7.5, width: 23, height: 23)
    ]
}
