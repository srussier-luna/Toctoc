//
//  VolumePuffShape.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumePuffShape: Shape {
    func path(in rect: CGRect) -> Path {
        let baseHeight: CGFloat = rect.height * Constants.baseRatio
        let base: CGRect = .init(x: rect.minX, y: rect.maxY - baseHeight, width: rect.width, height: baseHeight)
        let bumpSize: CGFloat = rect.height * Constants.bumpRatio
        let bump: CGRect = .init(x: rect.midX - bumpSize * Constants.bumpShift, y: rect.minY, width: bumpSize, height: bumpSize)
        return Path(roundedRect: base, cornerRadius: baseHeight / 2).union(Path(ellipseIn: bump))
    }
}

private extension Constants {
    static let baseRatio: CGFloat = 0.62
    static let bumpRatio: CGFloat = 0.8
    static let bumpShift: CGFloat = 0.6
}
