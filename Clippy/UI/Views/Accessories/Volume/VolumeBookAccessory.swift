//
//  VolumeBookAccessory.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeBookAccessory: View {
    var body: some View {
        ZStack(alignment: .leading) {
            VolumeShape(RoundedRectangle(cornerRadius: Constants.cornerRadius), material: Constants.pages, gloss: Constants.pagesGloss)
                .frame(width: Constants.coverSize.width, height: Constants.coverSize.height - Constants.pagesInset)
                .offset(x: Constants.pagesInset)
            VolumeShape(RoundedRectangle(cornerRadius: Constants.cornerRadius), material: Constants.cover, gloss: Constants.gloss)
                .frame(width: Constants.coverSize.width, height: Constants.coverSize.height)
                .offset(y: -Constants.pagesInset / 2)
            VolumeShape(RoundedRectangle(cornerRadius: Constants.cornerRadius), material: Constants.spine, gloss: Constants.spineGloss)
                .frame(width: Constants.spineWidth, height: Constants.coverSize.height)
                .offset(y: -Constants.pagesInset / 2)
            VolumeShape(Capsule(), material: Constants.label, gloss: Constants.labelGloss)
                .frame(width: Constants.labelSize.width, height: Constants.labelSize.height)
                .offset(x: Constants.labelX, y: Constants.labelY)
        }
        .frame(width: Constants.coverSize.width + Constants.pagesInset, height: Constants.coverSize.height)
    }
}

private extension Constants {
    static let cover: VolumeMaterial = .init(
        light: .init(red: 0.55, green: 0.74, blue: 1),
        base: .init(red: 0.3, green: 0.52, blue: 0.92),
        shade: .init(red: 0.14, green: 0.28, blue: 0.66)
    )
    static let spine: VolumeMaterial = .init(
        light: .init(red: 0.36, green: 0.54, blue: 0.9),
        base: .init(red: 0.18, green: 0.34, blue: 0.72),
        shade: .init(red: 0.08, green: 0.18, blue: 0.48)
    )
    static let pages: VolumeMaterial = .init(light: .white, base: .init(red: 0.98, green: 0.96, blue: 0.9), shade: .init(red: 0.82, green: 0.78, blue: 0.7))
    static let label: VolumeMaterial = .init(light: .white, base: .init(red: 0.98, green: 0.92, blue: 0.7), shade: .init(red: 0.84, green: 0.74, blue: 0.5))
    static let gloss: Double = 0.5
    static let spineGloss: Double = 0.35
    static let pagesGloss: Double = 0.2
    static let labelGloss: Double = 0.6
    static let coverSize: CGSize = .init(width: 30, height: 40)
    static let cornerRadius: CGFloat = 3
    static let pagesInset: CGFloat = 3
    static let spineWidth: CGFloat = 6
    static let labelSize: CGSize = .init(width: 14, height: 4)
    static let labelX: CGFloat = 10
    static let labelY: CGFloat = -10
}
