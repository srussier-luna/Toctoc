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
                if mood == .idle {
                    SpriteBlinkView(name: .init(blinking: kind, style: style), style: style, size: canvas.size)
                }
            }
            .overlay {
                accessory
                    .offset(canvas.accessoryAnchor)
                    .frame(width: canvas.size.width, height: canvas.size.height)
                    .scaleEffect(pose.scale, anchor: pose.anchor(in: canvas.size))
                    .rotationEffect(pose.angle, anchor: pose.anchor(in: canvas.size))
                    .offset(pose.shift)
            }
    }

    private var pose: SpriteAccessoryPose {
        .init(kind, style: style, mood: mood)
    }

    private var canvas: CharacterCanvas {
        .init(kind)
    }
}
