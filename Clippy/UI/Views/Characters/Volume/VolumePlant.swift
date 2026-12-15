//
//  VolumePlant.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumePlant<Accessory: View>: View {
    let mood: Mood

    private let accessory: Accessory

    init(mood: Mood, @ViewBuilder accessory: () -> Accessory) {
        self.mood = mood
        self.accessory = accessory()
    }

    var body: some View {
        VStack(spacing: Constants.stemOverlap) {
            ZStack {
                ZStack {
                    VolumeShape(Capsule(), material: Constants.stem, gloss: Constants.stemGloss)
                        .frame(width: Constants.flowerStemSize.width, height: Constants.flowerStemSize.height)
                        .offset(y: Constants.flowerStemY)
                    VolumePlantFlower()
                        .offset(y: Constants.flowerY)
                }
                .opacity(mood == .finished ? 1 : 0)
                leaf(material: Constants.leftLeaf, side: .left)
                    .rotationEffect(.degrees(-leafLift), anchor: .trailing)
                    .offset(x: -Constants.leafX)
                leaf(material: Constants.rightLeaf, side: .right)
                    .rotationEffect(.degrees(leafLift), anchor: .leading)
                    .offset(x: Constants.leafX)
            }
            .frame(height: Constants.leavesHeight)
            VolumeShape(Capsule(), material: Constants.stem, gloss: Constants.stemGloss)
                .frame(width: Constants.stemSize.width, height: Constants.stemSize.height)
            ZStack(alignment: .top) {
                VolumeShape(PotShape(), material: Constants.terracotta, gloss: Constants.potGloss)
                    .frame(width: Constants.potSize.width, height: Constants.potSize.height)
                VolumeShape(RoundedRectangle(cornerRadius: Constants.rimRadius), material: Constants.rim, gloss: Constants.potGloss)
                    .frame(width: Constants.rimSize.width, height: Constants.rimSize.height)
                    .offset(y: Constants.rimY)
            }
            .background(alignment: .bottom) {
                VolumeContactShadow(width: Constants.shadowWidth)
                    .offset(y: Constants.shadowY)
            }
        }
        .frame(width: Constants.size.width, height: Constants.size.height, alignment: .bottom)
        .overlay {
            accessory
                .offset(y: leafRise)
        }
    }

    private var leafLift: Double {
        switch mood {
        case .working: Constants.raisedLift
        case .failed: Constants.droopLift
        case .idle, .finished, .waiting: Constants.restingLift
        }
    }

    private var leafRise: CGFloat {
        Constants.eyeReach * (sin(Angle.degrees(leafLift).radians) - sin(Angle.degrees(Constants.restingLift).radians))
    }

    private func leaf(material: VolumeMaterial, side: EyeSide) -> some View {
        ZStack {
            VolumeShape(LeafShape(), material: material, gloss: Constants.leafGloss)
                .frame(width: Constants.leafSize.width, height: Constants.leafSize.height)
            Capsule()
                .fill(Constants.veinColor)
                .frame(width: Constants.veinSize.width, height: Constants.veinSize.height)
            VolumeEyeView(expression: .init(.plant, mood: mood, side: side))
                .offset(x: side == .left ? Constants.eyeShift : -Constants.eyeShift)
        }
    }
}

private extension Constants {
    static let size: CGSize = .init(width: 60, height: 76)
    static let leftLeaf: VolumeMaterial = .init(
        light: .init(red: 0.66, green: 0.9, blue: 0.5),
        base: .init(red: 0.42, green: 0.76, blue: 0.36),
        shade: .init(red: 0.22, green: 0.52, blue: 0.22)
    )
    static let rightLeaf: VolumeMaterial = .init(
        light: .init(red: 0.6, green: 0.86, blue: 0.46),
        base: .init(red: 0.36, green: 0.7, blue: 0.32),
        shade: .init(red: 0.19, green: 0.47, blue: 0.2)
    )
    static let stem: VolumeMaterial = .init(
        light: .init(red: 0.5, green: 0.78, blue: 0.42),
        base: .init(red: 0.3, green: 0.6, blue: 0.3),
        shade: .init(red: 0.18, green: 0.42, blue: 0.2)
    )
    static let terracotta: VolumeMaterial = .init(
        light: .init(red: 0.98, green: 0.66, blue: 0.45),
        base: .init(red: 0.86, green: 0.48, blue: 0.3),
        shade: .init(red: 0.6, green: 0.3, blue: 0.17)
    )
    static let rim: VolumeMaterial = .init(
        light: .init(red: 0.96, green: 0.6, blue: 0.4),
        base: .init(red: 0.8, green: 0.43, blue: 0.26),
        shade: .init(red: 0.58, green: 0.28, blue: 0.15)
    )
    static let veinColor: Color = .init(red: 0.82, green: 0.96, blue: 0.7).opacity(0.55)
    static let veinSize: CGSize = .init(width: 20, height: 1)
    static let leafGloss: Double = 0.7
    static let stemGloss: Double = 0.4
    static let potGloss: Double = 0.35
    static let leafSize: CGSize = .init(width: 30, height: 22)
    static let leafX: CGFloat = 14
    static let eyeShift: CGFloat = 2
    static let leavesHeight: CGFloat = 32
    static let restingLift: Double = -6
    static let raisedLift: Double = -18
    static let droopLift: Double = 22
    static let eyeReach: CGFloat = leafSize.width / 2 - eyeShift
    static let flowerY: CGFloat = -18
    static let flowerStemSize: CGSize = .init(width: 2.5, height: 18)
    static let flowerStemY: CGFloat = -8
    static let stemSize: CGSize = .init(width: 4, height: 24)
    static let stemOverlap: CGFloat = -12
    static let potSize: CGSize = .init(width: 26, height: 18)
    static let rimSize: CGSize = .init(width: 30, height: 6)
    static let rimRadius: CGFloat = 2.5
    static let rimY: CGFloat = -1
    static let shadowWidth: CGFloat = 32
    static let shadowY: CGFloat = 2.5
}
