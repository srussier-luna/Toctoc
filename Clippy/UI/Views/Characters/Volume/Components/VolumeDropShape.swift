//
//  VolumeDropShape.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeDropShape: Shape {
    func path(in rect: CGRect) -> Path {
        let radius: CGFloat = rect.width / 2
        let bulbCenter: CGPoint = .init(x: rect.midX, y: rect.maxY - radius)
        let shoulderY: CGFloat = rect.minY + rect.height * Constants.shoulder
        var path: Path = .init()
        path.move(to: .init(x: rect.midX, y: rect.minY))
        path.addQuadCurve(to: .init(x: rect.maxX, y: bulbCenter.y), control: .init(x: rect.maxX, y: shoulderY))
        path.addArc(center: bulbCenter, radius: radius, startAngle: .zero, endAngle: .degrees(180), clockwise: false)
        path.addQuadCurve(to: .init(x: rect.midX, y: rect.minY), control: .init(x: rect.minX, y: shoulderY))
        path.closeSubpath()
        return path
    }
}

private extension Constants {
    static let shoulder: CGFloat = 0.42
}
