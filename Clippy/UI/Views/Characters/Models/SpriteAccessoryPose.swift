//
//  SpriteAccessoryPose.swift
//  Clippy
//
//  Created by Salomé Russier on 15/12/2026.
//

import SwiftUI

struct SpriteAccessoryPose {
    let angle: Angle
    let scale: CGFloat
    let pivot: CGPoint
    let shift: CGSize

    init(_ kind: CharacterKind, style: CharacterStyle, mood: Mood) {
        switch (kind, style, mood) {
        case (.cup, .doodle, .failed): self = Constants.doodleTippedCup
        case (.cup, .pixelArt, .failed): self = Constants.pixelTippedCup
        case (.plant, .doodle, .working): self = Constants.doodleRaisedLeaves
        case (.plant, .doodle, .failed): self = Constants.doodleDroopingLeaves
        default: self = Constants.rest
        }
    }

    fileprivate init(angle: Double = .zero, scale: CGFloat = 1, pivot: CGPoint = .zero, shift: CGSize = .zero) {
        self.angle = .degrees(angle)
        self.scale = scale
        self.pivot = pivot
        self.shift = shift
    }

    func anchor(in size: CGSize) -> UnitPoint {
        .init(x: 0.5 + pivot.x / size.width, y: 0.5 + pivot.y / size.height)
    }
}

private extension Constants {
    static let rest: SpriteAccessoryPose = .init()
    static let doodleTippedCup: SpriteAccessoryPose = .init(angle: -28, scale: 0.8, pivot: .init(x: -3, y: 13), shift: .init(width: 9, height: -5))
    static let pixelTippedCup: SpriteAccessoryPose = .init(angle: -22, pivot: .init(x: -5, y: 13), shift: .init(width: 5, height: -8))
    static let doodleRaisedLeaves: SpriteAccessoryPose = .init(shift: .init(width: 0, height: -2.7))
    static let doodleDroopingLeaves: SpriteAccessoryPose = .init(shift: .init(width: 0, height: 6.1))
}
