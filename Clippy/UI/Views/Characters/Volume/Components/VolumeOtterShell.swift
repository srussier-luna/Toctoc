//
//  VolumeOtterShell.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeOtterShell: View {
    var body: some View {
        ZStack(alignment: .bottom) {
            VolumeShape(ShellShape(), material: Constants.shell, gloss: Constants.gloss)
            ForEach(Constants.ribAngles, id: \.self) { angle in
                Capsule()
                    .fill(Constants.ribColor)
                    .frame(width: Constants.ribWidth, height: Constants.ribLength)
                    .rotationEffect(.degrees(angle), anchor: .bottom)
            }
            VolumeShape(Ellipse(), material: Constants.shell, gloss: Constants.gloss)
                .frame(width: Constants.hingeSize.width, height: Constants.hingeSize.height)
        }
        .frame(width: Constants.size.width, height: Constants.size.height)
    }
}

private extension Constants {
    static let shell: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.9, blue: 0.86),
        base: .init(red: 0.98, green: 0.72, blue: 0.66),
        shade: .init(red: 0.84, green: 0.5, blue: 0.46)
    )
    static let gloss: Double = 0.65
    static let size: CGSize = .init(width: 20, height: 16)
    static let ribColor: Color = .init(red: 0.86, green: 0.52, blue: 0.47).opacity(0.8)
    static let ribAngles: [Double] = [-38, -19, 0, 19, 38]
    static let ribWidth: CGFloat = 1
    static let ribLength: CGFloat = 13
    static let hingeSize: CGSize = .init(width: 6, height: 3.5)
}
