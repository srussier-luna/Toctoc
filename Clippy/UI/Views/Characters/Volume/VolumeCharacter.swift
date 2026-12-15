//
//  VolumeCharacter.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct VolumeCharacter<Accessory: View>: View {
    let kind: CharacterKind
    let mood: Mood

    private let accessory: Accessory

    init(_ kind: CharacterKind, mood: Mood, @ViewBuilder accessory: () -> Accessory) {
        self.kind = kind
        self.mood = mood
        self.accessory = accessory()
    }

    var body: some View {
        character
            .frame(width: canvas.size.width, height: canvas.size.height)
            .overlay {
                VolumeMoodBadge(mood: mood)
                    .offset(badgeOffset)
            }
    }

    @ViewBuilder
    private var character: some View {
        switch kind {
        case .paperclip:
            VolumePaperclip(mood: mood)
                .overlay { accessory }
        case .otter:
            VolumeOtter(mood: mood) { accessory }
        case .owl:
            VolumeOwl(mood: mood)
                .overlay { accessory }
        case .cup:
            VolumeCup(mood: mood) { accessory }
        case .cloud:
            VolumeCloud(mood: mood)
                .overlay { accessory }
        case .plant:
            VolumePlant(mood: mood) { accessory }
        case .tiger:
            VolumeTiger(mood: mood)
                .overlay { accessory }
        }
    }

    private var canvas: CharacterCanvas {
        .init(kind)
    }

    private var badgeOffset: CGSize {
        switch kind {
        case .paperclip: Constants.paperclipBadge
        case .otter: Constants.otterBadge
        case .owl: Constants.owlBadge
        case .cup: Constants.cupBadge
        case .cloud: Constants.cloudBadge
        case .plant: Constants.plantBadge
        case .tiger: Constants.tigerBadge
        }
    }
}

private extension Constants {
    static let paperclipBadge: CGSize = .init(width: 26, height: -50)
    static let otterBadge: CGSize = .init(width: 31, height: -42)
    static let owlBadge: CGSize = .init(width: 30, height: -24)
    static let cupBadge: CGSize = .init(width: 28, height: -24)
    static let cloudBadge: CGSize = .init(width: 36, height: -36)
    static let plantBadge: CGSize = .init(width: 29, height: -24)
    static let tigerBadge: CGSize = .init(width: 34, height: -40)
}
