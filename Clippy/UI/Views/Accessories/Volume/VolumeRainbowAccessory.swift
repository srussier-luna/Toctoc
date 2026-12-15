//
//  VolumeRainbowAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeRainbowAccessory: View {
    var body: some View {
        ZStack {
            ForEach(Constants.bands.indices, id: \.self) { index in
                band(Constants.bands[index], diameter: diameter(at: index))
            }
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(VolumePuffShape(), material: Constants.cloud, gloss: Constants.puffGloss)
                    .frame(width: Constants.puffSize.width, height: Constants.puffSize.height)
                    .scaleEffect(x: mirror)
                    .offset(x: mirror * Constants.puffX, y: Constants.puffY)
            }
        }
        .offset(y: Constants.centerOffset)
    }

    private func band(_ material: VolumeMaterial, diameter: CGFloat) -> some View {
        ZStack {
            Circle()
                .trim(from: Constants.trimStart, to: Constants.trimEnd)
                .stroke(material.shade, style: .init(lineWidth: Constants.bandWidth, lineCap: .round))
                .frame(width: diameter, height: diameter)
            Circle()
                .trim(from: Constants.trimStart, to: Constants.trimEnd)
                .stroke(material.base, style: .init(lineWidth: Constants.bandWidth - Constants.edge, lineCap: .round))
                .frame(width: diameter + Constants.edge / 2, height: diameter + Constants.edge / 2)
            Circle()
                .trim(from: Constants.trimStart, to: Constants.trimEnd)
                .stroke(material.light, style: .init(lineWidth: Constants.shineWidth, lineCap: .round))
                .frame(width: diameter + Constants.shineReach, height: diameter + Constants.shineReach)
        }
    }

    private func diameter(at index: Int) -> CGFloat {
        Constants.outerDiameter - CGFloat(index) * Constants.bandWidth * 2
    }
}

private extension Constants {
    static let bands: [VolumeMaterial] = [
        .init(light: .init(red: 1, green: 0.7, blue: 0.68), base: .init(red: 0.98, green: 0.36, blue: 0.36), shade: .init(red: 0.76, green: 0.18, blue: 0.2)),
        .init(light: .init(red: 1, green: 0.9, blue: 0.62), base: .init(red: 1, green: 0.74, blue: 0.3), shade: .init(red: 0.84, green: 0.52, blue: 0.12)),
        .init(light: .init(red: 0.76, green: 0.95, blue: 0.7), base: .init(red: 0.46, green: 0.8, blue: 0.44), shade: .init(red: 0.24, green: 0.58, blue: 0.26)),
        .init(light: .init(red: 0.72, green: 0.84, blue: 1), base: .init(red: 0.38, green: 0.62, blue: 0.98), shade: .init(red: 0.2, green: 0.4, blue: 0.8))
    ]
    static let cloud: VolumeMaterial = .init(
        light: .white,
        base: .init(red: 0.97, green: 0.97, blue: 0.99),
        shade: .init(red: 0.76, green: 0.8, blue: 0.9)
    )
    static let puffGloss: Double = 0.6
    static let mirrors: [CGFloat] = [-1, 1]
    static let outerDiameter: CGFloat = 44
    static let bandWidth: CGFloat = 4
    static let edge: CGFloat = 1.2
    static let shineWidth: CGFloat = 0.9
    static let shineReach: CGFloat = 1.4
    static let trimStart: CGFloat = 0.5
    static let trimEnd: CGFloat = 1
    static let puffSize: CGSize = .init(width: 14, height: 10)
    static let puffX: CGFloat = 19
    static let puffY: CGFloat = -1
    static let centerOffset: CGFloat = 9
}
