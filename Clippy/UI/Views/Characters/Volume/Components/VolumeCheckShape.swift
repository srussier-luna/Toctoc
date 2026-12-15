//
//  VolumeCheckShape.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeCheckShape: Shape {
    func path(in rect: CGRect) -> Path {
        var path: Path = .init()
        path.move(to: .init(x: rect.minX, y: rect.minY + rect.height * Constants.startHeight))
        path.addLine(to: .init(x: rect.minX + rect.width * Constants.cornerWidth, y: rect.maxY))
        path.addLine(to: .init(x: rect.maxX, y: rect.minY))
        return path
    }
}

private extension Constants {
    static let startHeight: CGFloat = 0.55
    static let cornerWidth: CGFloat = 0.38
}
