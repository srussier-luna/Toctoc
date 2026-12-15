//
//  VolumeEyeExpression.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct VolumeEyeExpression: Equatable {
    let style: EyeStyle
    let lid: CGFloat
    let lidColor: Color

    init(style: EyeStyle, lid: CGFloat = .zero, lidColor: Color = .clear) {
        self.style = style
        self.lid = lid
        self.lidColor = lidColor
    }

    init(_ kind: CharacterKind, mood: Mood, side: EyeSide) {
        let base: EyeStyle = .init(mood: mood, side: side)
        let mirror: Double = side == .left ? 1 : -1
        switch kind {
        case .paperclip: self = Self.paperclip(base, mood: mood, side: side, mirror: mirror)
        case .otter: self = Self.otter(base, mood: mood, mirror: mirror)
        case .owl: self = Self.owl(base, mood: mood, side: side)
        case .cup: self = Self.cup(base, mood: mood)
        case .cloud: self = Self.cloud(base, mood: mood, mirror: mirror)
        case .plant: self = Self.plant(base, mood: mood, mirror: mirror)
        case .tiger: self = Self.tiger(base, mood: mood, mirror: mirror)
        }
    }

    private static func paperclip(_ base: EyeStyle, mood: Mood, side: EyeSide, mirror: Double) -> Self {
        switch mood {
        case .idle: .init(style: browed(base, angle: .zero, lift: Constants.raisedLift))
        case .working: .init(style: browed(base, angle: Constants.focusAngle * mirror, lift: Constants.focusLift))
        case .waiting: .init(style: quizzical(base, side: side))
        case .finished, .failed: .init(style: base)
        }
    }

    private static func otter(_ base: EyeStyle, mood: Mood, mirror: Double) -> Self {
        switch mood {
        case .working: .init(style: browed(base, angle: .zero, lift: Constants.raisedLift))
        case .waiting: .init(style: hopeful(base, mirror: mirror))
        case .idle, .finished, .failed: .init(style: base)
        }
    }

    private static func owl(_ base: EyeStyle, mood: Mood, side: EyeSide) -> Self {
        switch mood {
        case .idle: .init(style: looking(base, pupil: Constants.lowPupil), lid: Constants.calmLid, lidColor: Constants.owlFace)
        case .waiting: .init(style: quizzical(base, side: side), lid: Constants.lightLid, lidColor: Constants.owlFace)
        case .failed: .init(style: base, lid: Constants.lightLid, lidColor: Constants.owlFace)
        case .working, .finished: .init(style: base)
        }
    }

    private static func cup(_ base: EyeStyle, mood: Mood) -> Self {
        switch mood {
        case .idle: .init(style: looking(base, pupil: Constants.lowPupil), lid: Constants.drowsyLid, lidColor: Constants.ceramic)
        case .working: .init(style: browed(base, angle: .zero, lift: Constants.highLift))
        case .waiting: .init(style: looking(base, pupil: Constants.sleepyPupil), lid: Constants.sleepyLid, lidColor: Constants.ceramic)
        case .finished, .failed: .init(style: base)
        }
    }

    private static func cloud(_ base: EyeStyle, mood: Mood, mirror: Double) -> Self {
        switch mood {
        case .idle: .init(style: looking(base, pupil: Constants.dreamyPupil), lid: Constants.lightLid, lidColor: Constants.cloud)
        case .waiting: .init(style: hopeful(base, mirror: mirror))
        case .failed: .init(style: base, lid: Constants.lightLid, lidColor: Constants.rainyCloud)
        case .working, .finished: .init(style: base)
        }
    }

    private static func plant(_ base: EyeStyle, mood: Mood, mirror: Double) -> Self {
        switch mood {
        case .working: .init(style: browed(base, angle: Constants.focusAngle * mirror, lift: Constants.focusLift))
        case .waiting: .init(style: hopeful(base, mirror: mirror))
        case .failed: .init(style: base, lid: Constants.wiltLid, lidColor: Constants.leaf)
        case .idle, .finished: .init(style: base)
        }
    }

    private static func tiger(_ base: EyeStyle, mood: Mood, mirror: Double) -> Self {
        switch mood {
        case .working:
            .init(style: browed(base, angle: Constants.fierceAngle * mirror, lift: Constants.focusLift))
        case .waiting:
            .init(
                style: browed(base, angle: Constants.focusAngle * mirror, lift: .zero, pupil: Constants.restingPupil),
                lid: Constants.lightLid,
                lidColor: Constants.fur
            )
        case .idle, .finished, .failed:
            .init(style: base)
        }
    }

    private static func quizzical(_ base: EyeStyle, side: EyeSide) -> EyeStyle {
        side == .left
            ? browed(base, angle: -Constants.quizzicalAngle, lift: Constants.highLift)
            : browed(base, angle: -Constants.focusAngle, lift: Constants.focusLift)
    }

    private static func hopeful(_ base: EyeStyle, mirror: Double) -> EyeStyle {
        browed(base, angle: -Constants.hopefulAngle * mirror, lift: Constants.highLift, pupil: Constants.lookUp)
    }

    private static func browed(_ base: EyeStyle, angle: Double, lift: CGFloat) -> EyeStyle {
        browed(base, angle: angle, lift: lift, pupil: base.pupilOffset)
    }

    private static func browed(_ base: EyeStyle, angle: Double, lift: CGFloat, pupil: CGSize) -> EyeStyle {
        .init(
            showsBrow: true,
            browAngle: angle,
            browLift: lift,
            isHappy: base.isHappy,
            looksAround: base.looksAround,
            pupilOffset: pupil
        )
    }

    private static func looking(_ base: EyeStyle, pupil: CGSize) -> EyeStyle {
        .init(
            showsBrow: base.showsBrow,
            browAngle: base.browAngle,
            browLift: base.browLift,
            isHappy: base.isHappy,
            looksAround: base.looksAround,
            pupilOffset: pupil
        )
    }
}

private extension Constants {
    static let focusAngle: Double = 10
    static let fierceAngle: Double = 15
    static let quizzicalAngle: Double = 12
    static let hopefulAngle: Double = 10
    static let raisedLift: CGFloat = -2
    static let highLift: CGFloat = -4
    static let focusLift: CGFloat = 1
    static let lookUp: CGSize = .init(width: 0, height: -2)
    static let lowPupil: CGSize = .init(width: 0, height: 2.5)
    static let sleepyPupil: CGSize = .init(width: 0, height: 3.5)
    static let dreamyPupil: CGSize = .init(width: 1.5, height: -1)
    static let restingPupil: CGSize = .init(width: 0, height: 1)
    static let lightLid: CGFloat = 0.2
    static let calmLid: CGFloat = 0.32
    static let drowsyLid: CGFloat = 0.38
    static let sleepyLid: CGFloat = 0.48
    static let wiltLid: CGFloat = 0.28
    static let owlFace: Color = .init(red: 0.88, green: 0.74, blue: 0.57)
    static let ceramic: Color = .init(red: 0.95, green: 0.94, blue: 0.92)
    static let cloud: Color = .init(red: 0.96, green: 0.96, blue: 0.98)
    static let rainyCloud: Color = .init(red: 0.8, green: 0.82, blue: 0.86)
    static let leaf: Color = .init(red: 0.42, green: 0.75, blue: 0.36)
    static let fur: Color = .init(red: 0.98, green: 0.62, blue: 0.22)
}
