//
//  SpriteCharacter.swift
//  Clippy
//
//  Created by Salomé Russier on 17/11/2026.
//

import SwiftUI

struct SpriteCharacter<Accessory: View>: View {
    let kind: CharacterKind
    let style: CharacterStyle
    let mood: Mood

    private let accessory: Accessory

    init(_ kind: CharacterKind, style: CharacterStyle, mood: Mood, @ViewBuilder accessory: () -> Accessory) {
        self.kind = kind
        self.style = style
        self.mood = mood
        self.accessory = accessory()
    }

    var body: some View {
        SpriteImage(name: .init(kind, style: style, mood: mood), style: style, size: canvas.size)
            .overlay {
                accessory
                    .offset(canvas.accessoryAnchor)
            }
    }

    private var canvas: CharacterCanvas {
        .init(kind)
    }
}
