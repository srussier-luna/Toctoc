//
//  VolumeOwl.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeOwl: View {
    let mood: Mood

    var body: some View {
        ZStack {
            VolumeContactShadow(width: Constants.shadowWidth)
                .offset(y: Constants.shadowY)
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(TriangleShape(), material: Constants.feather, gloss: Constants.featherGloss)
                    .frame(width: Constants.earSize.width, height: Constants.earSize.height)
                    .rotationEffect(.degrees(mirror * Constants.earAngle))
                    .offset(x: mirror * Constants.earX, y: Constants.earY)
            }
            VolumeShape(Circle(), material: Constants.feather, gloss: Constants.bodyGloss)
                .frame(width: Constants.bodySize, height: Constants.bodySize)
            VolumeShape(Circle(), material: Constants.belly, gloss: Constants.featherGloss)
                .frame(width: Constants.bellySize, height: Constants.bellySize)
                .offset(y: Constants.bellyY)
            ForEach(Constants.chevrons, id: \.self) { chevron in
                HappyEyeShape()
                    .stroke(Constants.chevronColor, style: .init(lineWidth: Constants.chevronWidth, lineCap: .round))
                    .frame(width: Constants.chevronSize.width, height: Constants.chevronSize.height)
                    .rotationEffect(.degrees(Constants.chevronAngle))
                    .offset(chevron)
            }
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(Circle(), material: Constants.face, gloss: Constants.featherGloss)
                    .frame(width: Constants.faceSize, height: Constants.faceSize)
                    .offset(x: mirror * Constants.faceX, y: Constants.eyesY)
            }
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeShape(Capsule(), material: Constants.wing, gloss: Constants.featherGloss)
                    .frame(width: Constants.wingSize.width, height: Constants.wingSize.height)
                    .rotationEffect(.degrees(-mirror * wingAngle))
                    .offset(x: mirror * Constants.wingX, y: mood == .finished ? Constants.raisedWingsY : Constants.wingsY)
            }
            ForEach(Constants.mirrors, id: \.self) { mirror in
                VolumeBlush()
                    .offset(x: mirror * Constants.blushX, y: Constants.blushY)
            }
            VolumeEyePairView(.owl, mood: mood)
                .offset(y: Constants.eyesY)
            VolumeShape(TriangleShape(), material: Constants.beak, gloss: Constants.beakGloss)
                .frame(width: Constants.beakSize.width, height: Constants.beakSize.height)
                .rotationEffect(.degrees(Constants.beakAngle))
                .offset(y: Constants.beakY)
        }
        .frame(width: Constants.size.width, height: Constants.size.height)
    }

    private var wingAngle: Double {
        mood == .finished ? Constants.raisedWingAngle : Constants.wingAngle
    }
}

private extension Constants {
    static let size: CGSize = .init(width: 60, height: 54)
    static let mirrors: [Double] = [-1, 1]
    static let feather: VolumeMaterial = .init(
        light: .init(red: 0.78, green: 0.57, blue: 0.38),
        base: .init(red: 0.6, green: 0.41, blue: 0.26),
        shade: .init(red: 0.38, green: 0.24, blue: 0.14)
    )
    static let wing: VolumeMaterial = .init(
        light: .init(red: 0.62, green: 0.43, blue: 0.27),
        base: .init(red: 0.48, green: 0.32, blue: 0.2),
        shade: .init(red: 0.3, green: 0.19, blue: 0.11)
    )
    static let belly: VolumeMaterial = .init(
        light: .white,
        base: .init(red: 0.96, green: 0.89, blue: 0.75),
        shade: .init(red: 0.82, green: 0.7, blue: 0.54)
    )
    static let face: VolumeMaterial = .init(
        light: .init(red: 0.95, green: 0.84, blue: 0.68),
        base: .init(red: 0.86, green: 0.71, blue: 0.53),
        shade: .init(red: 0.7, green: 0.53, blue: 0.37)
    )
    static let beak: VolumeMaterial = .init(
        light: .init(red: 1, green: 0.8, blue: 0.4),
        base: .init(red: 0.98, green: 0.6, blue: 0.16),
        shade: .init(red: 0.8, green: 0.4, blue: 0.08)
    )
    static let chevronColor: Color = .init(red: 0.78, green: 0.62, blue: 0.45)
    static let featherGloss: Double = 0.3
    static let bodyGloss: Double = 0.45
    static let beakGloss: Double = 0.7
    static let earSize: CGSize = .init(width: 11, height: 10)
    static let earX: CGFloat = 15
    static let earAngle: Double = 18
    static let earY: CGFloat = -24
    static let bodySize: CGFloat = 52
    static let bellySize: CGFloat = 30
    static let bellyY: CGFloat = 11
    static let chevrons: [CGSize] = [.init(width: -5, height: 14), .init(width: 5, height: 14), .init(width: 0, height: 19)]
    static let chevronSize: CGSize = .init(width: 5, height: 2)
    static let chevronWidth: CGFloat = 1
    static let chevronAngle: Double = 180
    static let faceSize: CGFloat = 21
    static let faceX: CGFloat = 8
    static let wingSize: CGSize = .init(width: 10, height: 20)
    static let wingX: CGFloat = 23
    static let wingAngle: Double = 10
    static let raisedWingAngle: Double = 40
    static let wingsY: CGFloat = 6
    static let raisedWingsY: CGFloat = -8
    static let blushX: CGFloat = 15
    static let blushY: CGFloat = 4
    static let eyesY: CGFloat = -7
    static let beakSize: CGSize = .init(width: 7, height: 5)
    static let beakAngle: Double = 180
    static let beakY: CGFloat = 5
    static let shadowWidth: CGFloat = 44
    static let shadowY: CGFloat = 26
}
