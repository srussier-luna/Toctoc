//
//  VolumeStarfishShape.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeStarfishShape: Shape {
    func path(in rect: CGRect) -> Path {
        let center: CGPoint = .init(x: rect.midX, y: rect.midY)
        let radius: CGFloat = min(rect.width, rect.height) / 2
        let step: Double = 2 * .pi / Double(Constants.arms)
        var path: Path = .init()
        for arm in 0..<Constants.arms {
            let angle: Double = .init(arm) * step - .pi / 2
            let leading: CGPoint = point(center, radius * Constants.tipRadius, angle - Constants.tipSpread)
            let trailing: CGPoint = point(center, radius * Constants.tipRadius, angle + Constants.tipSpread)
            if arm == 0 {
                path.move(to: leading)
            }
            path.addQuadCurve(to: trailing, control: point(center, radius * Constants.tipBulge, angle))
            let next: Double = angle + step
            path.addQuadCurve(
                to: point(center, radius * Constants.tipRadius, next - Constants.tipSpread),
                control: point(center, radius * Constants.valley, angle + step / 2)
            )
        }
        path.closeSubpath()
        return path
    }

    private func point(_ center: CGPoint, _ radius: CGFloat, _ angle: Double) -> CGPoint {
        .init(x: center.x + radius * cos(angle), y: center.y + radius * sin(angle))
    }
}

private extension Constants {
    static let arms: Int = 5
    static let tipRadius: CGFloat = 0.86
    static let tipBulge: CGFloat = 1.08
    static let tipSpread: Double = 0.14
    static let valley: CGFloat = 0.22
}
