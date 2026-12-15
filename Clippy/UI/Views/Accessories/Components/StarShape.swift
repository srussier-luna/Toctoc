//
//  StarShape.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct StarShape: Shape {
    let points: Int
    let innerRatio: CGFloat

    func path(in rect: CGRect) -> Path {
        let center: CGPoint = .init(x: rect.midX, y: rect.midY)
        let outer: CGFloat = min(rect.width, rect.height) / 2
        let inner: CGFloat = outer * innerRatio
        let step: Double = .pi / Double(points)
        var path: Path = .init()
        for index in 0..<(points * 2) {
            let radius: CGFloat = index.isMultiple(of: 2) ? outer : inner
            let angle: Double = .init(index) * step - .pi / 2
            let point: CGPoint = .init(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
            if index == 0 {
                path.move(to: point)
            } else {
                path.addLine(to: point)
            }
        }
        path.closeSubpath()
        return path
    }
}
