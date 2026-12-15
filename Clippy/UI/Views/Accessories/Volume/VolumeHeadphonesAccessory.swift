//
//  VolumeHeadphonesAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeHeadphonesAccessory: View {
    var body: some View {
        ZStack {
            Ellipse()
                .trim(from: Constants.bandStart, to: Constants.bandEnd)
                .stroke(Constants.bandColor, style: .init(lineWidth: Constants.bandWidth, lineCap: .round))
                .frame(width: Constants.bandSize.width, height: Constants.bandSize.height)
            Ellipse()
                .trim(from: Constants.shineStart, to: Constants.shineEnd)
                .stroke(Constants.shineColor, style: .init(lineWidth: Constants.shineWidth, lineCap: .round))
                .frame(width: Constants.bandSize.width - Constants.shineInset, height: Constants.bandSize.height - Constants.shineInset)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(Capsule(), material: Constants.shell, gloss: Constants.gloss)
                    .overlay {
                        VolumeShape(Capsule(), material: Constants.pad, gloss: Constants.gloss)
                            .frame(width: Constants.padSize.width, height: Constants.padSize.height)
                    }
                    .frame(width: Constants.cupSize.width, height: Constants.cupSize.height)
                    .offset(x: mirror * Constants.cupX, y: Constants.cupY)
            }
        }
    }
}

private extension Constants {
    static let mirrors: [CGFloat] = [-1, 1]
    static let shell: VolumeMaterial = .init(light: .init(white: 0.45), base: .init(white: 0.22), shade: .init(white: 0.08))
    static let pad: VolumeMaterial = .init(
        light: .init(red: 0.6, green: 0.84, blue: 1),
        base: .init(red: 0.35, green: 0.68, blue: 0.95),
        shade: .init(red: 0.18, green: 0.45, blue: 0.75)
    )
    static let gloss: Double = 0.55
    static let bandColor: Color = .init(white: 0.2)
    static let shineColor: Color = .white.opacity(0.35)
    static let bandStart: CGFloat = 0.5
    static let bandEnd: CGFloat = 1
    static let shineStart: CGFloat = 0.6
    static let shineEnd: CGFloat = 0.78
    static let bandWidth: CGFloat = 3.5
    static let shineWidth: CGFloat = 1
    static let shineInset: CGFloat = 1.5
    static let bandSize: CGSize = .init(width: 54, height: 44)
    static let cupSize: CGSize = .init(width: 10, height: 16)
    static let padSize: CGSize = .init(width: 5, height: 10)
    static let cupX: CGFloat = 27
    static let cupY: CGFloat = 2
}
