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
                accessory
                    .offset(canvas.accessoryAnchor)
            }
    }

    @ViewBuilder
    private var character: some View {
        switch kind {
        case .paperclip: VolumePaperclip(mood: mood)
        case .otter: VolumeOtter(mood: mood)
        case .owl: VolumeOwl(mood: mood)
        case .cup: VolumeCup(mood: mood)
        case .cloud: VolumeCloud(mood: mood)
        case .plant: VolumePlant(mood: mood)
        case .tiger: VolumeTiger(mood: mood)
        }
    }

    private var canvas: CharacterCanvas {
        .init(kind)
    }
}
