//
//  VolumeOtter.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeOtter: View {
    let mood: Mood

    var body: some View {
        ZStack {
            VolumeContactShadow(width: Constants.shadowWidth)
                .offset(y: Constants.shadowY)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(Circle(), material: Constants.darkFur, gloss: Constants.furGloss)
                    .frame(width: Constants.earSize, height: Constants.earSize)
                    .overlay {
                        Circle()
                            .fill(Constants.innerEarColor)
                            .frame(width: Constants.innerEarSize, height: Constants.innerEarSize)
                    }
                    .offset(x: mirror * Constants.earX, y: Constants.earY)
            }
            VolumeShape(Ellipse(), material: Constants.fur, gloss: Constants.furGloss)
                .frame(width: Constants.bodySize.width, height: Constants.bodySize.height)
                .offset(y: Constants.bodyY)
            VolumeShape(Ellipse(), material: Constants.belly, gloss: Constants.furGloss)
                .frame(width: Constants.bellySize.width, height: Constants.bellySize.height)
                .offset(y: Constants.bellyY)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(Capsule(), material: Constants.darkFur, gloss: Constants.furGloss)
                    .frame(width: Constants.pawSize.width, height: Constants.pawSize.height)
                    .offset(x: mirror * Constants.pawX, y: Constants.pawY)
            }
            VolumeShape(Ellipse(), material: Constants.fur, gloss: Constants.headGloss)
                .frame(width: Constants.headSize.width, height: Constants.headSize.height)
                .offset(y: Constants.headY)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeBlush()
                    .offset(x: mirror * Constants.blushX, y: Constants.blushY)
            }
            VolumeMuzzle(material: Constants.muzzle, nose: Constants.nose, whiskerColor: Constants.whiskerColor)
                .offset(y: Constants.muzzleY)
            VolumeEyePairView(mood: mood)
                .offset(y: Constants.eyesY)
        }
        .frame(width: Constants.size.width, height: Constants.size.height)
    }
}

private extension Constants {
    static let size: CGSize = .init(width: 60, height: 74)
    static let mirrors: [CGFloat] = [-1, 1]
    static let fur: VolumeMaterial = .init(
        light: .init(red: 0.74, green: 0.53, blue: 0.35),
        base: .init(red: 0.56, green: 0.37, blue: 0.22),
        shade: .init(red: 0.36, green: 0.22, blue: 0.12)
    )
    static let darkFur: VolumeMaterial = .init(
        light: .init(red: 0.6, green: 0.41, blue: 0.26),
        base: .init(red: 0.44, green: 0.28, blue: 0.16),
        shade: .init(red: 0.28, green: 0.17, blue: 0.09)
    )
    static let belly: VolumeMaterial = .init(
        light: .init(red: 0.98, green: 0.9, blue: 0.78),
        base: .init(red: 0.9, green: 0.77, blue: 0.6),
        shade: .init(red: 0.74, green: 0.58, blue: 0.42)
    )
    static let muzzle: VolumeMaterial = .init(
        light: .white,
        base: .init(red: 0.97, green: 0.91, blue: 0.81),
        shade: .init(red: 0.82, green: 0.7, blue: 0.56)
    )
    static let nose: VolumeMaterial = .init(
        light: .init(red: 0.45, green: 0.3, blue: 0.24),
        base: .init(red: 0.22, green: 0.13, blue: 0.09),
        shade: .init(red: 0.1, green: 0.06, blue: 0.04)
    )
    static let innerEarColor: Color = .init(red: 0.86, green: 0.62, blue: 0.5)
    static let whiskerColor: Color = .init(white: 0.98).opacity(0.9)
    static let furGloss: Double = 0.3
    static let headGloss: Double = 0.4
    static let earSize: CGFloat = 12
    static let innerEarSize: CGFloat = 5.5
    static let earX: CGFloat = 21
    static let earY: CGFloat = -25
    static let headSize: CGSize = .init(width: 52, height: 42)
    static let headY: CGFloat = -14
    static let bodySize: CGSize = .init(width: 44, height: 42)
    static let bodyY: CGFloat = 16
    static let bellySize: CGSize = .init(width: 28, height: 26)
    static let bellyY: CGFloat = 21
    static let pawSize: CGSize = .init(width: 9, height: 12)
    static let pawX: CGFloat = 10.5
    static let pawY: CGFloat = 12
    static let blushX: CGFloat = 17
    static let blushY: CGFloat = -6
    static let muzzleY: CGFloat = -1
    static let eyesY: CGFloat = -21
    static let shadowWidth: CGFloat = 46
    static let shadowY: CGFloat = 35
}
